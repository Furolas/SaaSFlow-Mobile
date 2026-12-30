import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../app/theme.dart';
import 'page.dart';
import '../customers/widgets.dart';
import '../auth/session.dart';

class ProfileScreen extends AccountScreen {
  const ProfileScreen(super.user, this.logout, {super.key});
  final Widget logout;
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends AccountState<ProfileScreen> {
  bool editing = false;
  final form = GlobalKey<FormState>();
  String draft = '';
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    await submit(() async {
      await ref.read(sessionProvider.notifier).rename(user, draft);
      if (mounted) setState(() => editing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = user.permissions.contains('profile.update');
    return frame(
      'Profil',
      () => ref.read(sessionProvider.notifier).revalidate(),
      [
        AppCard(
          child: Column(
            children: [
              CustomerAvatar(user.fullName, radius: 38),
              const SizedBox(height: 16),
              Text(
                user.fullName,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              Text(user.email),
              const Divider(height: 32),
              Text(
                user.companyName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(user.role, style: const TextStyle(color: AppTheme.lime)),
              if (canEdit) ...[
                const SizedBox(height: 12),
                if (editing)
                  Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          initialValue: user.fullName,
                          enabled: !busy,
                          decoration: const InputDecoration(
                            labelText: 'Ad soyad',
                            errorMaxLines: 3,
                          ),
                          onChanged: (v) => draft = v,
                          validator: (v) {
                            final n = v?.trim().length ?? 0;
                            return n < 3 || n > 150
                                ? 'Ad soyad 3–150 karakter olmalı.'
                                : null;
                          },
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton('Kaydet', onPressed: busy ? null : save),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() => editing = false),
                          child: const Text('Vazgeç'),
                        ),
                      ],
                    ),
                  )
                else
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Adı düzenle'),
                    onPressed: () => setState(() {
                      editing = true;
                      draft = user.fullName;
                    }),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        widget.logout,
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('İzinler', style: Theme.of(context).textTheme.titleLarge),
              for (final code in user.permissions.toList()..sort())
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(code),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
