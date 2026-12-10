class Workspace {
  const Workspace({required this.id, required this.name, required this.slug, this.myRole, this.myDeniedFeatures = const []});

  factory Workspace.fromJson(Map<String, dynamic> json) => Workspace(
    id: json['id'] as String,
    name: json['name'] as String,
    slug: json['slug'] as String,
    myRole: json['myRole'] as String?,
    myDeniedFeatures: (json['myDeniedFeatures'] as List? ?? const []).cast<String>(),
  );

  /// Features an owner or admin turned off for the signed-in member (D079).
  final List<String> myDeniedFeatures;

  /// Owners and admins always have every feature; everyone else unless it is turned off.
  bool canUseFeature(String feature) => canManage || !myDeniedFeatures.contains(feature);

  final String id;
  final String name;
  final String slug;

  /// The signed-in user's role here (OWNER/ADMIN/MANAGER/STAFF/...). Only
  /// decides which controls are shown; the server enforces every permission.
  final String? myRole;

  bool get canManage => myRole == 'OWNER' || myRole == 'ADMIN';

  /// Mirrors the backend's FINANCE_VIEWERS role set (reports.controller.ts,
  /// analytics.controller.ts) — STAFF/VIEWER get 403 on financial reports,
  /// so the dashboard shouldn't show them a chart/KPIs stuck on an error.
  bool get canViewFinance => myRole == 'OWNER' || myRole == 'ADMIN' || myRole == 'MANAGER' || myRole == 'ACCOUNTANT';

  /// Mirrors the backend's TASK_FULL_VISIBILITY — everyone except STAFF/VIEWER sees every staff task, not just their own.
  bool get seesAllTasks => myRole != 'STAFF' && myRole != 'VIEWER';

  /// Only OWNER/ADMIN may create, edit, delete, or reassign a staff task.
  bool get canAssignTasks => myRole == 'OWNER' || myRole == 'ADMIN';

  /// VIEWER/ACCOUNTANT are view-only on tasks, even their own (mirrors the backend).
  bool get canUpdateOwnTaskStatus => myRole != 'VIEWER' && myRole != 'ACCOUNTANT';
}

/// One row on the "Staff" tab: an active membership plus the user it belongs to.
class WorkspaceMember {
  const WorkspaceMember({
    required this.id,
    required this.role,
    required this.invitedAt,
    this.acceptedAt,
    required this.userId,
    required this.email,
    this.fullName,
    required this.userIsActive,
    this.lastLoginAt,
    this.deniedFeatures = const [],
  });

  final String id;
  final String role;

  /// Features turned off for this member (D079).
  final List<String> deniedFeatures;
  final DateTime invitedAt;
  final DateTime? acceptedAt;
  final String userId;
  final String email;
  final String? fullName;
  final bool userIsActive;
  final DateTime? lastLoginAt;

  String get displayName => fullName?.isNotEmpty == true ? fullName! : email;

  factory WorkspaceMember.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return WorkspaceMember(
      id: json['id'] as String,
      role: json['role'] as String,
      invitedAt: DateTime.parse(json['invitedAt'] as String),
      acceptedAt: json['acceptedAt'] != null ? DateTime.parse(json['acceptedAt'] as String) : null,
      userId: user['id'] as String,
      email: user['email'] as String,
      fullName: user['fullName'] as String?,
      userIsActive: user['isActive'] as bool,
      lastLoginAt: user['lastLoginAt'] != null ? DateTime.parse(user['lastLoginAt'] as String) : null,
      deniedFeatures: (json['deniedFeatures'] as List? ?? const []).cast<String>(),
    );
  }
}

sealed class WorkspaceState {
  const WorkspaceState();
}

class WorkspaceLoading extends WorkspaceState {
  const WorkspaceLoading();
}

class WorkspaceNoneExist extends WorkspaceState {
  const WorkspaceNoneExist({this.errorMessage});
  final String? errorMessage;
}

class WorkspaceSelected extends WorkspaceState {
  const WorkspaceSelected(this.workspace, this.all);
  final Workspace workspace;
  final List<Workspace> all;
}
