import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';
import 'status.dart';
import 'providers.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final LeadStatus status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: leadColors[status],
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      status.label,
      style: const TextStyle(
        color: AppTheme.ink,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    ),
  );
}

class LeadList extends ConsumerStatefulWidget {
  const LeadList(this.user, this.destinations, {super.key});
  final UserProfile user;
  final List<AppDestination> destinations;
  @override
  ConsumerState<LeadList> createState() => _LeadListState();
}

class _LeadListState extends ConsumerState<LeadList> {
  LeadStatus? filter;
  int page = 0;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = leadsProvider((
      account: accountOf(widget.user),
      status: filter,
      page: page,
    ));
    final result = ref.watch(provider);
    final theme = Theme.of(context).textTheme;
    Future<void> reload() async {
      try {
        final pending = ref.refresh(provider.future);
        await pending;
      } on ApiError {
        // ErrorState offers a manual retry.
      }
    }

    return Scaffold(
      bottomNavigationBar: AppBottomNavigation(
        selected: AppDestination.leads,
        destinations: widget.destinations,
        onChanged: (item) => context.go('/${item.name}'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: RefreshIndicator(
              onRefresh: reload,
              child: ListView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Satış fırsatları',
                          style: theme.headlineLarge,
                        ),
                      ),
                      if (widget.user.permissions.containsAll([
                        'leads.create',
                        'customers.read',
                      ]))
                        IconButton.filled(
                          tooltip: 'Yeni fırsat',
                          onPressed: () => context.push('/leads/new'),
                          icon: const Icon(Icons.add),
                          style: IconButton.styleFrom(
                            minimumSize: const Size.square(50),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final status in <LeadStatus?>[
                          null,
                          ...LeadStatus.values,
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              showCheckmark: false,
                              label: Text(status?.label ?? 'Tümü'),
                              selected: filter == status,
                              selectedColor: AppTheme.lime,
                              backgroundColor: AppTheme.charcoal,
                              side: BorderSide.none,
                              shape: const StadiumBorder(),
                              labelStyle: TextStyle(
                                color: filter == status
                                    ? AppTheme.ink
                                    : Colors.white,
                              ),
                              onSelected: (_) => setState(() {
                                filter = status;
                                page = 0;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...result.when<List<Widget>>(
                    loading: () => [
                      const LoadingState(label: 'Fırsatlar yükleniyor'),
                    ],
                    error: (error, _) => [
                      ErrorState(failureText(error), onRetry: reload),
                    ],
                    data: (data) => [
                      if (data.items.isEmpty)
                        EmptyState(
                          filter == null
                              ? 'Henüz satış fırsatı yok.'
                              : 'Bu durumda fırsat yok.',
                        )
                      else ...[
                        Text(
                          '${data.totalElements} fırsat',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 12),
                        for (final lead in data.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.push('/leads/${lead.id}'),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              lead.title,
                                              style: theme.titleLarge,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_outward,
                                            size: 21,
                                            color: AppTheme.muted,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person_outline,
                                            size: 18,
                                            color: AppTheme.muted,
                                          ),
                                          const SizedBox(width: 7),
                                          Expanded(
                                            child: Text(lead.customerName),
                                          ),
                                        ],
                                      ),
                                      const Divider(
                                        height: 32,
                                        color: Colors.white12,
                                      ),
                                      SizedBox(
                                        width: double.infinity,
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 10,
                                          runSpacing: 10,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Tahmini değer',
                                                  style: TextStyle(
                                                    color: AppTheme.muted,
                                                  ),
                                                ),
                                                Text(
                                                  lead.estimatedValue.label,
                                                  style: theme.titleLarge,
                                                ),
                                              ],
                                            ),
                                            StatusBadge(lead.status),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                      Pager(data, (next) {
                        setState(() => page = next);
                        scroll.jumpTo(0);
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
