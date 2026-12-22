import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/card_box.dart';
import '../widgets/labeled_field.dart';
import 'register_screen.dart';
import 'settings_screen.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<SessionProvider>().login(_email.text.trim(), _pass.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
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
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('Welcome back', style: AppText.body(size: 16, weight: FontWeight.w700)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
                child: Column(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('S', style: AppText.head(size: 25, color: Colors.white, letterSpacing: 0)),
                    ),
                    const SizedBox(height: 13),
                    Text('Sign in to Student Marketplace',
                        textAlign: TextAlign.center,
                        style: AppText.head(size: 25, letterSpacing: -1)),
                    const SizedBox(height: 5),
                    Text('Connect with your campus community.',
                        style: AppText.body(size: 12, color: AppColors.muted, height: 1.6)),
                  ],
                ),
              ),
              Form(
                key: _form,
                child: CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledField(
                        label: 'Email address',
                        controller: _email,
                        hint: 'you@university.ac.ug',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final t = (v ?? '').trim();
                          if (t.isEmpty) return 'Enter your email address';
                          if (!_emailPattern.hasMatch(t)) return 'Enter a valid email address';
                          return null;
                        },
                      ),
                      LabeledField(
                        label: 'Password',
                        controller: _pass,
                        hint: 'Enter your password',
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            (v ?? '').isEmpty ? 'Enter your password' : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: AppText.body(
                                size: 12, weight: FontWeight.w700, color: AppColors.danger)),
                      ],
                      const SizedBox(height: 17),
                      AppButton(label: 'Sign in', onPressed: _submit, loading: _busy),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('New to Student Marketplace?', style: AppText.body(size: 11)),
                  TextButton(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: Text('Create account',
                        style: AppText.body(
                            size: 12, weight: FontWeight.w800, color: AppColors.green)),
                  ),
                ],
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  child: Text('Server settings',
                      style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.muted)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
