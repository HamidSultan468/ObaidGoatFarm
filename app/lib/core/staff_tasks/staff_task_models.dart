/// Staff Task Assignment (2026-11-06). Priority/status/module mirror the
/// backend's Prisma enums exactly (TaskPriority/TaskStatus/TaskModule).
library;

const taskPriorities = ['LOW', 'MEDIUM', 'HIGH'];
const taskModules = ['GOAT_FARM', 'DAIRY_FARM', 'AGRICULTURE', 'HOUSEHOLD', 'OTHER'];
const taskStatuses = ['PENDING', 'IN_PROGRESS', 'DONE'];

/// Forward-only, matching the backend's `ALLOWED_TRANSITIONS`.
const taskStatusTransitions = {
  'PENDING': ['IN_PROGRESS', 'DONE'],
  'IN_PROGRESS': ['DONE'],
  'DONE': <String>[],
};

class TaskPerson {
  const TaskPerson({required this.id, required this.fullName, required this.email});
  final String id;
  final String fullName;
  final String email;

  factory TaskPerson.fromJson(Map<String, dynamic> json) =>
      TaskPerson(id: json['id'] as String, fullName: json['fullName'] as String, email: json['email'] as String);
}

class StaffTask {
  const StaffTask({
    required this.id,
    required this.title,
    required this.priority,
    required this.module,
    required this.dueAt,
    required this.status,
    required this.assignedTo,
    required this.assignedBy,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.completedAt,
  });

  final String id;
  final String title;
  final String? description;
  final String priority;
  final String module;
  final DateTime dueAt;
  final String status;
  final DateTime? completedAt;
  final TaskPerson assignedTo;
  final TaskPerson assignedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOverdue => status != 'DONE' && dueAt.isBefore(DateTime.now());
  bool get isDueToday {
    final now = DateTime.now();
    return status != 'DONE' && dueAt.year == now.year && dueAt.month == now.month && dueAt.day == now.day;
  }

  List<String> get nextStatuses => taskStatusTransitions[status] ?? const [];

  factory StaffTask.fromJson(Map<String, dynamic> json) => StaffTask(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    priority: json['priority'] as String,
    module: json['module'] as String,
    dueAt: DateTime.parse(json['dueAt'] as String),
    status: json['status'] as String,
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
    assignedTo: TaskPerson.fromJson(json['assignedTo'] as Map<String, dynamic>),
    assignedBy: TaskPerson.fromJson(json['assignedBy'] as Map<String, dynamic>),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}
