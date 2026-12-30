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
import 'list.dart';
import 'models.dart';
import 'providers.dart';

class LeadDetail extends ConsumerStatefulWidget {
  const LeadDetail(this.user, this.id, {super.key});
  final UserProfile user;
  final String id;
  @override
  ConsumerState<LeadDetail> createState() => _LeadDetailState();
}

class _LeadDetailState extends ConsumerState<LeadDetail> {
  LeadKey get leadKey => (account: accountOf(widget.user), id: widget.id);
  final draft = TextEditingController();
  bool busy = false;
  int page = 0;
  String? error, activityMessage;
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  Future<void> mutate({LeadStatus? status, bool remove = false}) async {
    if (busy) return;
    if (remove) {
      final confirmed = await confirmDelete(
        context,
        'Fırsat silinsin mi?',
        'Bu satış fırsatı ve aktivite geçmişi kalıcı olarak silinecek.',
      );
      if (!confirmed || !mounted) return;
    }
    final adding = !remove && status == null;
    if (adding) {
      final problem = activityError(draft.text);
      if (problem != null) {
        setState(() => activityMessage = problem);
        return;
      }
    }
    final actions = ref.read(leadActionsProvider);
    setState(() {
      busy = true;
      error = null;
      activityMessage = null;
    });
    try {
      if (remove) {
        await actions.delete(leadKey);
        if (mounted) context.go('/leads');
      } else if (status != null) {
        await actions.changeStatus(leadKey, status);
        page = 0;
      } else {
        await actions.addActivity(leadKey, draft.text);
        if (!mounted) return;
        draft.clear();
        page = 0;
        if (!widget.user.permissions.contains('activities.read')) {
          activityMessage = 'Aktivite eklendi.';
        }
      }
    } on ApiError catch (e) {
      if (adding) {
        activityMessage = failureText(e);
      } else {
        error = failureText(e);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String author(String? id) => id == null
      ? 'Atanmadı'
      : id == widget.user.id
      ? widget.user.fullName
      : id;

  @override
  Widget build(BuildContext context) {
    final provider = leadProvider(leadKey);
    final history = activitiesProvider((lead: leadKey, page: page));
    final permissions = widget.user.permissions;
    final theme = AppTheme.light.textTheme;
    return CustomerPage(
      'Fırsat detayı',
      ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              failureText(error),
              onRetry: () => ref.invalidate(provider),
            ),
            data: (lead) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(lead.title, style: theme.titleLarge),
                      const SizedBox(height: 8),
                      Text(lead.customerName, style: theme.bodyLarge),
                      const SizedBox(height: 22),
                      const Text('Tahmini satış değeri'),
                      Text(
                        lead.estimatedValue.label,
                        style: theme.headlineLarge,
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge(lead.status),
                          if (permissions.contains('leads.update'))
                            PopupMenuButton<LeadStatus>(
                              enabled: !busy,
                              tooltip: 'Durumu değiştir',
                              icon: const Icon(Icons.swap_horiz),
                              onSelected: (status) {
                                if (status != lead.status) {
                                  mutate(status: status);
                                }
                              },
                              itemBuilder: (_) => [
                                for (final status in LeadStatus.values)
                                  PopupMenuItem(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (lead.status == LeadStatus.lost)
                        const Row(
                          children: [
                            Icon(Icons.cancel_outlined, color: Colors.red),
                            SizedBox(width: 8),
                            Expanded(child: Text('Satış kaybedildi')),
                          ],
                        )
                      else
                        Row(
                          children: [
                            for (final stage in LeadStatus.values.where(
                              (s) => s != LeadStatus.lost,
                            ))
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Container(
                                    height: 7,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: stage.index <= lead.status.index
                                          ? leadColors[stage]
                                          : Colors.black12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      for (final (label, value) in [
                        ('Sorumlu', author(lead.assignedUserId)),
                        ('Oluşturulma', timeLabel(lead.createdAt)),
                        ('Güncellenme', timeLabel(lead.updatedAt)),
                      ]) ...[
                        const Divider(height: 22),
                        Text(label, style: theme.bodySmall),
                        Text(value, style: theme.titleMedium),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        children: [
                          if (permissions.contains('leads.update'))
                            FilledButton.icon(
                              onPressed: busy
                                  ? null
                                  : () =>
                                        context.push('/leads/${lead.id}/edit'),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Düzenle'),
                            ),
                          if (permissions.contains('leads.delete'))
                            TextButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => mutate(remove: true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red.shade800,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Sil'),
                            ),
                        ],
                      ),
                      if (error != null)
                        Text(
                          error!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      if (busy) const LinearProgressIndicator(),
                    ],
                  ),
                ),
                if (permissions.contains('activities.read') ||
                    permissions.contains('activities.create')) ...[
                  const SizedBox(height: 24),
                  Text('Aktivite geçmişi', style: theme.titleLarge),
                  const SizedBox(height: 14),
                  if (permissions.contains('activities.create')) ...[
                    TextField(
                      controller: draft,
                      minLines: 2,
                      maxLines: 5,
                      enabled: !busy,
                      decoration: const InputDecoration(
                        labelText: 'Yeni aktivite',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: PrimaryButton(
                        'Aktivite ekle',
                        onPressed: busy ? null : () => mutate(),
                      ),
                    ),
                  ],
                  if (activityMessage != null) Text(activityMessage!),
                  const SizedBox(height: 14),
                  if (permissions.contains('activities.read'))
                    ...ref
                        .watch(history)
                        .when<List<Widget>>(
                          loading: () => [const LoadingState()],
                          error: (error, _) => [
                            ErrorState(
                              failureText(error),
                              onRetry: () => ref.invalidate(history),
                            ),
                          ],
                          data: (data) => [
                            if (data.items.isEmpty)
                              const EmptyState('Henüz aktivite yok.'),
                            for (final item in data.items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: AppCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(switch (item.type) {
                                        'STATUS_CHANGE' => 'Durum değişikliği',
                                        'NOTE' => 'Not',
                                        _ => item.type,
                                      }, style: theme.titleMedium),
                                      const SizedBox(height: 8),
                                      Text(item.text),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Yazar · ${author(item.authorId)}',
                                        style: theme.bodySmall,
                                      ),
                                      Text(
                                        timeLabel(item.createdAt),
                                        style: theme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            Pager(data, (next) => setState(() => page = next)),
                          ],
                        ),
                ],
              ],
            ),
          ),
      fallback: '/leads',
    );
  }
}
