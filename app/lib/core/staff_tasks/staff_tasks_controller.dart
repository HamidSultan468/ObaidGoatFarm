import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../auth/auth_controller.dart';
import 'staff_task_models.dart';
import 'staff_tasks_repository.dart';

final staffTasksRepositoryProvider = Provider<StaffTasksRepository>(
  (ref) => StaffTasksRepository(ref.watch(apiClientProvider)),
);

/// `null` status/empty search = no filter. Used by both the Staff tab's
/// Tasks table and the dashboard's Staff Notifications card.
typedef TaskFilter = ({String? status, String search});

final staffTasksProvider = FutureProvider.family<List<StaffTask>, TaskFilter>((ref, filter) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(staffTasksRepositoryProvider).list(workspaceId, status: filter.status, search: filter.search);
});

/// Re-fetches every open `staffTasksProvider` instance after a mutation.
void invalidateStaffTasks(WidgetRef ref) {
  ref.invalidate(staffTasksProvider);
}
