import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';
import 'validators.dart';
import 'widgets.dart';

/// Page 1: Signup (UI only – no real registration).
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _agree = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _signup() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.hotPink,
          content: Text('Please agree to the Terms & Conditions'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.purple,
        content: Text('Account created! Please log in.'),
      ),
    );
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _eye(bool hidden, VoidCallback onTap) => IconButton(
    icon: Icon(
      hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      color: AppColors.textSoft,
    ),
    onPressed: onTap,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'Create Account',
              subtitle: 'Join us for a dreamy, pampered stay',
              icon: Icons.local_florist,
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
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('signupName'),
                            controller: _nameCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: pinkInput(
                              label: 'Full Name',
                              hint: 'e.g. Nur Aisyah',
                              icon: Icons.person_outline,
                            ),
                            validator: Validators.fullName,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('signupEmail'),
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: pinkInput(
                              label: 'Email Address',
                              hint: 'you@example.com',
                              icon: Icons.email_outlined,
                            ),
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('signupPassword'),
                            controller: _passCtrl,
                            obscureText: _hidePass,
                            decoration: pinkInput(
                              label: 'Password',
                              icon: Icons.lock_outline,
                              suffix: _eye(
                                _hidePass,
                                () => setState(() => _hidePass = !_hidePass),
                              ),
                            ),
                            validator: Validators.password,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('signupConfirm'),
                            controller: _confirmCtrl,
                            obscureText: _hideConfirm,
                            decoration: pinkInput(
                              label: 'Confirm Password',
                              icon: Icons.lock_reset,
                              suffix: _eye(
                                _hideConfirm,
                                () => setState(
                                  () => _hideConfirm = !_hideConfirm,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                Validators.confirmPassword(v, _passCtrl.text),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Checkbox(
                                value: _agree,
                                activeColor: AppColors.pink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                onChanged: (v) =>
                                    setState(() => _agree = v ?? false),
                              ),
                              const Expanded(
                                child: Text(
                                  'I agree to the Terms & Conditions',
                                  style: TextStyle(color: AppColors.textSoft),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GradientButton(
                            text: 'Sign Up',
                            icon: Icons.favorite,
                            onPressed: _signup,
                          ),
                          const SizedBox(height: 24),
                          const Row(
                            children: [
                              Expanded(
                                child: Divider(color: AppColors.lavender),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'or sign up with',
                                  style: TextStyle(color: AppColors.textSoft),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: AppColors.lavender),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SocialCircle(Icons.g_mobiledata),
                              SocialCircle(Icons.facebook),
                              SocialCircle(Icons.apple),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Already have an account?',
                                style: TextStyle(color: AppColors.textSoft),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/login',
                                ),
                                child: const Text(
                                  'Log In',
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
