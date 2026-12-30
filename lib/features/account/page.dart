import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';

abstract class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen(this.user, {super.key});
  final UserProfile user;
}

abstract class AccountState<T extends AccountScreen> extends ConsumerState<T> {
  UserProfile get user => widget.user;
  Account get account => accountOf(user);
  bool busy = false;
  int page = 0;
  void go(int value) => setState(() => page = value);
  Future<void> submit(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } on ApiError catch (e) {
      if (mounted) {
        final message = e.code == 'QUOTA_EXCEEDED'
            ? 'Mevcut kullanım seçilen planın sınırlarını aşıyor. Plan değiştirilmedi.'
            : failureText(e);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Widget frame(
    String title,
    Future<void> Function() refresh,
    List<Widget> children,
  ) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      leading: BackButton(onPressed: () => backToList(context, '/more')),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: RefreshIndicator(
            onRefresh: () async {
              if (busy) return;
              try {
                await refresh();
              } on ApiError {
                return;
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
  Widget load<D>(
    String title,
    AsyncValue<D> state,
    Future<void> Function() refresh,
    List<Widget> Function(D) content,
  ) => frame(
    title,
    refresh,
    state.when(
      data: content,
      loading: () => [const LoadingState()],
      error: (e, _) => [
        ErrorState(
          failureText(e),
          onRetry: () async {
            try {
              await refresh();
            } on ApiError {
              return;
            }
          },
        ),
      ],
    ),
  );
}
