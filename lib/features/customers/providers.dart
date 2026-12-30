import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../dashboard/providers.dart';
import 'models.dart';
import 'repository.dart';

typedef Account = ({String company, String user});
Account accountOf(UserProfile user) => (company: user.companyId, user: user.id);
typedef CustomerQuery = ({Account account, String search, int page});
typedef CustomerKey = ({Account account, String id});
typedef NotesQuery = ({CustomerKey customer, int page});

final customerRepositoryProvider = Provider(
  (ref) => CustomerRepository(ref.watch(apiClientProvider)),
);

UserProfile _authorize(Ref ref, Account account, String permission) {
  final state = ref.read(sessionProvider);
  final user = state.user;
  if (state.phase != Phase.active ||
      user == null ||
      accountOf(user) != account ||
      !user.permissions.contains(permission)) {
    throw const ApiError(ApiFailure.forbidden);
  }
  return user;
}

// Keep read subscriptions tied to the current principal and grant, even
// when another route keeps the old screen mounted.
void watchAccountAccess(Ref ref, Account account, String permission) {
  final allowed = ref.watch(
    sessionProvider.select((state) {
      final user = state.user;
      return state.phase == Phase.active &&
          user != null &&
          accountOf(user) == account &&
          user.permissions.contains(permission);
    }),
  );
  if (!allowed) throw const ApiError(ApiFailure.forbidden);
}

final customersProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<Customer>, CustomerQuery>((ref, key) {
      watchAccountAccess(ref, key.account, 'customers.read');
      return ref
          .watch(customerRepositoryProvider)
          .list(search: key.search, page: key.page);
    }, retry: (_, _) => null);

final customerProvider = FutureProvider.autoDispose
    .family<Customer, CustomerKey>((ref, key) {
      watchAccountAccess(ref, key.account, 'customers.read');
      return ref.watch(customerRepositoryProvider).get(key.id);
    }, retry: (_, _) => null);

final notesProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<CustomerNote>, NotesQuery>((ref, key) {
      watchAccountAccess(ref, key.customer.account, 'notes.read');
      return ref
          .watch(customerRepositoryProvider)
          .notes(key.customer.id, page: key.page);
    }, retry: (_, _) => null);

// Writes are explicit user actions, never retried by a FutureProvider.
final customerActionsProvider = Provider((ref) => CustomerActions(ref));

class CustomerActions {
  CustomerActions(this.ref);
  final Ref ref;
  CustomerRepository get repository => ref.read(customerRepositoryProvider);

  Future<Customer> save(
    Account account,
    CustomerInput input, {
    String? id,
  }) async {
    _authorize(
      ref,
      account,
      id == null ? 'customers.create' : 'customers.update',
    );
    final saved = id == null
        ? await repository.create(input)
        : await repository.update(id, input);
    if (ref.mounted) {
      ref.invalidate(customersProvider);
      ref.invalidate(customerProvider((account: account, id: saved.id)));
      invalidateDashboard(ref);
    }
    return saved;
  }

  Future<void> delete(CustomerKey key) async {
    _authorize(ref, key.account, 'customers.delete');
    await repository.delete(key.id);
    if (ref.mounted) {
      ref.invalidate(customersProvider);
      invalidateDashboard(ref);
    }
  }

  Future<void> addNote(CustomerKey key, String text) async {
    _authorize(ref, key.account, 'notes.create');
    await repository.addNote(key.id, text);
    if (ref.mounted) ref.invalidate(notesProvider);
  }

  Future<void> deleteNote(CustomerKey key, CustomerNote note) async {
    final user = _authorize(ref, key.account, 'notes.delete');
    if (!note.canDelete(user)) throw const ApiError(ApiFailure.forbidden);
    await repository.deleteNote(key.id, note.id);
    if (ref.mounted) ref.invalidate(notesProvider);
  }
}
