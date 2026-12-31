import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import '../auth/auth_screen.dart' show validatePassword;
import '../auth/models.dart';
import '../customers/models.dart' show customerFieldError;
import '../customers/providers.dart';
import '../customers/widgets.dart';
import 'models.dart';
import 'policy.dart';
import 'providers.dart';
import 'users.dart';

class UserFormScreen extends ConsumerWidget {
  const UserFormScreen(this.actor, {this.id, super.key});
  final UserProfile actor;
  final String? id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) {
      return CustomerPage('Yeni kullanıcı', _Editor(actor), fallback: '/users');
    }
    final provider = editUserProvider((account: accountOf(actor), id: id!));
    return CustomerPage(
      'Kullanıcıyı düzenle',
      ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (e, _) => e is ApiError && e.kind == ApiFailure.forbidden
                ? const EmptyState('Bu hesabı yönetme yetkiniz yok.')
                : ErrorState(
                    failureText(e),
                    onRetry: () => ref.invalidate(provider),
                  ),
            data: (user) => _Editor(actor, target: user),
          ),
      fallback: '/users',
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.actor, {this.target});
  final UserProfile actor;
  final User? target;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final form = GlobalKey<FormState>();
  late String name = widget.target?.fullName ?? '';
  late String role = widget.target?.role ?? 'VIEWER';
  late bool active = widget.target?.active ?? true;
  String email = '', password = '';
  bool busy = false;
  String? error;
  final visible = <String>{};
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final repeatFocus = FocusNode();
  @override
  void dispose() {
    emailFocus.dispose();
    passwordFocus.dispose();
    repeatFocus.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final target = widget.target;
    if (target != null && target.active && !active) {
      if (!await confirmDeactivation(context, target) || !mounted) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final actions = ref.read(identityActionsProvider);
    final account = accountOf(widget.actor);
    try {
      if (target == null) {
        await actions.create(
          account,
          CreateUserRequest(name, email, password, role),
        );
      } else {
        await actions.update(
          account,
          target,
          UpdateUserRequest(name, role, active),
        );
      }
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(
          widget.actor.permissions.contains('users.read') ? '/users' : '/more',
        );
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.code == 'QUOTA_EXCEEDED'
            ? 'Aktif kullanıcı kotası doldu.'
            : e.kind == ApiFailure.conflict
            ? 'Kayıt çakışması. E-posta zaten kullanılıyor olabilir.'
            : failureText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed = RolePolicy.assignable(widget.actor.role);
    final editing = widget.target != null;
    return PopScope(
      canPop: !busy,
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Hesap bilgileri',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 22),
                  LabeledField(
                    'Ad soyad',
                    child: TextFormField(
                      initialValue: name,
                      onFieldSubmitted: editing
                          ? null
                          : (_) => emailFocus.requestFocus(),
                      textInputAction: editing
                          ? TextInputAction.done
                          : TextInputAction.next,
                      enabled: !busy,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline),
                        errorMaxLines: 3,
                      ),
                      onChanged: (s) => name = s,
                      validator: (s) => customerFieldError('fullName', s ?? ''),
                    ),
                  ),
                  if (!editing) ...[
                    const SizedBox(height: 16),
                    LabeledField(
                      'E-posta',
                      child: TextFormField(
                        enabled: !busy,
                        focusNode: emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        onFieldSubmitted: (_) => passwordFocus.requestFocus(),
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.alternate_email),
                          errorMaxLines: 3,
                        ),
                        onChanged: (s) => email = s,
                        validator: (s) => email.trim().isEmpty
                            ? 'E-posta adresi girin.'
                            : customerFieldError('email', email),
                      ),
                    ),
                    for (final label in ['Parola', 'Parola tekrar']) ...[
                      const SizedBox(height: 16),
                      LabeledField(
                        label,
                        child: TextFormField(
                          enabled: !busy,
                          textInputAction: label == 'Parola'
                              ? TextInputAction.next
                              : TextInputAction.done,
                          focusNode: label == 'Parola'
                              ? passwordFocus
                              : repeatFocus,
                          onFieldSubmitted: label == 'Parola'
                              ? (_) => repeatFocus.requestFocus()
                              : null,
                          obscureText: !visible.contains(label),
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            errorMaxLines: 3,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: visible.contains(label)
                                  ? '$label alanındaki metni gizle'
                                  : '$label alanındaki metni göster',
                              icon: Icon(
                                visible.contains(label)
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: () => setState(() {
                                if (!visible.remove(label)) visible.add(label);
                              }),
                            ),
                          ),
                          onChanged: label == 'Parola'
                              ? (s) => password = s
                              : null,
                          validator: (s) => label == 'Parola'
                              ? validatePassword(s ?? '')
                              : s == password
                              ? null
                              : 'Parolalar eşleşmiyor.',
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: allowed.contains(role) ? role : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Rol'),
                    items: [
                      for (final code in allowed)
                        DropdownMenuItem(value: code, child: Text(code)),
                    ],
                    onChanged: busy ? null : (s) => setState(() => role = s!),
                    validator: (s) => allowed.contains(s)
                        ? null
                        : 'Atanabilir bir rol seçin.',
                  ),
                  if (editing)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(active ? 'Aktif' : 'Pasif'),
                      subtitle: const Text('Pasif hesaplar giriş yapamaz.'),
                      value: active,
                      onChanged: busy
                          ? null
                          : (v) => setState(() => active = v),
                    ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (busy)
              const LoadingState(label: 'Kaydediliyor')
            else
              PrimaryButton('Kaydet', onPressed: save),
          ],
        ),
      ),
    );
  }
}
