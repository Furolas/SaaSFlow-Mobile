import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/components.dart';
import 'models.dart';
import 'session.dart';

String? validatePassword(String password) {
  final bytes = utf8.encode(password).length;
  return bytes >= 8 && bytes <= 72 ? null : 'Parola 8–72 UTF-8 bayt olmalı.';
}

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, required this.register});
  final bool register;
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final form = GlobalKey<FormState>();
  final values = <String, String>{};
  final visible = <String>{};
  final nodes = <String, FocusNode>{};
  String? firstError;
  bool get register => widget.register;

  @override
  void dispose() {
    for (final node in nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void submit() {
    firstError = null;
    if (!form.currentState!.validate()) {
      nodes[firstError]?.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    final email = values['email']!.trim();
    final password = values['password']!;
    ref
        .read(sessionProvider.notifier)
        .submit(
          register
              ? RegisterRequest(
                  values['companyName']!.trim(),
                  values['fullName']!.trim(),
                  email,
                  password,
                )
              : LoginRequest(email, password),
        );
  }

  String? validate(String key, String value) {
    final text = value.trim();
    switch (key) {
      case 'companyName':
      case 'fullName':
        final max = key == 'companyName' ? 100 : 150;
        if (text.length < 3 || text.length > max) {
          return '3–$max karakter girin.';
        }
      case 'email':
        if (text.isEmpty) return 'E-posta adresinizi girin.';
        if (register &&
            (text.length > 254 ||
                !RegExp(r'^[^\s@]+@[^\s@]+$').hasMatch(text) ||
                text.contains('..') ||
                text.startsWith('.') ||
                text.contains('.@') ||
                text.contains('@.') ||
                text.endsWith('.'))) {
          return 'Geçerli bir e-posta adresi girin.';
        }
      case 'password':
        if (value.isEmpty) return 'Parolanızı girin.';
        if (register) return validatePassword(value);
      case 'repeat':
        if (value != values['password']) return 'Parolalar eşleşmiyor.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final busy = session.phase == Phase.submitting;
    final theme = Theme.of(context);
    Widget field(String key, String label, IconData icon) {
      final secret = key == 'password' || key == 'repeat';
      final hidden = secret && !visible.contains(key);
      final last = key == (register ? 'repeat' : 'password');
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          focusNode: nodes.putIfAbsent(key, FocusNode.new),
          enabled: !busy,
          obscureText: hidden,
          autocorrect: false,
          enableSuggestions: !secret,
          keyboardType: key == 'email'
              ? TextInputType.emailAddress
              : secret
              ? TextInputType.visiblePassword
              : TextInputType.text,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: last ? (_) => submit() : null,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, size: 21),
            errorMaxLines: 3,
            errorText: session.fields
                .where((e) => e.field == key)
                .firstOrNull
                ?.message,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            suffixIcon: secret
                ? IconButton(
                    tooltip: hidden ? 'Parolayı göster' : 'Parolayı gizle',
                    onPressed: () => setState(() {
                      if (hidden) {
                        visible.add(key);
                      } else {
                        visible.remove(key);
                      }
                    }),
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 21,
                    ),
                  )
                : null,
          ),
          onChanged: (value) {
            values[key] = value;
            if (session.message != null) {
              ref.read(sessionProvider.notifier).resetForm();
            }
          },
          validator: (value) {
            final error = validate(key, value ?? '');
            if (error != null) firstError ??= key;
            return error;
          },
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.gutter),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 424),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.lime,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.layers_rounded,
                            color: AppTheme.ink,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            'SaaSFlow',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: register ? 32 : 56),
                    Text(
                      register ? 'Hesap oluştur' : 'Tekrar hoş geldin',
                      style: theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      register
                          ? 'Şirketini ve yönetici hesabını oluştur.'
                          : 'Çalışma alanına giriş yap.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.muted,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (register) ...[
                      field(
                        'companyName',
                        'Şirket adı',
                        Icons.business_outlined,
                      ),
                      field('fullName', 'Ad soyad', Icons.person_outline),
                    ],
                    field('email', 'E-posta', Icons.alternate_email),
                    field('password', 'Parola', Icons.lock_outline),
                    if (register)
                      field('repeat', 'Parola tekrar', Icons.lock_outline),
                    if (session.message case final message?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            message,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 56,
                      child: busy
                          ? const Center(child: CircularProgressIndicator())
                          : PrimaryButton(
                              register ? 'Hesap oluştur' : 'Giriş yap',
                              onPressed: submit,
                            ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          register
                              ? 'Zaten hesabın var mı?'
                              : 'Hesabın yok mu?',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  ref
                                      .read(sessionProvider.notifier)
                                      .resetForm();
                                  context.go(register ? '/login' : '/register');
                                },
                          child: Text(register ? 'Giriş yap' : 'Kayıt ol'),
                        ),
                      ],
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
}
