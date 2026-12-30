import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../customers/providers.dart';
import '../dashboard/providers.dart';
import 'models.dart';
import 'repository.dart';

typedef LeadKey = ({Account account, String id});
typedef LeadQuery = ({Account account, LeadStatus? status, int page});
typedef ActivityQuery = ({LeadKey lead, int page});

final leadRepositoryProvider = Provider(
  (ref) => LeadRepository(ref.watch(apiClientProvider)),
);

UserProfile _require(Ref ref, Account account, String permission) {
  final session = ref.read(sessionProvider);
  final user = session.user;
  if (session.phase != Phase.active ||
      user == null ||
      accountOf(user) != account ||
      !user.permissions.contains(permission)) {
    throw const ApiError(ApiFailure.forbidden);
  }
  return user;
}

final leadsProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<Lead>, LeadQuery>((ref, key) {
      _require(ref, key.account, 'leads.read');
      return ref
          .watch(leadRepositoryProvider)
          .list(status: key.status, page: key.page);
    }, retry: (_, _) => null);

final leadProvider = FutureProvider.autoDispose.family<Lead, LeadKey>((
  ref,
  key,
) {
  _require(ref, key.account, 'leads.read');
  return ref.watch(leadRepositoryProvider).get(key.id);
}, retry: (_, _) => null);

final activitiesProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<LeadActivity>, ActivityQuery>((ref, key) {
      _require(ref, key.lead.account, 'activities.read');
      return ref
          .watch(leadRepositoryProvider)
          .activities(key.lead.id, page: key.page);
    }, retry: (_, _) => null);

final assigneesProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<Assignee>, ({Account account, int page})>((
      ref,
      key,
    ) {
      _require(ref, key.account, 'users.read');
      return ref.watch(leadRepositoryProvider).users(key.page);
    }, retry: (_, _) => null);

final leadActionsProvider = Provider((ref) => LeadActions(ref));

class LeadActions {
  LeadActions(this.ref);
  final Ref ref;
  LeadRepository get repo => ref.read(leadRepositoryProvider);
  void _changed(LeadKey key, {bool deleted = false}) {
    if (!ref.mounted) return;
    ref.invalidate(leadsProvider);
    invalidateDashboard(ref);
    if (!deleted) {
      ref.invalidate(leadProvider(key));
      ref.invalidate(activitiesProvider);
    }
  }

  Future<Lead> save(Account account, LeadInput input, {Lead? original}) async {
    final user = _require(
      ref,
      account,
      original == null ? 'leads.create' : 'leads.update',
    );
    if (original?.customerId != input.customerId) {
      _require(ref, account, 'customers.read');
    }
    if (input.assignedUserId != null && input.assignedUserId != user.id) {
      _require(ref, account, 'users.read');
    }
    final saved = await repo.save(input, id: original?.id);
    _changed((account: account, id: saved.id));
    return saved;
  }

  Future<void> changeStatus(LeadKey key, LeadStatus status) async {
    _require(ref, key.account, 'leads.update');
    await repo.status(key.id, LeadStatusUpdate(status));
    _changed(key);
  }

  Future<void> delete(LeadKey key) async {
    _require(ref, key.account, 'leads.delete');
    await repo.delete(key.id);
    _changed(key, deleted: true);
  }

  Future<void> addActivity(LeadKey key, String text) async {
    _require(ref, key.account, 'activities.create');
    await repo.addActivity(key.id, text);
    if (ref.mounted) ref.invalidate(activitiesProvider);
  }
}
