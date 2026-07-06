import 'package:flutter/material.dart';

class ComingSoonPlaceholder extends StatelessWidget {
  final IconData icon;
  final String label;

  const ComingSoonPlaceholder({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: colorScheme.outline),
          const SizedBox(height: 12),
          Text(label),
          const SizedBox(height: 4),
          Text(
            'Coming soon',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
