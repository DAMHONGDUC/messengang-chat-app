import 'package:chat_app/features/home/presentation/screens/coming_soon_placeholder.dart';
import 'package:flutter/material.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPlaceholder(
      icon: Icons.people_outline,
      label: 'People',
    );
  }
}
