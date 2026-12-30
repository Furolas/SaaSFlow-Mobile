import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../customers/providers.dart';
import '../dashboard/providers.dart';
import '../identity/models.dart';
import '../identity/policy.dart';
import '../identity/providers.dart';
import 'models.dart';
import 'repository.dart';

typedef TeamKey = ({Account account, String id});
const manageMembers = 'teams.members.manage';
bool teamAccess(UserProfile user, [String permission = 'teams.read']) =>
    RolePolicy.allows(user.role, 'teams.read') &&
    user.permissions.containsAll(['teams.read', permission]);

final teamRepositoryProvider = Provider(
  (ref) => TeamRepository(ref.watch(apiClientProvider)),
);
void _check(Ref ref, Account account, [String permission = 'teams.read']) {
  final session = ref.read(sessionProvider);
  final user = session.user;
  if (session.phase != Phase.active ||
      user == null ||
      accountOf(user) != account ||
      !teamAccess(user, permission)) {
    throw const ApiError(ApiFailure.forbidden);
  }
}

TeamRepository _source(Ref ref, Account account) {
  ref.watch(sessionProvider);
  _check(ref, account);
  return ref.watch(teamRepositoryProvider);
}

final teamsProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<Team>, DirectoryPage>(
      (ref, key) => _source(ref, key.account).list(key.page),
      retry: (_, _) => null,
    );
final teamProvider = FutureProvider.autoDispose.family<Team, TeamKey>(
  (ref, key) => _source(ref, key.account).get(key.id),
  retry: (_, _) => null,
);
final membersProvider = FutureProvider.autoDispose.family<List<User>, TeamKey>(
  (ref, key) => _source(ref, key.account).members(key.id),
  retry: (_, _) => null,
);

final teamActionsProvider = Provider((ref) => TeamActions(ref));

class TeamActions {
  TeamActions(this.ref);
  final Ref ref;
  TeamRepository get repo => ref.read(teamRepositoryProvider);
  Future<void> save(Account account, String? id, TeamInput input) async {
    _check(ref, account, id == null ? 'teams.create' : 'teams.update');
    if (id == null) {
      await repo.create(input);
    } else {
      await repo.update(id, input);
    }
    if (!ref.mounted) return;
    ref.invalidate(teamsProvider);
    if (id != null) {
      ref.invalidate(teamProvider((account: account, id: id)));
    }
    invalidateDashboard(ref);
  }

  Future<void> delete(TeamKey key) async {
    _check(ref, key.account, 'teams.delete');
    await repo.delete(key.id);
    if (!ref.mounted) return;
    ref.invalidate(teamsProvider);
    ref.invalidate(teamProvider(key));
    ref.invalidate(membersProvider(key));
    invalidateDashboard(ref);
  }

  Future<void> add(TeamKey key, int page, String id) async {
    _check(ref, key.account, manageMembers);
    _check(ref, key.account, 'users.read');
    final users = ref
        .read(usersProvider((account: key.account, page: page)))
        .asData
        ?.value
        .items;
    final members = ref.read(membersProvider(key)).asData?.value;
    if (users == null ||
        members == null ||
        !users.any((u) => u.id == id && u.active)) {
      throw const ApiError(ApiFailure.validation);
    }
    if (members.any((u) => u.id == id)) {
      throw const ApiError(ApiFailure.conflict);
    }
    try {
      await repo.add(key.id, TeamMemberInput(id));
    } on ApiError catch (e) {
      if (ref.mounted && e.kind == ApiFailure.conflict) {
        ref.invalidate(membersProvider(key));
      }
      rethrow;
    }
    if (ref.mounted) {
      ref.invalidate(membersProvider(key));
    }
  }

  Future<void> remove(TeamKey key, String id) async {
    _check(ref, key.account, manageMembers);
    await repo.remove(key.id, id);
    if (ref.mounted) {
      ref.invalidate(membersProvider(key));
    }
  }
}
