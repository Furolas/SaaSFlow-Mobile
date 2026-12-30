import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';

String timeLabel(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year} · ${two(local.hour)}:${two(local.minute)}';
}

String failureText(Object error) => error is ApiError
    ? error.kind.description
    : ApiFailure.invalidResponse.description;

class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar(this.name, {super.key, this.radius = 24});
  final String name;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = [
      words.first,
      if (words.length > 1) words.last,
    ].map((word) => word.characters.take(1)).join().toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.lime,
      foregroundColor: AppTheme.ink,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: FittedBox(
          child: Text(
            initials,
            style: TextStyle(
              fontSize: radius * .75,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class Pager extends StatelessWidget {
  const Pager(this.data, this.onPage, {super.key});
  final PaginatedResponse<Object> data;
  final ValueChanged<int> onPage;
  @override
  Widget build(BuildContext context) {
    if (data.totalPages <= 1 && data.page == 0) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Önceki sayfa',
          onPressed: data.page > 0 ? () => onPage(data.page - 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Flexible(
          child: Text(
            data.page >= data.totalPages
                ? 'Son sayfaya dön'
                : '${data.page + 1} / ${data.totalPages}',
          ),
        ),
        IconButton(
          tooltip: 'Sonraki sayfa',
          onPressed: data.page + 1 < data.totalPages
              ? () => onPage(data.page + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

Future<bool> confirmDelete(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) =>
          ConfirmationDialog(title: title, message: message, action: 'Sil'),
    ) ??
    false;

void backToList(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

class CustomerPage extends StatelessWidget {
  const CustomerPage(
    this.title,
    this.child, {
    super.key,
    this.fallback = '/customers',
  });
  final String fallback;
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.light,
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => backToList(context, fallback)),
        title: Text(title),
        backgroundColor: AppTheme.paper,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
              children: [child],
            ),
          ),
        ),
      ),
    ),
  );
}
