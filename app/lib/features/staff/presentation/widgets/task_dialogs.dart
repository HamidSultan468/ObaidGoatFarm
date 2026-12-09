import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/staff_tasks/staff_task_models.dart';
import '../../../../core/staff_tasks/staff_tasks_controller.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../goat_farm/presentation/widgets/animal_dialogs.dart' show enumDropdown;
import '../../../../core/l10n/l10n_context.dart';

/// Combines a date-only [DateTime] with a [TimeOfDay] into one local DateTime.
DateTime _combine(DateTime date, TimeOfDay time) => DateTime(date.year, date.month, date.day, time.hour, time.minute);

/// Create (OWNER/ADMIN) or edit (OWNER/ADMIN, [existing] non-null) a task.
class TaskDialog extends ConsumerStatefulWidget {
  const TaskDialog({super.key, required this.members, this.existing});

  final List<({String id, String label})> members;
  final StaffTask? existing;

  @override
  ConsumerState<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends ConsumerState<TaskDialog> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(text: widget.existing?.description);
  late String? _assignedToUserId = widget.existing?.assignedTo.id ?? (widget.members.isNotEmpty ? widget.members.first.id : null);
  late String _priority = widget.existing?.priority ?? 'MEDIUM';
  late String _module = widget.existing?.module ?? 'OTHER';
  late DateTime _dueDate = widget.existing?.dueAt ?? DateTime.now().add(const Duration(days: 1));
  late TimeOfDay _dueTime = widget.existing != null
      ? TimeOfDay(hour: widget.existing!.dueAt.hour, minute: widget.existing!.dueAt.minute)
      : const TimeOfDay(hour: 17, minute: 0);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(context: context, initialTime: _dueTime);
    if (picked != null) setState(() => _dueTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final isEdit = widget.existing != null;

    return FormDialog(
      title: isEdit ? context.l10n.stEditTask : context.l10n.stAssignATask,
      submitLabel: isEdit ? context.l10n.commonSave : context.l10n.stAssign,
      validate: () {
        if (_title.text.trim().isEmpty) return context.l10n.stNeedTitle;
        if (_assignedToUserId == null) return context.l10n.stNeedAssignee;
        return null;
      },
      onSubmit: () async {
        final dueAt = _combine(_dueDate, _dueTime);
        final repo = ref.read(staffTasksRepositoryProvider);
        if (isEdit) {
          await repo.update(
            workspaceId,
            widget.existing!.id,
            title: _title.text.trim(),
            description: _description.text.trim().isEmpty ? null : _description.text.trim(),
            assignedToUserId: _assignedToUserId,
            priority: _priority,
            module: _module,
            dueAt: dueAt,
          );
        } else {
          await repo.create(
            workspaceId,
            title: _title.text.trim(),
            description: _description.text.trim().isEmpty ? null : _description.text.trim(),
            assignedToUserId: _assignedToUserId!,
            priority: _priority,
            module: _module,
            dueAt: dueAt,
          );
        }
        invalidateStaffTasks(ref);
      },
      children: [
        TextField(controller: _title, decoration: InputDecoration(labelText: context.l10n.stTaskTitle)),
        TextField(controller: _description, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.mkNotesOptional)),
        DropdownButtonFormField<String>(
          initialValue: _assignedToUserId,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.stAssignTo),
          items: [for (final m in widget.members) DropdownMenuItem(value: m.id, child: Text(m.label, overflow: TextOverflow.ellipsis))],
          onChanged: (v) => setState(() => _assignedToUserId = v),
        ),
        enumDropdown(context: context, label: context.l10n.stPriority, value: _priority, values: taskPriorities, onChanged: (v) => setState(() => _priority = v)),
        enumDropdown(context: context, label: context.l10n.stModule, value: _module, values: taskModules, onChanged: (v) => setState(() => _module = v)),
        DateField(label: context.l10n.stDueDate, value: _dueDate, onChanged: (d) => setState(() => _dueDate = d)),
        InkWell(
          onTap: () => _pickTime(context),
          child: InputDecorator(
            decoration: InputDecoration(labelText: context.l10n.stDueTime, suffixIcon: const Icon(Icons.access_time_rounded)),
            child: Text(timeLabelL10n(context.l10n, _dueTime.hour, _dueTime.minute)),
          ),
        ),
      ],
    );
  }
}

/// Read-only detail popup (everyone), with a status-update control for the
/// assignee (if their role allows it — [canUpdateStatus]).
class TaskDetailDialog extends ConsumerWidget {
  const TaskDetailDialog({super.key, required this.task, required this.canUpdateStatus, required this.canManage});

  final StaffTask task;
  final bool canUpdateStatus;
  final bool canManage;

  Future<void> _setStatus(BuildContext context, WidgetRef ref, String status) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffTasksRepositoryProvider).updateStatus(workspaceId, task.id, status);
      invalidateStaffTasks(ref);
      if (context.mounted) Navigator.of(context).pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.stUpdateFailed))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.stDeleteTitle),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffTasksRepositoryProvider).delete(workspaceId, task.id);
      invalidateStaffTasks(ref);
      if (context.mounted) Navigator.of(context).pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.stDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: Text(task.title),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null) ...[Text(task.description!), const SizedBox(height: 10)],
            _Row(context.l10n.stAssignedTo, task.assignedTo.fullName),
            _Row(context.l10n.stAssignedBy, task.assignedBy.fullName),
            _Row(context.l10n.stPriority, taskPriorityLabel(context.l10n, task.priority)),
            _Row(context.l10n.stModuleShort, enumLabel(context.l10n, task.module)),
            _Row(context.l10n.stDue, formatDateL10n(context.l10n.localeName, task.dueAt)),
            _Row(context.l10n.commonStatus, taskStatusLabel(context.l10n, task.status)),
            if (task.isOverdue) Padding(padding: const EdgeInsets.only(top: 6), child: Text(context.l10n.stFilterOverdue, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600))),
            if (canUpdateStatus && task.nextStatuses.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [for (final next in task.nextStatuses) FilledButton(onPressed: () => _setStatus(context, ref, next), child: Text(context.l10n.stMarkStatus(taskStatusLabel(context.l10n, next))))],
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (canManage) TextButton(onPressed: () => _delete(context, ref), child: Text(context.l10n.commonDelete)),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonClose)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
