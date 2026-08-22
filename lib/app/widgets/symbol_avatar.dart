import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';

class SymbolAvatar extends StatelessWidget {
  const SymbolAvatar({super.key, required this.symbol, this.size = 44});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.avatarColorFor(symbol);
    final initials = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
