import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_back_button.dart';
import 'package:trading_app/app/widgets/app_screen_header_title.dart';

class AppPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppPageAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.actions,
    this.showBack = true,
    this.onBack,
    this.showDivider = true,
  });

  static const headerHeight = 52.0;

  final String? title;
  final String? subtitle;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showDivider;

  @override
  Size get preferredSize =>
      Size.fromHeight(headerHeight + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      primary: true,
      automaticallyImplyLeading: false,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: headerHeight,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: AppBackButton(onPressed: onBack),
            )
          : null,
      leadingWidth: showBack ? 48 : 0,
      titleSpacing: AppSpacing.lg,
      title:
          titleWidget ??
          ((title != null || subtitle != null)
              ? AppScreenHeaderTitle(
                  title: title ?? '',
                  subtitle: subtitle,
                )
              : null),
      actions: [
        ...?actions,
        const SizedBox(width: AppSpacing.sm),
      ],
      bottom: showDivider ? appHeaderDivider() : null,
    );
  }
}

class AppRootAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppRootAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showDivider;

  @override
  Size get preferredSize =>
      Size.fromHeight(AppPageAppBar.headerHeight + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      primary: true,
      automaticallyImplyLeading: false,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: AppPageAppBar.headerHeight,
      titleSpacing: AppSpacing.lg,
      title: AppScreenHeaderTitle(title: title, subtitle: subtitle),
      actions: [
        ...actions,
        const SizedBox(width: AppSpacing.sm),
      ],
      bottom: showDivider ? appHeaderDivider() : null,
    );
  }
}
