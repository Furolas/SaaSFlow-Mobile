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
import 'providers.dart';

class TeamListScreen extends ConsumerStatefulWidget {
  const TeamListScreen(this.user, {super.key});
  final UserProfile user;
  @override
  ConsumerState<TeamListScreen> createState() => _TeamListState();
}

class _TeamListState extends ConsumerState<TeamListScreen> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final source = teamsProvider((account: accountOf(widget.user), page: page));
    final state = ref.watch(source);
    return Scaffold(
      backgroundColor: AppTheme.ink,
      appBar: AppBar(
        leading: BackButton(onPressed: () => backToList(context, '/more')),
        title: const Text('Ekipler'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: RefreshIndicator(
              onRefresh: () async {
                try {
                  ref.invalidate(source);
                  await ref.read(source.future);
                } on ApiError {
                  return;
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                children: [
                  if (teamAccess(widget.user, 'teams.create')) ...[
                    PrimaryButton(
                      'Yeni ekip',
                      onPressed: () => context.push('/teams/new'),
                    ),
                    const SizedBox(height: 18),
                  ],
                  state.when(
                    loading: () => const LoadingState(),
                    error: (e, _) => ErrorState(
                      failureText(e),
                      onRetry: () => ref.invalidate(source),
                    ),
                    data: (data) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (data.items.isEmpty)
                          const EmptyState('Henüz ekip yok.'),
                        for (final team in data.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: AppTheme.charcoal,
                              borderRadius: BorderRadius.circular(24),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                leading: const CircleAvatar(
                                  backgroundColor: AppTheme.lime,
                                  foregroundColor: AppTheme.ink,
                                  child: Icon(Icons.hub_outlined),
                                ),
                                title: Text(
                                  team.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(timeLabel(team.createdAt)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push('/teams/${team.id}'),
                              ),
                            ),
                          ),
                        Pager(data, (value) => setState(() => page = value)),
                      ],
                    ),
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

class TeamForm extends ConsumerStatefulWidget {
  const TeamForm(this.user, {this.id, super.key});
  final UserProfile user;
  final String? id;
  @override
  ConsumerState<TeamForm> createState() => _TeamFormState();
}

class _TeamFormState extends ConsumerState<TeamForm> {
  final form = GlobalKey<FormState>();
  String name = '';
  bool busy = false;
  String? error;
  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(teamActionsProvider)
          .save(accountOf(widget.user), widget.id, TeamInput(name));
      if (mounted) {
        backToList(context, '/teams');
      }
    } on ApiError catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e.code == 'QUOTA_EXCEEDED'
              ? 'Ekip kotanız doldu. Abonelik kullanımınızı kontrol edin.'
              : e.kind == ApiFailure.conflict
              ? 'Bu ekip adı şirketinizde zaten kullanılıyor.'
              : failureText(e);
        });
      }
    }
  }

  Widget fields(String initial) => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        TextFormField(
          initialValue: initial,
          enabled: !busy,
          onSaved: (value) => name = value!,
          validator: TeamInput.validate,
          onChanged: (_) {
            if (error != null) {
              setState(() => error = null);
            }
          },
          onFieldSubmitted: (_) => save(),
          decoration: InputDecoration(
            labelText: 'Ekip adı',
            filled: true,
            fillColor: Colors.white,
            errorText: error,
            errorMaxLines: 4,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          busy ? 'Kaydediliyor…' : 'Kaydet',
          onPressed: busy ? null : save,
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    if (id == null) {
      return CustomerPage('Yeni ekip', fields(''), fallback: '/teams');
    }
    final source = teamProvider((account: accountOf(widget.user), id: id));
    return CustomerPage(
      'Ekibi düzenle',
      ref
          .watch(source)
          .when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              failureText(e),
              onRetry: () => ref.invalidate(source),
            ),
            data: (team) => fields(team.name),
          ),
      fallback: '/teams/$id',
    );
  }
}
