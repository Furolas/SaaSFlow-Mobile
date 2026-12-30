import 'package:flutter/material.dart';

import '../teams/providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import 'cards.dart';
import 'providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.destinations,
  });
  final UserProfile user;
  final List<AppDestination> destinations;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final usageKey = GlobalKey();

  Future<void> refresh() => refreshDashboard(ref);

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    if (!user.permissions.contains('dashboard.read')) {
      return const SizedBox.shrink();
    }
    final result = ref.watch(dashboardProvider);
    final theme = Theme.of(context).textTheme;
    final profile = user.permissions.contains('profile.read');
    final notifications = user.permissions.contains('notifications.read');
    return Scaffold(
      bottomNavigationBar: AppBottomNavigation(
        selected: AppDestination.dashboard,
        destinations: widget.destinations,
        onChanged: (item) => context.go('/${item.name}'),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.layers_rounded,
                            color: AppTheme.lime,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              user.companyName,
                              style: theme.titleMedium,
                            ),
                          ),
                          if (notifications)
                            IconButton(
                              tooltip: 'Bildirimler · Önizleme',
                              icon: const Icon(
                                Icons.notifications_none_rounded,
                              ),
                              onPressed: () => context.push('/notifications'),
                            ),
                          if (profile)
                            IconButton(
                              tooltip: 'Profil',
                              onPressed: () => context.push('/profile'),
                              icon: CircleAvatar(
                                radius: 18,
                                backgroundColor: AppTheme.paper,
                                foregroundColor: AppTheme.ink,
                                child: Text(
                                  user.fullName
                                      .trim()
                                      .characters
                                      .first
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Merhaba, ${user.fullName.trim().split(RegExp(r'\s+')).first}',
                        style: theme.headlineLarge,
                      ),
                      const SizedBox(height: 20),
                      ...result.when<List<Widget>>(
                        loading: () => [
                          const LoadingState(label: 'Özet yükleniyor'),
                          const SizedBox(height: 16),
                          for (final height in [116.0, 116.0, 240.0])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(child: SizedBox(height: height)),
                            ),
                        ],
                        error: (error, _) => [
                          ErrorState(
                            error is ApiError
                                ? error.kind.description
                                : ApiFailure.invalidResponse.description,
                            onRetry: refresh,
                          ),
                        ],
                        data: (data) => [
                          Metrics(data),
                          const SizedBox(height: 16),
                          if (data.emptyCrm) ...[
                            const EmptyState(
                              'Henüz müşteri veya satış fırsatı yok.',
                            ),
                            const SizedBox(height: 16),
                          ],
                          LeadBreakdown(data),
                          const SizedBox(height: 20),
                          Text('Hızlı işlemler', style: theme.titleLarge),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (teamAccess(user))
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/teams'),
                                  icon: const Icon(Icons.hub_outlined),
                                  label: const Text('Ekip listesi'),
                                ),
                              if (teamAccess(user, 'teams.create'))
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/teams/new'),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Yeni ekip'),
                                ),
                              if (user.permissions.contains('customers.read'))
                                OutlinedButton.icon(
                                  onPressed: () => context.go('/customers'),
                                  icon: const Icon(Icons.people_outline),
                                  label: const Text('Müşteriler'),
                                ),
                              if (user.permissions.contains('customers.create'))
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/customers/new'),
                                  icon: const Icon(Icons.person_add_alt),
                                  label: const Text('Yeni müşteri'),
                                ),
                              if (user.permissions.contains('leads.read'))
                                OutlinedButton.icon(
                                  onPressed: () => context.go('/leads'),
                                  icon: const Icon(Icons.flag_outlined),
                                  label: const Text('Fırsatlar'),
                                ),
                              if (user.permissions.containsAll([
                                'leads.create',
                                'customers.read',
                              ]))
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/leads/new'),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Yeni fırsat'),
                                ),
                              if (profile)
                                OutlinedButton.icon(
                                  onPressed: () => context.push('/profile'),
                                  icon: const Icon(Icons.person_outline),
                                  label: const Text('Profilim'),
                                ),
                              OutlinedButton.icon(
                                onPressed: () => Scrollable.ensureVisible(
                                  usageKey.currentContext!,
                                  duration: const Duration(milliseconds: 300),
                                ),
                                icon: const Icon(Icons.donut_small_outlined),
                                label: const Text('Kotalar'),
                              ),
                              OutlinedButton.icon(
                                onPressed: result.isLoading ? null : refresh,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Yenile'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Usage(data, key: usageKey),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
