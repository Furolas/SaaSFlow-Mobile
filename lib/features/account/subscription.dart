import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../dashboard/dashboard.dart';
import 'page.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'providers.dart';

class SubscriptionScreen extends AccountScreen {
  const SubscriptionScreen(super.user, {super.key});
  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionState();
}

class _SubscriptionState extends AccountState<SubscriptionScreen> {
  Future<void> choose(Plan plan) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: 'Plan değiştirilsin mi?',
        message:
            '${plan.name} planına geçilecek. Bu işlem simülasyondur, ödeme alınmaz.',
        action: 'Planı değiştir',
      ),
    );
    if (ok == true && mounted) {
      await submit(
        () => ref.read(accountActionsProvider).change(account, plan.code),
      );
    }
  }

  Widget quotaLine(Resource r, String value) => SizedBox(
    width: double.infinity,
    child: Semantics(
      container: true,
      label: '${r.label}, $value',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 4,
        children: [Text(r.label), Text(value)],
      ),
    ),
  );
  Widget meter(Resource r, Quota q) {
    final ratio = q.max == 0 ? 0.0 : q.used / q.max;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          quotaLine(r, '${q.used} / ${q.max}  ·  %${(100 * ratio).round()}'),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: ratio.clamp(0, 1),
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              color: AppTheme.lime,
              backgroundColor: Colors.white12,
            ),
          ),
        ],
      ),
    );
  }

  Widget planCard(Plan plan, bool active) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${plan.name} · ${plan.code}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (active)
            const Text('Mevcut plan', style: TextStyle(color: AppTheme.lime)),
          for (final r in Resource.values)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: quotaLine(r, '${plan.limits[r]}'),
            ),
          if (!active && canSwitch(user)) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              '${plan.code} planına geç',
              onPressed: busy ? null : () => choose(plan),
            ),
          ],
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final source = subscriptionProvider(account);
    return load(
      'Abonelik',
      ref.watch(source),
      () async {
        ref.invalidate(source);
        await ref.read(source.future);
      },
      (data) {
        final sub = data.current;
        return [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.workspace_premium_outlined,
                  color: AppTheme.lime,
                  size: 32,
                ),
                const SizedBox(height: 10),
                Text(
                  sub.plan.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text('Başlangıç · ${timeLabel(sub.startedAt)}'),
                Text('Güncelleme · ${timeLabel(sub.updatedAt)}'),
                for (final r in Resource.values) meter(r, sub.quota[r]!),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Planları karşılaştır',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text(
            'Simülasyon · Ödeme alınmaz.',
            style: TextStyle(color: AppTheme.muted),
          ),
          if (data.plans.isEmpty) const EmptyState('Plan kataloğu boş.'),
          for (final plan in data.plans)
            planCard(plan, plan.code == sub.plan.code),
        ];
      },
    );
  }
}
