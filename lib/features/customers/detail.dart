import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import 'models.dart';
import 'notes.dart';
import 'providers.dart';
import 'widgets.dart';

class CustomerDetail extends ConsumerStatefulWidget {
  const CustomerDetail(this.user, this.id, {super.key});
  final UserProfile user;
  final String id;
  @override
  ConsumerState<CustomerDetail> createState() => _CustomerDetailState();
}

class _CustomerDetailState extends ConsumerState<CustomerDetail> {
  bool deleting = false;
  String? message;
  Future<void> remove(Customer customer) async {
    if (deleting) return;
    final confirmed = await confirmDelete(
      context,
      'Müşteri silinsin mi?',
      '${customer.fullName} ve tüm müşteri notları kalıcı olarak silinecek.',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      deleting = true;
      message = null;
    });
    try {
      await ref.read(customerActionsProvider).delete((
        account: accountOf(widget.user),
        id: customer.id,
      ));
      if (mounted) context.go('/customers');
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        deleting = false;
        message = e.kind == ApiFailure.conflict
            ? 'Bu müşteriye bağlı satış fırsatları var. Bağlantılar kaldırılmadan müşteri silinemez.'
            : failureText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = (account: accountOf(widget.user), id: widget.id);
    final provider = customerProvider(key);
    final permissions = widget.user.permissions;
    return CustomerPage(
      'Müşteri detayı',
      ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) =>
                error is ApiError && error.kind == ApiFailure.notFound
                ? Column(
                    children: [
                      const EmptyState('Müşteri bulunamadı.'),
                      TextButton(
                        onPressed: () => context.go('/customers'),
                        child: const Text('Listeye dön'),
                      ),
                    ],
                  )
                : ErrorState(
                    failureText(error),
                    onRetry: () => ref.invalidate(provider),
                  ),
            data: (customer) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: CustomerAvatar(customer.fullName, radius: 38),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        customer.fullName,
                        textAlign: TextAlign.center,
                        style: AppTheme.light.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      for (final (label, value) in [
                        ('E-posta', customer.email ?? 'Belirtilmedi'),
                        ('Telefon', customer.phone ?? 'Belirtilmedi'),
                        ('Oluşturulma', timeLabel(customer.createdAt)),
                        ('Güncellenme', timeLabel(customer.updatedAt)),
                      ]) ...[
                        const Divider(height: 24),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Color(0xff595959),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (permissions.contains('customers.update') ||
                          permissions.contains('customers.delete')) ...[
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (permissions.contains('customers.update'))
                              FilledButton.icon(
                                onPressed: deleting
                                    ? null
                                    : () => context.push(
                                        '/customers/${customer.id}/edit',
                                      ),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Düzenle'),
                              ),
                            if (permissions.contains('customers.delete'))
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red.shade800,
                                ),
                                onPressed: deleting
                                    ? null
                                    : () => remove(customer),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Sil'),
                              ),
                          ],
                        ),
                      ],
                      if (deleting) const LinearProgressIndicator(),
                      if (message != null)
                        Text(
                          message!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                    ],
                  ),
                ),
                if (permissions.contains('notes.read') ||
                    permissions.contains('notes.create')) ...[
                  const SizedBox(height: 24),
                  AbsorbPointer(
                    absorbing: deleting,
                    child: CustomerNotes(widget.user, key),
                  ),
                ],
              ],
            ),
          ),
    );
  }
}
