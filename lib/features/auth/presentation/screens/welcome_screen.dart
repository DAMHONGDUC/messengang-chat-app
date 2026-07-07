import 'package:chat_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Image.asset(AppAssets.welcome),
              const Spacer(flex: 1),
              Text(
                'Welcome to Messengang, the best chat app in the world',
                maxLines: 2,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(flex: 1),
              Text(
                'Connect with the people you love',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: textTheme.bodyLarge?.color?.withValues(alpha: 0.64),
                ),
              ),
              const Spacer(flex: 4),
              TextButton(
                onPressed: () => context.go('/sign-in'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Get started',
                      style: textTheme.bodyLarge?.copyWith(
                        color: textTheme.bodyLarge?.color?.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
