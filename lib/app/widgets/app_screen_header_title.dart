import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';

class AppScreenHeaderTitle extends StatelessWidget {
  const AppScreenHeaderTitle({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  static TextStyle subtitleStyle(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontWeight: FontWeight.w400,
      fontSize: 11,
      height: 1.15,
      letterSpacing: 0.08,
      color: scheme.onSurfaceVariant.withValues(alpha: 0.88),
    );
  }

  static TextStyle titleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 18,
      height: 1.15,
      letterSpacing: -0.35,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (subtitle != null) ...[
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subtitleStyle(context),
          ),
          const SizedBox(height: 2),
        ],
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle(context),
        ),
      ],
    );
  }
}

PreferredSizeWidget appHeaderDivider() {
  return PreferredSize(
    preferredSize: const Size.fromHeight(1),
    child: Builder(
      builder: (context) => Container(
        height: 1,
        color: context.borderColor.withValues(alpha: 0.85),
      ),
    ),
  );
}
