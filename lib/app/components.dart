import 'package:flutter/material.dart';

import 'theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: Text(label));
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.label, {super.key, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) =>
      OutlinedButton(onPressed: onPressed, child: Text(label));
}

class AppTextField extends StatelessWidget {
  const AppTextField(
    this.label, {
    super.key,
    this.controller,
    this.onChanged,
    this.errorText,
  });
  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(labelText: label, errorText: errorText),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.gutter),
      child: child,
    ),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.icon = Icons.circle_outlined});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 16),
    label: Text(label),
    shape: const StadiumBorder(),
  );
}

class StatCard extends StatelessWidget {
  const StatCard(this.label, {super.key, this.value});
  final String label;
  final String? value;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: AppTheme.gap),
        Text(
          value ?? 'Veri yok',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );
}

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.onChanged, this.label = 'Ara'});
  final ValueChanged<String> onChanged;
  final String label;
  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search_outlined),
      labelText: label,
    ),
  );
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.label = 'Yükleniyor'});
  final String label;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 16),
        Flexible(child: Text(label)),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.inbox_outlined),
        const SizedBox(height: 16),
        Text(message),
      ],
    ),
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState(this.message, {super.key, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline),
        const SizedBox(height: 8),
        Text(message),
        const SizedBox(height: 16),
        SecondaryButton('Tekrar dene', onPressed: onRetry),
      ],
    ),
  );
}

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.action,
  });
  final String title, message, action;
  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(title),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Vazgeç'),
      ),
      PrimaryButton(action, onPressed: () => Navigator.pop(context, true)),
    ],
  );
}

enum AppDestination {
  dashboard('Dashboard', Icons.space_dashboard_outlined),
  customers('Customers', Icons.people_outline),
  leads('Leads', Icons.flag_outlined),
  more('More', Icons.more_horiz);

  const AppDestination(this.label, this.icon);
  final String label;
  final IconData icon;
}

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.selected,
    required this.onChanged,
    this.destinations = AppDestination.values,
  });
  final AppDestination selected;
  final ValueChanged<AppDestination> onChanged;
  final List<AppDestination> destinations;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Material(
            color: AppTheme.charcoal,
            shape: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  for (final item in destinations)
                    Expanded(
                      child: Semantics(
                        selected: item == selected,
                        child: IconButton(
                          tooltip: item.label,
                          onPressed: () => onChanged(item),
                          style: IconButton.styleFrom(
                            shape: const StadiumBorder(),
                            backgroundColor: item == selected
                                ? AppTheme.lime
                                : Colors.transparent,
                            foregroundColor: item == selected
                                ? AppTheme.ink
                                : AppTheme.white,
                            minimumSize: const Size(48, 48),
                          ),
                          icon: Icon(item.icon),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Keep the full label outside the space reserved for the input and icons.
class LabeledField extends StatelessWidget {
  const LabeledField(this.label, {required this.child, super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.titleSmall),
      ),
      const SizedBox(height: 8),
      Semantics(label: label, child: child),
    ],
  );
}
