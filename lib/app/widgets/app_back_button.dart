import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/widgets/app_header_icon_button.dart';
import 'package:trading_app/core/app_strings.dart';

/// Groww-style back control — squircle, centred chevron, no extra margin.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppHeaderIconButton(
      tooltip: AppStrings.tooltipBack,
      onPressed: onPressed ?? () => context.pop(),
      child: Transform.translate(
        offset: const Offset(1.5, 0),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
