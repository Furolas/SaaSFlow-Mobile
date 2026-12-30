import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../auth/session.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'providers.dart';

typedef _Choice = ({String id, String label});

class _Picker extends ConsumerStatefulWidget {
  const _Picker(this.account, {required this.users});
  final Account account;
  final bool users;
  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).user;
    final users = widget.users;
    if (user == null ||
        accountOf(user) != widget.account ||
        !user.permissions.contains(users ? 'users.read' : 'customers.read')) {
      return const SizedBox.shrink();
    }
    final directory = assigneesProvider((account: widget.account, page: page));
    final customers = customersProvider((
      account: widget.account,
      search: '',
      page: page,
    ));
    Widget choices(PaginatedResponse<Object> data, List<_Choice> items) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (items.isEmpty)
              Text(
                users
                    ? 'Bu sayfada aktif kullanıcı yok.'
                    : 'Müşteri bulunamadı.',
              ),
            for (final item in items)
              ListTile(
                title: Text(item.label),
                onTap: () => Navigator.pop(context, item),
              ),
            Pager(data, (next) => setState(() => page = next)),
          ],
        );
    return AlertDialog(
      scrollable: true,
      title: Text(users ? 'Sorumlu seç' : 'Müşteri seç'),
      content: SizedBox(
        width: 360,
        child: users
            ? ref
                  .watch(directory)
                  .when(
                    loading: () => const LoadingState(),
                    error: (e, _) => ErrorState(
                      failureText(e),
                      onRetry: () => ref.invalidate(directory),
                    ),
                    data: (data) => choices(data, [
                      for (final item in data.items)
                        if (item.active) (id: item.id, label: item.fullName),
                    ]),
                  )
            : ref
                  .watch(customers)
                  .when(
                    loading: () => const LoadingState(),
                    error: (e, _) => ErrorState(
                      failureText(e),
                      onRetry: () => ref.invalidate(customers),
                    ),
                    data: (data) => choices(data, [
                      for (final item in data.items)
                        (id: item.id, label: item.fullName),
                    ]),
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
      ],
    );
  }
}

class LeadForm extends ConsumerWidget {
  const LeadForm(this.user, {this.id, super.key});
  final UserProfile user;
  final String? id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) {
      return CustomerPage('Yeni fırsat', _Editor(user), fallback: '/leads');
    }
    final provider = leadProvider((account: accountOf(user), id: id!));
    return CustomerPage(
      'Fırsatı düzenle',
      ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              failureText(error),
              onRetry: () => ref.invalidate(provider),
            ),
            data: (lead) => _Editor(user, lead: lead),
          ),
      fallback: '/leads',
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.user, {this.lead});
  final UserProfile user;
  final Lead? lead;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final form = GlobalKey<FormState>();
  late String title = widget.lead?.title ?? '';
  late String value = widget.lead?.estimatedValue.label ?? '';
  late LeadStatus status = widget.lead?.status ?? LeadStatus.fresh;
  late String? customerId = widget.lead?.customerId;
  late String? customerName = widget.lead?.customerName;
  late String? assignee = widget.lead?.assignedUserId;
  String? assigneeName, error;
  bool busy = false;

  Future<void> pick(bool users) async {
    final result = await showDialog<_Choice>(
      context: context,
      builder: (_) => _Picker(accountOf(widget.user), users: users),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (users) {
        assignee = result.id;
        assigneeName = result.label;
      } else {
        customerId = result.id;
        customerName = result.label;
      }
    });
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate() || !isUuid(customerId ?? '')) {
      return;
    }
    final input = LeadInput(
      title: title,
      customerId: customerId!,
      estimatedValue: Amount.parse(value)!,
      status: status,
      assignedUserId: assignee,
    );
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final saved = await ref
          .read(leadActionsProvider)
          .save(accountOf(widget.user), input, original: widget.lead);
      if (!mounted) return;
      if (widget.lead != null && context.canPop()) {
        context.pop();
      } else {
        context.go(
          widget.user.permissions.contains('leads.read')
              ? '/leads/${saved.id}'
              : '/',
        );
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.code == 'QUOTA_EXCEEDED'
            ? 'Satış fırsatı kotanız doldu.'
            : e.kind == ApiFailure.conflict
            ? 'Kayıt çakışması nedeniyle fırsat kaydedilemedi.'
            : failureText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final directory = user.permissions.contains('users.read');
    final other = assignee != null && assignee != user.id;
    final blocked = other && !directory;
    return PopScope(
      canPop: !busy,
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    initialValue: title,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Fırsat başlığı',
                    ),
                    onChanged: (s) => title = s,
                    validator: (s) =>
                        title.trim().length < 3 || title.trim().length > 150
                        ? '3–150 karakter girin.'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed:
                        busy || !user.permissions.contains('customers.read')
                        ? null
                        : () => pick(false),
                    icon: const Icon(Icons.people_outline),
                    label: Text(customerName ?? 'Müşteri seç'),
                  ),
                  if (!isUuid(customerId ?? ''))
                    const Text('Kaydetmek için müşteri seçin.'),
                  const SizedBox(height: 18),
                  TextFormField(
                    initialValue: value,
                    enabled: !busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tahmini satış değeri',
                      errorMaxLines: 3,
                    ),
                    onChanged: (s) => value = s,
                    validator: (s) => Amount.parse(value) == null
                        ? 'Negatif olmayan, en fazla 12 tam ve 2 ondalık basamaklı değer girin.'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<LeadStatus>(
                    initialValue: status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Durum'),
                    items: [
                      for (final stage in LeadStatus.values)
                        DropdownMenuItem(
                          value: stage,
                          child: Text(stage.label),
                        ),
                    ],
                    onChanged: busy ? null : (s) => setState(() => status = s!),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Sorumlu',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    assignee == null
                        ? 'Atanmadı'
                        : other
                        ? assigneeName ?? assignee!
                        : user.fullName,
                  ),
                  if (blocked)
                    const Text(
                      'Mevcut sorumluyu yeniden atama izniniz yok. Kaydetmek için kendinizi seçin veya atamayı açıkça kaldırın. Yalnız durum değişikliği için detayı kullanın.',
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => setState(() {
                                assignee = user.id;
                                assigneeName = null;
                              }),
                        child: const Text('Bana ata'),
                      ),
                      if (directory)
                        TextButton(
                          onPressed: busy ? null : () => pick(true),
                          child: const Text('Kullanıcı seç'),
                        ),
                      if (assignee != null)
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                  assignee = null;
                                  assigneeName = null;
                                }),
                          child: const Text('Atamayı kaldır'),
                        ),
                    ],
                  ),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (busy)
              const LoadingState(label: 'Kaydediliyor')
            else
              PrimaryButton(
                'Kaydet',
                onPressed: blocked || !isUuid(customerId ?? '') ? null : save,
              ),
          ],
        ),
      ),
    );
  }
}
