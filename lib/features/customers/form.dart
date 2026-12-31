import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../core/http/api_models.dart';
import '../auth/models.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';

class CustomerForm extends ConsumerWidget {
  const CustomerForm(this.user, {this.id, super.key});
  final UserProfile user;
  final String? id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = accountOf(user);
    if (id == null) return CustomerPage('Yeni müşteri', _Editor(user));
    final provider = customerProvider((account: account, id: id!));
    return CustomerPage(
      'Müşteriyi düzenle',
      ref
          .watch(provider)
          .when(
            data: (customer) => _Editor(user, customer: customer),
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              failureText(error),
              onRetry: () => ref.invalidate(provider),
            ),
          ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.user, {this.customer});
  final UserProfile user;
  final Customer? customer;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final form = GlobalKey<FormState>();
  late final values = <String, String>{
    'fullName': widget.customer?.fullName ?? '',
    'email': widget.customer?.email ?? '',
    'phone': widget.customer?.phone ?? '',
  };
  bool busy = false;
  ApiError? failure;

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      failure = null;
    });
    final input = CustomerInput(
      values['fullName']!,
      email: values['email'],
      phone: values['phone'],
    );
    try {
      final saved = await ref
          .read(customerActionsProvider)
          .save(accountOf(widget.user), input, id: widget.customer?.id);
      if (!mounted) return;
      if (widget.customer != null && context.canPop()) {
        context.pop();
      } else {
        context.go(
          widget.user.permissions.contains('customers.read')
              ? '/customers/${saved.id}'
              : '/',
        );
      }
    } on ApiError catch (e) {
      if (mounted) {
        setState(() {
          failure = e;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = failure;
    Widget field(String key, String label, IconData icon, TextInputType type) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: LabeledField(
            label,
            child: TextFormField(
              initialValue: values[key],
              enabled: !busy,
              keyboardType: type,
              textCapitalization: key == 'fullName'
                  ? TextCapitalization.words
                  : TextCapitalization.none,
              textInputAction: key == 'phone'
                  ? TextInputAction.done
                  : TextInputAction.next,
              onFieldSubmitted: key == 'phone' ? (_) => save() : null,
              decoration: InputDecoration(
                prefixIcon: Icon(icon),
                errorMaxLines: 3,
                errorText: error?.fieldErrors
                    .where((e) => e.field == key)
                    .firstOrNull
                    ?.message,
              ),
              onChanged: (value) {
                values[key] = value;
                if (failure != null) setState(() => failure = null);
              },
              validator: (value) => customerFieldError(key, value ?? ''),
            ),
          ),
        );
    return PopScope(
      canPop: !busy,
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'İletişim bilgileri',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  field(
                    'fullName',
                    'Ad soyad',
                    Icons.person_outline,
                    TextInputType.name,
                  ),
                  field(
                    'email',
                    'E-posta (isteğe bağlı)',
                    Icons.alternate_email,
                    TextInputType.emailAddress,
                  ),
                  field(
                    'phone',
                    'Telefon (isteğe bağlı)',
                    Icons.phone_outlined,
                    TextInputType.phone,
                  ),
                  if (error != null)
                    Text(
                      error.code == 'QUOTA_EXCEEDED'
                          ? 'Müşteri kotanız doldu. Plan limitini kontrol edin.'
                          : error.kind == ApiFailure.conflict
                          ? 'Kayıt çakışması. Bu e-posta başka bir müşteride kullanılıyor olabilir.'
                          : failureText(error),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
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
