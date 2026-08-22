import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_back_button.dart';

/// Premium sub-page header — padded row, optional subtitle, hairline rule.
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

  final String? title;
  final String? subtitle;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showDivider;

  static const toolbarHeight = 60.0;

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return _AppHeaderShell(
      showDivider: showDivider,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBack) ...[
            AppBackButton(onPressed: onBack),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: titleWidget ??
                _HeaderTitleBlock(title: title, subtitle: subtitle),
          ),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            _HeaderActionsRow(actions: actions!),
          ],
        ],
      ),
    );
  }
}

/// Root tab header — Explore / Watchlists / Holdings with profile slot.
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
      Size.fromHeight(AppPageAppBar.toolbarHeight + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return _AppHeaderShell(
      showDivider: showDivider,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _HeaderTitleBlock(title: title, subtitle: subtitle),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            _HeaderActionsRow(actions: actions),
          ],
        ],
      ),
    );
  }
}

class _AppHeaderShell extends StatelessWidget {
  const _AppHeaderShell({
    required this.child,
    required this.showDivider,
  });

  final Widget child;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppPageAppBar.toolbarHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: child,
            ),
          ),
          if (showDivider)
            Container(
              height: 1,
              color: context.borderColor.withValues(alpha: 0.85),
            ),
        ],
      ),
    );
  }
}

class _HeaderTitleBlock extends StatelessWidget {
  const _HeaderTitleBlock({this.title, this.subtitle});

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (title == null && subtitle == null) return const SizedBox.shrink();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subtitle != null) ...[
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
        ],
        if (title != null)
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.35,
              height: 1.1,
            ),
          ),
      ],
    );
  }
}

class _HeaderActionsRow extends StatelessWidget {
  const _HeaderActionsRow({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          actions[i],
        ],
      ],
    );
  }
}
