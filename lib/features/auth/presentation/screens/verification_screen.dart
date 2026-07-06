import 'package:chat_app/core/constants/app_assets.dart';
import 'package:chat_app/core/widgets/app_alert_dialog.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const VerificationScreen({super.key, required this.email});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(verificationControllerProvider.notifier)
          .sendVerificationEmail(),
    );
  }

  Future<void> _verify() async {
    final verified = await ref
        .read(verificationControllerProvider.notifier)
        .checkVerified();
    if (!mounted) return;

    if (verified) {
      showAppAlertDialog(
        context,
        message: 'Verification successful',
        onOk: () {
          Navigator.of(context).pop();
          context.go('/sign-in');
        },
      );
    } else {
      showAppAlertDialog(context, message: 'Verification failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(verificationControllerProvider).isLoading;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppAssets.logo, height: 100, width: 100),
            const SizedBox(height: 40),
            Text(
              'Verification',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Verification link has been sent to'),
            const SizedBox(height: 10),
            Text(
              widget.email,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Please check your email'),
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: ElevatedButton(
                onPressed: isLoading ? null : _verify,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Verify'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
