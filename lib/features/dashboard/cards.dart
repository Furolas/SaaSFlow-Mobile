import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import 'dashboard.dart';

class Metrics extends StatelessWidget {
  const Metrics(this.data, {super.key});
  final Dashboard data;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Müşteriler',
        data.customers,
        Icons.people_outline_rounded,
        AppTheme.lime,
      ),
      (
        'Satış fırsatları',
        data.totalLeads,
        Icons.track_changes_rounded,
        AppTheme.charcoal,
      ),
      (
        'Aktif kullanıcılar',
        data.activeUsers,
        Icons.person_outline_rounded,
        AppTheme.charcoal,
      ),
      ('Ekipler', data.teams, Icons.workspaces_outline, AppTheme.paper),
    ];
    return LayoutBuilder(
      builder: (context, size) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = size.maxWidth >= 680 * scale
            ? 4
            : size.maxWidth >= 290 * scale
            ? 2
            : 1;
        final width = (size.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (label, count, icon, color) in items)
              SizedBox(
                width: width,
                child: Card(
                  color: color,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Builder(
                      builder: (context) {
                        final dark = color == AppTheme.charcoal;
                        final ink = dark ? AppTheme.white : AppTheme.ink;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  icon,
                                  color: dark ? AppTheme.lime : ink,
                                  size: 25,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FittedBox(
                                    alignment: Alignment.centerRight,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$count',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge
                                          ?.copyWith(color: ink),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: ink,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

const _colors = {
  LeadStage.fresh: AppTheme.lime,
  LeadStage.contacted: Color(0xffa499ff),
  LeadStage.qualified: Color(0xff75cfff),
  LeadStage.proposal: Color(0xffffc872),
  LeadStage.won: Color(0xff48d9a6),
  LeadStage.lost: Color(0xffff8888),
};

class _Ring extends CustomPainter {
  const _Ring(this.data);
  final Dashboard data;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final rect = (Offset.zero & size).deflate(8);
    if (data.totalLeads == 0) {
      canvas.drawOval(rect, paint..color = Colors.white12);
      return;
    }
    var angle = -math.pi / 2;
    for (final entry in data.leadsByStatus.entries) {
      if (entry.value == 0) continue;
      final sweep = 2 * math.pi * entry.value / data.totalLeads;
      final gap = entry.value == data.totalLeads
          ? 0.0
          : math.min(.05, sweep / 4);
      canvas.drawArc(
        rect,
        angle + gap / 2,
        sweep - gap,
        false,
        paint..color = _colors[entry.key]!,
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(_Ring oldDelegate) => data != oldDelegate.data;
}

class LeadBreakdown extends StatelessWidget {
  const LeadBreakdown(this.data, {super.key});
  final Dashboard data;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final ring = SizedBox.square(
      dimension: 124,
      child: CustomPaint(
        painter: _Ring(data),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(21),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('${data.totalLeads}', style: theme.headlineLarge),
                  const Text('Toplam', style: TextStyle(color: AppTheme.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final legend = Column(
      children: [
        for (final entry in data.leadsByStatus.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Icon(Icons.circle, size: 9, color: _colors[entry.key]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.key.label,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 80),
                  child: Text(
                    '${entry.value}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fırsat dağılımı', style: theme.titleLarge),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, size) {
              if (size.maxWidth <
                  290 * MediaQuery.textScalerOf(context).scale(13) / 13) {
                return Column(
                  children: [ring, const SizedBox(height: 16), legend],
                );
              }
              return Row(
                children: [
                  ring,
                  const SizedBox(width: 16),
                  Expanded(child: legend),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class Usage extends StatelessWidget {
  const Usage(this.data, {super.key});
  final Dashboard data;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Abonelik kullanımı',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        for (final entry in data.quota.entries) ...[
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(entry.key.label),
                Text(
                  '${entry.value.used} / ${entry.value.max}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: entry.value.max == 0
                ? 0
                : (entry.value.used / entry.value.max).clamp(0, 1),
            backgroundColor: Colors.white12,
            color: AppTheme.lime,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ],
    ),
  );
}
