import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../customers/providers.dart';
import '../dashboard/providers.dart';
import 'models.dart';
import 'policy.dart';
import 'repository.dart';

typedef UserKey = ({Account account, String id});
typedef DirectoryPage = ({Account account, int page});
typedef Catalog = ({List<Role> roles, List<Permission> permissions});

final userRepositoryProvider = Provider(
  (ref) => UserRepository(ref.watch(apiClientProvider)),
);
final roleRepositoryProvider = Provider(
  (ref) => RoleRepository(ref.watch(apiClientProvider)),
);

UserProfile _actor(Ref ref, Account account) {
  final session = ref.read(sessionProvider);
  final actor = session.user;
  if (session.phase != Phase.active ||
      actor == null ||
      accountOf(actor) != account) {
    throw const ApiError(ApiFailure.forbidden);
  }
  return actor;
}

void _access(Ref ref, Account account, Set<String> permissions) {
  final allowed = ref.watch(
    sessionProvider.select((state) {
      final user = state.user;
      return state.phase == Phase.active &&
          user != null &&
          accountOf(user) == account &&
          user.permissions.containsAll(permissions);
    }),
  );
  if (!allowed) throw const ApiError(ApiFailure.forbidden);
}

final usersProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<User>, DirectoryPage>((ref, key) {
      _access(ref, key.account, {'users.read'});
      return ref.watch(userRepositoryProvider).list(key.page);
    }, retry: (_, _) => null);

final editUserProvider = FutureProvider.autoDispose.family<User, UserKey>((
  ref,
  key,
) async {
  _access(ref, key.account, {'users.read', 'users.update'});
  final actor = _actor(ref, key.account);
  if (actor.id == key.id || RolePolicy.assignable(actor.role).isEmpty) {
    throw const ApiError(ApiFailure.forbidden);
  }
  final target = await ref.watch(userRepositoryProvider).get(key.id);
  if (target.id != key.id ||
      !RolePolicy.canManage(actor, target, 'users.update')) {
    throw const ApiError(ApiFailure.forbidden);
  }
  return target;
}, retry: (_, _) => null);

final catalogProvider = FutureProvider.autoDispose.family<Catalog, Account>((
  ref,
  account,
) async {
  _access(ref, account, {'roles.read', 'permissions.read'});
  final repo = ref.watch(roleRepositoryProvider);
  final roles = await repo.roles();
  final permissions = await repo.permissions();
  return (roles: roles, permissions: permissions);
}, retry: (_, _) => null);

final identityActionsProvider = Provider((ref) => IdentityActions(ref));

class IdentityActions {
  IdentityActions(this.ref);
  final Ref ref;

  Future<void> _write(
    Account account,
    String? id,
    Future<void> Function(UserRepository) send,
  ) async {
    try {
      await send(ref.read(userRepositoryProvider));
    } on ApiError catch (e) {
      if (ref.mounted && e.kind == ApiFailure.forbidden) {
        ref.invalidate(usersProvider);
      }
      rethrow;
    }
    if (!ref.mounted) return;
    ref.invalidate(usersProvider);
    if (id != null) {
      ref.invalidate(editUserProvider((account: account, id: id)));
    }
    invalidateDashboard(ref);
  }

  Future<void> create(Account account, CreateUserRequest body) async {
    final actor = _actor(ref, account);
    if (!RolePolicy.canCreate(actor) ||
        !RolePolicy.assignable(actor.role).contains(body.roleCode)) {
      throw const ApiError(ApiFailure.forbidden);
    }
    await _write(account, null, (repo) => repo.create(body));
  }

  Future<void> update(
    Account account,
    User target,
    UpdateUserRequest body,
  ) async {
    final actor = _actor(ref, account);
    if (!RolePolicy.canManage(actor, target, 'users.update') ||
        !RolePolicy.assignable(actor.role).contains(body.roleCode)) {
      throw const ApiError(ApiFailure.forbidden);
    }
    await _write(account, target.id, (repo) => repo.update(target.id, body));
  }

  Future<void> deactivate(Account account, User target) async {
    if (!target.active ||
        !RolePolicy.canManage(_actor(ref, account), target, 'users.delete')) {
      throw const ApiError(ApiFailure.forbidden);
    }
    await _write(account, target.id, (repo) => repo.deactivate(target.id));
  }

  Future<void> saveRole(
    Account account,
    String id,
    Set<String> selection,
  ) async {
    final actor = _actor(ref, account);
    final catalog = ref.read(catalogProvider(account)).value;
    final role = catalog?.roles.where((item) => item.id == id).firstOrNull;
    if (catalog == null ||
        role == null ||
        !actor.permissions.containsAll(['roles.read', 'permissions.read']) ||
        !RolePolicy.canEdit(actor, role.code) ||
        !selection.containsAll(RolePolicy.mandatory) ||
        !catalog.permissions
            .map((p) => p.code)
            .toSet()
            .containsAll(selection) ||
        selection.any((code) => !RolePolicy.allows(role.code, code))) {
      throw const ApiError(ApiFailure.forbidden);
    }
    try {
      await ref
          .read(roleRepositoryProvider)
          .update(id, UpdateRolePermissionsRequest(selection));
    } on ApiError catch (e) {
      if (ref.mounted && e.kind == ApiFailure.forbidden) {
        ref.invalidate(catalogProvider(account));
      }
      rethrow;
    }
    if (!ref.mounted) return;
    ref.invalidate(catalogProvider(account));
    ref.invalidate(usersProvider);
    ref.invalidate(editUserProvider);
    await ref.read(sessionProvider.notifier).revalidate();
  }
}
