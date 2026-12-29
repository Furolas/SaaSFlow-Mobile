import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/health/health_check.dart';
import 'components.dart';
import 'theme.dart';

class DesignPreview extends StatefulWidget {
  const DesignPreview({super.key});
  @override
  State<DesignPreview> createState() => _DesignPreviewState();
}

class _DesignPreviewState extends State<DesignPreview> {
  var section = AppDestination.dashboard;
  final draft = TextEditingController();
  String query = '';
  var state = 'Boş';

  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  void select(AppDestination next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      section = next;
      query = '';
    });
  }

  Future<void> clearDraft(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmationDialog(
        title: 'Taslak temizlensin mi?',
        message: 'Önizleme alanına yazdığınız metin silinecek.',
        action: 'Temizle',
      ),
    );
    if (confirmed == true && mounted) draft.clear();
  }

  @override
  Widget build(BuildContext context) {
    final light = section == AppDestination.leads;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Theme(
        data: light ? AppTheme.light : AppTheme.dark,
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return Scaffold(
              bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
                  ? null
                  : AppBottomNavigation(selected: section, onChanged: select),
              body: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView(
                      key: ValueKey(section),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(AppTheme.gutter),
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.blur_linear,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'SaaSFlow',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 36),
                        Text(switch (section) {
                          AppDestination.dashboard => 'Tasarım önizlemesi',
                          AppDestination.customers => 'Liste önizlemesi',
                          AppDestination.leads => 'Form önizlemesi',
                          AppDestination.more => 'Ekran durumları',
                        }, style: theme.textTheme.headlineLarge),
                        const SizedBox(height: 24),
                        ...switch (section) {
                          AppDestination.dashboard => [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppTheme.lime,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radius,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.layers_outlined,
                                      size: 40,
                                      color: AppTheme.ink,
                                    ),
                                    const SizedBox(height: 28),
                                    Text(
                                      'Yüzeyler',
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(color: AppTheme.ink),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Listeler ve özetler koyu, detaylar ve formlar açık yüzey kullanır.',
                                      style: TextStyle(
                                        color: AppTheme.ink,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const StatCard('Özet kartı'),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              'Formu incele',
                              onPressed: () => select(AppDestination.leads),
                            ),
                          ],
                          AppDestination.customers => [
                            SearchField(
                              label: 'Bileşen ara',
                              onChanged: (value) => setState(
                                () => query = value.trim().toLowerCase(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if ('durum etiketi'.contains(query))
                              const AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Durum etiketi'),
                                    SizedBox(height: 12),
                                    StatusChip(
                                      'Önizleme',
                                      icon: Icons.visibility_outlined,
                                    ),
                                  ],
                                ),
                              )
                            else
                              const EmptyState(
                                'Aramanızla eşleşen bileşen yok.',
                              ),
                          ],
                          AppDestination.leads => [
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Metin alanı',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 16),
                                  AppTextField(
                                    'Örnek metin',
                                    controller: draft,
                                  ),
                                  const SizedBox(height: 16),
                                  SecondaryButton(
                                    'Taslağı temizle',
                                    onPressed: () => clearDraft(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          AppDestination.more => [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final option in ['Boş', 'Yükleme', 'Hata'])
                                  ChoiceChip(
                                    label: Text(option),
                                    selected: state == option,
                                    onSelected: (_) =>
                                        setState(() => state = option),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            switch (state) {
                              'Yükleme' => const LoadingState(
                                label: 'Yükleme örneği',
                              ),
                              'Hata' => ErrorState(
                                'Örnek bağlantı hatası.',
                                onRetry: () => setState(() => state = 'Boş'),
                              ),
                              _ => const EmptyState('Gösterilecek öğe yok.'),
                            },
                            const SizedBox(height: 16),
                            const HealthCheck(),
                          ],
                        },
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
