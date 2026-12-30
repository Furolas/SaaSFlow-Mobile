import '../auth/models.dart';
import 'models.dart';

abstract final class RolePolicy {
  static const roles = ['OWNER', 'ADMIN', 'EMPLOYEE', 'VIEWER'];
  static const mandatory = {
    'notifications.read',
    'notifications.update',
    'profile.read',
    'profile.update',
  };
  static const _read = {
    'company.read',
    'dashboard.read',
    'customers.read',
    'leads.read',
    'notes.read',
    'activities.read',
  };
  static const _write = {
    'customers.create',
    'customers.update',
    'leads.create',
    'leads.update',
    'notes.create',
    'notes.delete',
    'activities.create',
  };

  static List<String> assignable(String actor) => switch (actor) {
    'OWNER' => const ['ADMIN', 'EMPLOYEE', 'VIEWER'],
    'ADMIN' => const ['EMPLOYEE', 'VIEWER'],
    _ => const [],
  };
  static bool canCreate(UserProfile actor) =>
      actor.permissions.contains('users.create') &&
      assignable(actor.role).isNotEmpty;
  static bool canManage(UserProfile actor, User target, String permission) =>
      actor.id != target.id &&
      actor.permissions.contains(permission) &&
      assignable(actor.role).contains(target.role);
  static bool canEdit(UserProfile actor, String role) =>
      actor.role == 'OWNER' &&
      actor.permissions.contains('roles.update') &&
      assignable(actor.role).contains(role);
  static bool allows(String role, String code) => switch (role) {
    'OWNER' => true,
    'ADMIN' => code != 'roles.update' && code != 'subscription.update',
    'EMPLOYEE' =>
      mandatory.contains(code) || _read.contains(code) || _write.contains(code),
    'VIEWER' => mandatory.contains(code) || _read.contains(code),
    _ => false,
  };
}
