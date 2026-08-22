import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/core/money.dart';

class DirectionPill extends StatelessWidget {
  const DirectionPill({
    super.key,
    required this.change,
    required this.changePct,
    this.dense = false,
  });

  final Money change;
  final double changePct;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, arrow) = change.isPositive
        ? (context.gainColor, context.gainSoftBg, '▲')
        : change.isNegative
        ? (context.lossColor, context.lossSoftBg, '▼')
        : (
            context.flatColor,
            Theme.of(context).colorScheme.surfaceContainerHighest,
            '•',
          );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 6 : 8,
        vertical: dense ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        '$arrow ${AppFormatters.signedMoney(change)} (${AppFormatters.percent(changePct)})',
        style: TextStyle(
          color: fg,
          fontSize: dense ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
