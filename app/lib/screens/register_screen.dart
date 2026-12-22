import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/card_box.dart';
import '../widgets/labeled_field.dart';
import '../widgets/screen_head.dart';
import '../widgets/toast.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final session = context.read<SessionProvider>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await session.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _pass.text,
      );
      // Registered and signed in: go back to the root, which now shows the app.
      nav.popUntil((r) => r.isFirst);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
        showToast(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(17),
            children: [
              ScreenHead(
                title: 'Create student account',
                onBack: () => Navigator.of(context).pop(),
              ),
              Form(
                key: _form,
                child: CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Join your campus marketplace community.',
                          style: AppText.body(size: 11, color: AppColors.muted)),
                      LabeledField(
                        label: 'Full name *',
                        controller: _name,
                        hint: 'Your full name',
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            (v ?? '').trim().length < 2 ? 'Enter your full name' : null,
                      ),
                      LabeledField(
                        label: 'Student email *',
                        controller: _email,
                        hint: 'student@university.ac.ug',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (v) => _emailPattern.hasMatch((v ?? '').trim())
                            ? null
                            : 'Enter a valid email address',
                      ),
                      LabeledField(
                        label: 'Phone number *',
                        controller: _phone,
                        hint: '+256 7XX XXX XXX',
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
                        validator: (v) {
                          final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                          return digits.length < 9 ? 'Enter a valid phone number' : null;
                        },
                      ),
                      LabeledField(
                        label: 'Password *',
                        controller: _pass,
                        hint: 'Create a strong password',
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').length < 8
                            ? 'Use at least 8 characters'
                            : null,
                      ),
                      LabeledField(
                        label: 'Confirm password *',
                        controller: _confirm,
                        hint: 'Repeat password',
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            v != _pass.text ? 'Passwords do not match' : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: AppText.body(
                                size: 12, weight: FontWeight.w700, color: AppColors.danger)),
                      ],
                      const SizedBox(height: 18),
                      AppButton(label: 'Create account', onPressed: _submit, loading: _busy),
                      const SizedBox(height: 10),
                      Text('Your password is hashed on the server and never stored as plain text.',
                          style: AppText.body(size: 10, color: AppColors.muted, height: 1.6)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
