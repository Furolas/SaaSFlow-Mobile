import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../customers/providers.dart';
import '../dashboard/providers.dart';
import '../identity/providers.dart';
import 'models.dart';
import 'repository.dart';

bool canRead(UserProfile user, String target) {
  if (!user.permissions.contains('$target.read')) return false;
  final manager = user.role == 'OWNER' || user.role == 'ADMIN';
  return switch (target) {
    'subscription' => manager && user.permissions.contains('plans.read'),
    'audit' => manager,
    'profile' || 'notifications' => true,
    _ => false,
  };
}

bool canSwitch(UserProfile user) =>
    canRead(user, 'subscription') &&
    user.role == 'OWNER' &&
    user.permissions.contains('subscription.update');
UserProfile _check(SessionState state, Account account, String target) {
  final user = state.user;
  if (state.phase != Phase.active ||
      user == null ||
      accountOf(user) != account ||
      !canRead(user, target)) {
    throw const ApiError(ApiFailure.forbidden);
  }
  return user;
}

final subscriptionRepositoryProvider = Provider(
  (ref) => SubscriptionRepository(ref.watch(apiClientProvider)),
);
final notificationRepositoryProvider = Provider(
  (ref) => NotificationRepository(ref.watch(apiClientProvider)),
);
final auditRepositoryProvider = Provider(
  (ref) => AuditRepository(ref.watch(apiClientProvider)),
);
typedef Billing = ({Subscription current, List<Plan> plans});
final subscriptionProvider = FutureProvider.autoDispose
    .family<Billing, Account>((ref, account) async {
      _check(ref.watch(sessionProvider), account, 'subscription');
      final repo = ref.watch(subscriptionRepositoryProvider);
      final current = await repo.current();
      if (!ref.mounted) throw const ApiError(ApiFailure.cancelled);
      final plans = await repo.plans();
      return (current: current, plans: plans);
    }, retry: (_, _) => null);
final notificationsProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<Notification>, DirectoryPage>((ref, key) {
      _check(ref.watch(sessionProvider), key.account, 'notifications');
      return ref.watch(notificationRepositoryProvider).list(key.page);
    }, retry: (_, _) => null);
final auditProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<AuditLog>, DirectoryPage>((ref, key) {
      _check(ref.watch(sessionProvider), key.account, 'audit');
      return ref.watch(auditRepositoryProvider).list(key.page);
    }, retry: (_, _) => null);

final accountActionsProvider = Provider((ref) => AccountActions(ref));

class AccountActions {
  AccountActions(this.ref);
  final Ref ref;
  Future<void> change(Account account, String code) async {
    final user = _check(ref.read(sessionProvider), account, 'subscription');
    if (!canSwitch(user)) throw const ApiError(ApiFailure.forbidden);
    final data = ref.read(subscriptionProvider(account)).asData?.value;
    if (data == null ||
        data.current.plan.code == code ||
        !data.plans.any((p) => p.code == code)) {
      throw const ApiError(ApiFailure.validation);
    }
    await ref.read(subscriptionRepositoryProvider).change(PlanChoice(code));
    if (!ref.mounted) return;
    ref.invalidate(subscriptionProvider(account));
    invalidateDashboard(ref);
    ref.invalidate(auditProvider);
  }

  Future<void> mark(Account account, {String? id}) async {
    final user = _check(ref.read(sessionProvider), account, 'notifications');
    if (!user.permissions.contains('notifications.update')) {
      throw const ApiError(ApiFailure.forbidden);
    }
    final repo = ref.read(notificationRepositoryProvider);
    if (id == null) {
      await repo.readAll();
    } else {
      await repo.read(id);
    }
    if (!ref.mounted) return;
    ref.invalidate(notificationsProvider);
    ref.invalidate(auditProvider);
  }
}
