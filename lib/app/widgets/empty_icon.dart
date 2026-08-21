import 'package:flutter/material.dart';

/// A soft-tinted circular icon badge used to anchor empty-state copy.
class EmptyIcon extends StatelessWidget {
  const EmptyIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
    );
  }
}
