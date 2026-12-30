import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/api_models.dart';
import '../auth/session.dart';
import 'dashboard.dart';
import 'repository.dart';

final dashboardRepositoryProvider = Provider(
  (ref) => DashboardRepository(ref.watch(apiClientProvider)),
);

typedef _Account = (String, String);

final _account = Provider.autoDispose<_Account?>((ref) {
  final session = ref.watch(sessionProvider);
  final user = session.user;
  if (session.phase != Phase.active ||
      user == null ||
      !user.permissions.contains('dashboard.read')) {
    return null;
  }
  return (user.companyId, user.id);
});

// Keep previous results during a refresh only within the same account.
final _summary = FutureProvider.autoDispose.family<Dashboard, _Account>(
  (ref, account) => ref.watch(dashboardRepositoryProvider).fetch(),
  retry: (_, _) => null,
);

final dashboardProvider = Provider.autoDispose<AsyncValue<Dashboard>>((ref) {
  final account = ref.watch(_account);
  if (account == null) {
    return AsyncError(const ApiError(ApiFailure.forbidden), StackTrace.current);
  }
  return ref.watch(_summary(account));
});

void invalidateDashboard(Ref ref) => ref.invalidate(_summary);

Future<void> refreshDashboard(WidgetRef ref) async {
  final account = ref.read(_account);
  if (account == null || ref.read(dashboardProvider).isLoading) return;
  try {
    final reload = ref.refresh(_summary(account).future);
    await reload;
  } on ApiError {
    // The screen renders the provider's error and retry action.
  }
}
