import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'policy.dart';
import 'providers.dart';

Future<bool> confirmDeactivation(BuildContext context, User user) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: 'Hesap pasifleştirilsin mi?',
        message:
            '${user.fullName} adlı kullanıcının oturumları kapatılacak ve hesaba giriş engellenecek. Kullanıcı kaydı korunacak.',
        action: 'Pasifleştir',
      ),
    ) ??
    false;

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen(this.actor, {super.key});
  final UserProfile actor;
  @override
  ConsumerState<UserListScreen> createState() => _UserListState();
}

class _UserListState extends ConsumerState<UserListScreen> {
  int page = 0;
  String? pending;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> deactivateUser(User user) async {
    if (pending != null ||
        !await confirmDeactivation(context, user) ||
        !mounted) {
      return;
    }
    setState(() => pending = user.id);
    try {
      await ref
          .read(identityActionsProvider)
          .deactivate(accountOf(widget.actor), user);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kullanıcı pasifleştirildi.')),
        );
      }
    } on ApiError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(e))));
      }
    } finally {
      if (mounted) setState(() => pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actor = widget.actor;
    final provider = usersProvider((account: accountOf(actor), page: page));
    final state = ref.watch(provider);
    Future<void> refresh() async {
      try {
        final request = ref.refresh(provider.future);
        await request;
      } on ApiError {
        // The list displays the error and retry action.
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => backToList(context, '/more')),
        title: const Text('Kullanıcılar'),
        actions: [
          if (RolePolicy.canCreate(actor))
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: IconButton.filled(
                tooltip: 'Kullanıcı ekle',
                icon: const Icon(Icons.person_add_alt_1, color: AppTheme.ink),
                onPressed: () => context.push('/users/new'),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(18),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ...state.when<List<Widget>>(
                    loading: () => [
                      const LoadingState(label: 'Kullanıcılar yükleniyor'),
                    ],
                    error: (error, _) => [
                      ErrorState(failureText(error), onRetry: refresh),
                    ],
                    data: (data) => [
                      if (data.items.isEmpty)
                        const EmptyState('Bu sayfada kullanıcı yok.')
                      else ...[
                        Text(
                          '${data.totalElements} kullanıcı',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 12),
                        for (final user in data.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CustomerAvatar(user.fullName),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              user.fullName,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge,
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              user.email,
                                              style: const TextStyle(
                                                color: Color(0xffbbbbbb),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white12,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          user.role,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: .7,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            user.active
                                                ? Icons.check_circle_outline
                                                : Icons.pause_circle_outline,
                                            color: user.active
                                                ? AppTheme.lime
                                                : AppTheme.muted,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(user.active ? 'Aktif' : 'Pasif'),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (user.id == pending)
                                    const LinearProgressIndicator(),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      if (RolePolicy.canManage(
                                        actor,
                                        user,
                                        'users.update',
                                      ))
                                        TextButton.icon(
                                          onPressed: pending != null
                                              ? null
                                              : () => context.push(
                                                  '/users/${user.id}/edit',
                                                ),
                                          icon: const Icon(Icons.edit_outlined),
                                          label: const Text('Düzenle'),
                                        ),
                                      if (user.active &&
                                          RolePolicy.canManage(
                                            actor,
                                            user,
                                            'users.delete',
                                          ))
                                        TextButton.icon(
                                          onPressed: pending != null
                                              ? null
                                              : () => deactivateUser(user),
                                          icon: const Icon(
                                            Icons.person_off_outlined,
                                          ),
                                          label: const Text('Pasifleştir'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: const Color(
                                              0xffffaaa2,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                      Pager(data, (next) {
                        setState(() => page = next);
                        scroll.jumpTo(0);
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
