import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import 'page.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'providers.dart';

class NotificationsScreen extends AccountScreen {
  const NotificationsScreen(super.user, {super.key});
  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsState();
}

class _NotificationsState extends AccountState<NotificationsScreen> {
  bool get writable => user.permissions.contains('notifications.update');
  Future<void> mark([String? id]) =>
      submit(() => ref.read(accountActionsProvider).mark(account, id: id));
  Widget item(Notification n) {
    final fresh = n.readAt == null;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  fresh
                      ? Icons.mark_email_unread_outlined
                      : Icons.drafts_outlined,
                  color: fresh ? AppTheme.lime : AppTheme.muted,
                ),
                Text(
                  fresh ? 'Yeni' : 'Okundu',
                  style: TextStyle(
                    color: fresh ? AppTheme.lime : AppTheme.muted,
                  ),
                ),
                Text(timeLabel(n.createdAt)),
              ],
            ),
            const SizedBox(height: 12),
            Text(n.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(n.message),
            if (fresh && writable)
              TextButton(
                onPressed: busy ? null : () => mark(n.id),
                child: const Text('Okundu işaretle'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = notificationsProvider((account: account, page: page));
    return load(
      'Bildirimler',
      ref.watch(source),
      () async {
        ref.invalidate(source);
        await ref.read(source.future);
      },
      (data) => [
        if (data.items.isEmpty) const EmptyState('Henüz bildirim yok.'),
        if (writable && data.totalElements > 0)
          PrimaryButton(
            'Tümünü okundu işaretle',
            onPressed: busy ? null : () => mark(),
          ),
        for (final n in data.items) item(n),
        Pager(data, go),
      ],
    );
  }
}

class AuditScreen extends AccountScreen {
  const AuditScreen(super.user, {super.key});
  @override
  ConsumerState<AuditScreen> createState() => _AuditState();
}

class _AuditState extends AccountState<AuditScreen> {
  Widget event(AuditLog log) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Column(
          children: [
            Icon(Icons.radio_button_checked, size: 18, color: AppTheme.lime),
            Expanded(child: VerticalDivider(color: Colors.white24)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeLabel(log.createdAt),
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    log.action,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: AppTheme.lime),
                  ),
                  Text(log.entityType),
                  if (log.entityId != null)
                    Text(
                      log.entityId!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const Divider(height: 24),
                  Text(
                    'İşlemi yapan · ${log.actorId == user.id ? user.fullName : log.actorId}',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final source = auditProvider((account: account, page: page));
    return load(
      'Denetim kayıtları',
      ref.watch(source),
      () async {
        ref.invalidate(source);
        await ref.read(source.future);
      },
      (data) => [
        if (data.items.isEmpty) const EmptyState('Henüz işlem kaydı yok.'),
        for (final log in data.items) event(log),
        Pager(data, go),
      ],
    );
  }
}
