import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';
import 'validators.dart';
import 'widgets.dart';

/// Page 2: Login (UI only – no real authentication).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hidePass = true;
  bool _remember = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    // Use the part before "@" as a friendly display name on the dashboard
    final raw = _emailCtrl.text.trim().split('@').first;
    final name = raw.isEmpty
        ? 'Guest'
        : raw[0].toUpperCase() + raw.substring(1);
    Navigator.pushReplacementNamed(context, '/dashboard', arguments: name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'Welcome Back',
              subtitle: 'Log in to continue your lovely getaway',
              icon: Icons.spa,
            ),
            // Form fades & slides in
            FadeSlideIn(
              delayMs: 150,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('loginEmail'),
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: pinkInput(
                              label: 'Email or Username',
                              hint: 'you@example.com',
                              icon: Icons.alternate_email,
                            ),
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('loginPassword'),
                            controller: _passCtrl,
                            obscureText: _hidePass,
                            decoration: pinkInput(
                              label: 'Password',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                icon: Icon(
                                  _hidePass
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSoft,
                                ),
                                onPressed: () =>
                                    setState(() => _hidePass = !_hidePass),
                              ),
                            ),
                            validator: Validators.password,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Checkbox(
                                value: _remember,
                                activeColor: AppColors.pink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                onChanged: (v) =>
                                    setState(() => _remember = v ?? false),
                              ),
                              const Text(
                                'Remember me',
                                style: TextStyle(color: AppColors.textSoft),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {},
                                child: const Text(
                                  'Forgot?',
                                  style: TextStyle(color: AppColors.purple),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GradientButton(
                            text: 'Log In',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _login,
                          ),
                          const SizedBox(height: 28),
                          // Little perks banner to make the page feel premium
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: AppGradients.soft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.card_giftcard,
                                  color: AppColors.hotPink,
                                  size: 32,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Members enjoy 15% off spa treatments and a free welcome drink!',
                                    style: TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account?",
                                style: TextStyle(color: AppColors.textSoft),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/signup',
                                ),
                                child: const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: AppColors.hotPink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
          ],
        ),
      ),
    );
  }
}
