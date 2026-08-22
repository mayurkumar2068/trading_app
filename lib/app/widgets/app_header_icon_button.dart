import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';

/// Squircle header control — shared by back, add, sort, and profile slots.
class AppHeaderIconButton extends StatelessWidget {
  const AppHeaderIconButton({
    super.key,
    this.icon,
    this.child,
    this.onPressed,
    this.tooltip,
    this.size = 44,
    this.iconSize = 20,
  }) : assert(icon != null || child != null);

  final IconData? icon;
  final Widget? child;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = child ??
        Icon(
          icon,
          size: iconSize,
          color: scheme.onSurface,
        );

    final button = Material(
      color: context.cardBg,
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: onPressed == null
          ? SizedBox(
              width: size,
              height: size,
              child: Center(child: content),
            )
          : InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: size,
                height: size,
                child: Center(child: content),
              ),
            ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}
