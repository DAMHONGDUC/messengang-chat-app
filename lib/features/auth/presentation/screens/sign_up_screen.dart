import 'package:chat_app/core/constants/app_assets.dart';
import 'package:chat_app/core/utils/validators.dart';
import 'package:chat_app/core/widgets/app_alert_dialog.dart';
import 'package:chat_app/core/widgets/loading_indicator.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureRepeatPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          _emailController.text.trim(),
          _passwordController.text,
          _fullNameController.text.trim(),
        );

    if (!mounted) return;

    if (user != null) {
      context.go('/verify', extra: _emailController.text.trim());
    } else {
      showAppAlertDialog(context, message: 'Sign up failed. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? const LoadingIndicator()
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Image.asset(AppAssets.logo, height: 100, width: 100),
                    const SizedBox(height: 40),
                    Text(
                      'Sign Up',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.all(25.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              validator: Validators.email,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              validator: Validators.fullName,
                              controller: _fullNameController,
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                              ),
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              obscureText: _obscurePassword,
                              validator: Validators.password,
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              obscureText: _obscureRepeatPassword,
                              validator: (val) => Validators.repeatPassword(
                                val,
                                _passwordController.text,
                              ),
                              controller: _repeatPasswordController,
                              decoration: InputDecoration(
                                labelText: 'Repeat password',
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureRepeatPassword =
                                        !_obscureRepeatPassword,
                                  ),
                                  icon: Icon(
                                    _obscureRepeatPassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: _submit,
                              child: const Text('Sign up'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        TextButton(
                          onPressed: () => context.pop(),
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
