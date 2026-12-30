import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import '../customers/providers.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'policy.dart';
import 'providers.dart';

const _modules = {
  'company': 'Şirket',
  'dashboard': 'Dashboard',
  'customers': 'Müşteriler',
  'notes': 'Müşteri notları',
  'leads': 'Satış fırsatları',
  'activities': 'Aktiviteler',
  'users': 'Kullanıcılar',
  'roles': 'Roller',
  'permissions': 'İzin kataloğu',
  'teams': 'Ekipler',
  'plans': 'Planlar',
  'subscription': 'Abonelik',
  'profile': 'Profil',
  'notifications': 'Bildirimler',
  'audit': 'Denetim',
};

class RoleScreen extends ConsumerStatefulWidget {
  const RoleScreen(this.actor, {super.key});
  final UserProfile actor;
  @override
  ConsumerState<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends ConsumerState<RoleScreen> {
  String? selected;
  Set<String>? draft;
  bool busy = false;
  String? message;
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<bool> discard() async {
    if (busy) return false;
    if (draft == null) return true;
    return await showDialog<bool>(
          context: context,
          builder: (_) => const ConfirmationDialog(
            title: 'Kaydedilmemiş değişiklikler',
            message: 'Bu rol için yaptığınız değişiklikler kaybolacak.',
            action: 'Değişiklikleri bırak',
          ),
        ) ??
        false;
  }

  Future<void> leave() async {
    if (!await discard() || !mounted) return;
    setState(() => draft = null);
    backToList(context, '/more');
  }

  Future<void> select(Role role) async {
    if (role.id == selected || !await discard() || !mounted) return;
    setState(() {
      selected = role.id;
      draft = null;
      message = null;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> save(Role role) async {
    final selection = draft;
    if (busy || selection == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: 'İzinler güncellensin mi?',
        message:
            '${role.code} rolündeki tüm kullanıcıların erişimi değişecek. Eklenen izin sayısı ${selection.difference(role.permissionCodes).length}, kaldırılan izin sayısı ${role.permissionCodes.difference(selection).length}.',
        action: 'Onayla',
      ),
    );
    if (!mounted || confirmed != true || busy || !setEquals(selection, draft)) {
      return;
    }
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await ref
          .read(identityActionsProvider)
          .saveRole(accountOf(widget.actor), role.id, selection);
      if (!mounted) return;
      draft = null;
      message = 'İzinler kaydedildi.';
    } on ApiError catch (e) {
      if (e.kind == ApiFailure.forbidden) draft = null;
      message = failureText(e);
    } finally {
      if (mounted && scroll.hasClients) scroll.jumpTo(0);
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = accountOf(widget.actor);
    final provider = catalogProvider(account);
    final state = ref.watch(provider);
    final data = state.value;
    final roles = [...?data?.roles]
      ..sort(
        (a, b) => RolePolicy.roles
            .indexOf(a.code)
            .compareTo(RolePolicy.roles.indexOf(b.code)),
      );
    final role =
        roles.where((r) => r.id == selected).firstOrNull ?? roles.firstOrNull;
    final editable =
        role != null && RolePolicy.canEdit(widget.actor, role.code);
    final changes = draft != null && editable;
    final canSave = changes && !busy && !state.isLoading && !state.hasError;
    final groups = <String, List<Permission>>{};
    if (data != null) {
      for (final item in data.permissions) {
        final module = item.code.split('.').first;
        (groups[module] ??= []).add(item);
      }
    }

    return PopScope(
      canPop: !changes && !busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !busy) leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Roller ve izinler'),
          leading: BackButton(onPressed: busy ? null : leave),
        ),
        bottomNavigationBar: !changes
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          'İptal',
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                  draft = null;
                                  message = null;
                                }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          busy ? 'Kaydediliyor' : 'Kaydet',
                          onPressed: canSave ? () => save(role) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  if (state.isLoading)
                    const LoadingState(label: 'İzinler yükleniyor')
                  else if (state.hasError)
                    ErrorState(
                      failureText(state.error!),
                      onRetry: () => ref.invalidate(provider),
                    )
                  else if (role == null || groups.isEmpty)
                    const EmptyState('Rol veya izin bulunamadı.')
                  else ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final item in roles)
                          ChoiceChip(
                            showCheckmark: false,
                            label: Text(item.code),
                            selected: role.id == item.id,
                            selectedColor: AppTheme.lime,
                            backgroundColor: AppTheme.charcoal,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            labelStyle: TextStyle(
                              color: role.id == item.id
                                  ? AppTheme.ink
                                  : Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: busy ? null : (_) => select(item),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      role.name == role.code
                          ? switch (role.code) {
                              'OWNER' => 'Hesap sahibi',
                              'ADMIN' => 'Yönetici',
                              'EMPLOYEE' => 'Çalışan',
                              'VIEWER' => 'Görüntüleyici',
                              _ => role.name,
                            }
                          : role.name,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(draft ?? role.permissionCodes).length} izin · ${editable ? 'Düzenlenebilir' : 'Salt okunur'}',
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(message!),
                      ),
                    const SizedBox(height: 18),
                    for (final group in groups.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  18,
                                  18,
                                  6,
                                ),
                                child: Text(
                                  _modules[group.key] ?? group.key,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              for (final permission in group.value)
                                _permissionRow(
                                  permission,
                                  role,
                                  editable && !busy,
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _permissionRow(Permission permission, Role role, bool editable) {
    final code = permission.code;
    final fixed = RolePolicy.mandatory.contains(code);
    final allowed = RolePolicy.allows(role.code, code);
    final selection = draft ?? role.permissionCodes;
    final explanation = fixed
        ? 'Zorunlu'
        : !allowed
        ? 'Rol sınırı'
        : null;
    return CheckboxListTile(
      key: ValueKey(code),
      value: selection.contains(code),
      title: Text(code, style: const TextStyle(color: AppTheme.white)),
      subtitle: Text(
        [permission.description, ?explanation].join(' · '),
        style: const TextStyle(color: Color(0xffbbbbbb)),
      ),
      onChanged: !editable || fixed || !allowed
          ? null
          : (checked) {
              final next = {...selection};
              if (checked == true) {
                next.add(code);
              } else {
                next.remove(code);
              }
              setState(() {
                selected = role.id;
                draft = setEquals(next, role.permissionCodes) ? null : next;
                message = null;
              });
            },
    );
  }
}
