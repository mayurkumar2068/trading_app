import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/widgets/app_header_icon_button.dart';
import 'package:trading_app/core/app_strings.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppHeaderIconButton(
      size: 36,
      iconSize: 16,
      circular: true,
      tooltip: AppStrings.tooltipBack,
      onPressed: onPressed ?? () => context.pop(),
      child: Transform.translate(
        offset: const Offset(1, 0),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
