import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';

class CustomerList extends ConsumerStatefulWidget {
  const CustomerList(this.user, this.destinations, {super.key});
  final UserProfile user;
  final List<AppDestination> destinations;
  @override
  ConsumerState<CustomerList> createState() => _CustomerListState();
}

class _CustomerListState extends ConsumerState<CustomerList> {
  Timer? debounce;
  String search = '';
  int page = 0;
  final scroll = ScrollController();

  @override
  void dispose() {
    debounce?.cancel();
    scroll.dispose();
    super.dispose();
  }

  void changeSearch(String value) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 350), () {
      if (search != value.trim()) {
        setState(() {
          search = value.trim();
          page = 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = customersProvider((
      account: accountOf(widget.user),
      search: search,
      page: page,
    ));
    final result = ref.watch(provider);
    Future<void> reload() async {
      try {
        final pending = ref.refresh(provider.future);
        await pending;
      } on ApiError {
        // Render the provider error below the search field.
      }
    }

    return Scaffold(
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : AppBottomNavigation(
              selected: AppDestination.customers,
              destinations: widget.destinations,
              onChanged: (item) => context.go('/${item.name}'),
            ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: RefreshIndicator(
              onRefresh: reload,
              child: ListView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Müşteriler',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ),
                      if (widget.user.permissions.contains('customers.create'))
                        IconButton.filled(
                          tooltip: 'Yeni müşteri',
                          onPressed: () => context.push('/customers/new'),
                          icon: const Icon(Icons.add),
                          style: IconButton.styleFrom(
                            minimumSize: const Size.square(50),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SearchField(
                    label: 'Ad veya e-posta ara',
                    onChanged: changeSearch,
                  ),
                  const SizedBox(height: 20),
                  ...result.when<List<Widget>>(
                    loading: () => [
                      const LoadingState(label: 'Müşteriler yükleniyor'),
                    ],
                    error: (error, _) => [
                      ErrorState(failureText(error), onRetry: reload),
                    ],
                    data: (data) => [
                      if (data.items.isEmpty)
                        EmptyState(
                          search.isEmpty
                              ? 'Bu sayfada müşteri yok.'
                              : 'Aramanızla eşleşen müşteri yok.',
                        )
                      else ...[
                        Text(
                          '${data.totalElements} müşteri',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 12),
                        for (final customer in data.items)
                          _CustomerTile(customer),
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

class _CustomerTile extends StatelessWidget {
  const _CustomerTile(this.customer);
  final Customer customer;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/customers/${customer.id}'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CustomerAvatar(customer.fullName),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      customer.fullName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.muted),
                ],
              ),
              for (final (icon, value) in [
                (Icons.alternate_email, customer.email),
                (Icons.phone_outlined, customer.phone),
              ])
                if (value != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Icon(icon, size: 18, color: AppTheme.muted),
                        const SizedBox(width: 10),
                        Expanded(child: Text(value)),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    ),
  );
}
