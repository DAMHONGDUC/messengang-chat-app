import 'package:chat_app/features/home/presentation/screens/coming_soon_placeholder.dart';
import 'package:flutter/material.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      icon: Icons.call_outlined,
      label: 'Calls',
    );
  }
}
