import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';

/// Soft green circular icon badge used to anchor empty-state copy.
class EmptyIcon extends StatelessWidget {
  const EmptyIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: const BoxDecoration(
        color: AppColors.brandSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
    );
  }
}
