import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';
import '../identity/models.dart';
import '../identity/providers.dart';
import 'providers.dart';

class TeamDetail extends ConsumerStatefulWidget {
  const TeamDetail(this.user, this.id, {super.key});
  final UserProfile user;
  final String id;
  @override
  ConsumerState<TeamDetail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<TeamDetail> {
  TeamKey get target => (account: accountOf(widget.user), id: widget.id);
  bool busy = false, picking = false;
  int page = 0;
  String? error;
  Future<void> run(
    Future<void> Function(TeamActions) action, {
    bool deleting = false,
  }) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action(ref.read(teamActionsProvider));
      if (!mounted) return;
      if (deleting) {
        backToList(context, '/teams');
        return;
      }
      setState(() {
        picking = false;
        page = 0;
      });
    } on ApiError catch (e) {
      if (mounted) {
        setState(
          () => error = e.kind == ApiFailure.conflict && picking
              ? 'Bu kullanıcı zaten ekip üyesi.'
              : failureText(e),
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> remove(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: 'Üye çıkarılsın mı?',
        message:
            '${user.fullName} yalnızca ekipten çıkarılır. Hesabı silinmez veya pasifleştirilmez.',
        action: 'Çıkar',
      ),
    );
    if (confirmed == true && mounted) {
      await run((a) => a.remove(target, user.id));
    }
  }

  Widget person(User user, {bool candidate = false}) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(top: 10),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.fullName,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          Text(user.email),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(label: Text(user.role)),
              Text(user.active ? 'Aktif' : 'Pasif'),
              if (candidate)
                TextButton(
                  onPressed: busy
                      ? null
                      : () => run((a) => a.add(target, page, user.id)),
                  child: const Text('Ekle'),
                )
              else if (teamAccess(widget.user, manageMembers))
                TextButton(
                  onPressed: busy ? null : () => remove(user),
                  child: const Text('Üyeyi çıkar'),
                ),
            ],
          ),
        ],
      ),
    ),
  );
  Widget candidates(List<User> members) {
    final source = usersProvider((account: target.account, page: page));
    final ids = members.map((u) => u.id).toSet();
    return ref
        .watch(source)
        .when(
          loading: () => const LoadingState(),
          error: (e, _) =>
              ErrorState(failureText(e), onRetry: () => ref.invalidate(source)),
          data: (data) {
            final options = data.items.where(
              (u) => u.active && !ids.contains(u.id),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (options.isEmpty)
                  const EmptyState('Bu sayfada eklenebilecek kullanıcı yok.'),
                for (final u in options) person(u, candidate: true),
                Pager(data, (value) => setState(() => page = value)),
                const Divider(),
              ],
            );
          },
        );
  }

  Widget roster() {
    final source = membersProvider(target);
    return ref
        .watch(source)
        .when(
          loading: () => const LoadingState(),
          error: (e, _) =>
              ErrorState(failureText(e), onRetry: () => ref.invalidate(source)),
          data: (members) {
            final canAdd =
                teamAccess(widget.user, manageMembers) &&
                widget.user.permissions.contains('users.read');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (canAdd)
                  PrimaryButton(
                    picking ? 'Seçimi kapat' : 'Üye ekle',
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            picking = !picking;
                            page = 0;
                            error = null;
                          }),
                  ),
                if (canAdd && picking) candidates(members),
                const SizedBox(height: 20),
                Text(
                  'Ekip üyeleri',
                  style: AppTheme.light.textTheme.titleLarge,
                ),
                if (members.isEmpty) const EmptyState('Henüz üye yok.'),
                for (final user in members) person(user),
              ],
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final source = teamProvider(target);
    return CustomerPage(
      'Ekip detayı',
      ref
          .watch(source)
          .when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              failureText(e),
              onRetry: () => ref.invalidate(source),
            ),
            data: (team) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppTheme.lime,
                        foregroundColor: AppTheme.ink,
                        child: Icon(Icons.hub_outlined),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        team.name,
                        style: AppTheme.light.textTheme.headlineSmall,
                      ),
                      Text('Oluşturuldu · ${timeLabel(team.createdAt)}'),
                      Wrap(
                        children: [
                          if (teamAccess(widget.user, 'teams.update'))
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () =>
                                        context.push('/teams/${team.id}/edit'),
                              child: const Text('Düzenle'),
                            ),
                          if (teamAccess(widget.user, 'teams.delete'))
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () async {
                                      if (await confirmDelete(
                                            context,
                                            'Ekip silinsin mi?',
                                            '${team.name} ve üyelikleri kaldırılır. Kullanıcı hesapları korunur.',
                                          ) &&
                                          mounted) {
                                        await run(
                                          (a) => a.delete(target),
                                          deleting: true,
                                        );
                                      }
                                    },
                              child: const Text(
                                'Ekibi sil',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
                roster(),
              ],
            ),
          ),
      fallback: '/teams',
    );
  }
}
