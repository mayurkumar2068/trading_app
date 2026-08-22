import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/domain/candle.dart';
import 'package:trading_app/features/market/domain/technicals.dart';

enum ChartStyle { candle, line }

/// Groww-style realtime chart with optional pivot / support / resistance
/// overlays drawn across the series (labelled on the right edge).
class LiveCandleChart extends StatelessWidget {
  const LiveCandleChart({
    super.key,
    required this.candles,
    this.style = ChartStyle.candle,
    this.height = 220,
    this.levels,
    this.showLevelLabels = true,
  });

  final List<CandleBar> candles;
  final ChartStyle style;
  final double height;
  final TechnicalLevels? levels;
  final bool showLevelLabels;

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Building chart…',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CandlePainter(
          candles: candles,
          style: style,
          bull: context.gainColor,
          bear: context.lossColor,
          grid: context.borderColor,
          line: Theme.of(context).colorScheme.primary,
          levels: levels,
          showLevelLabels: showLevelLabels,
          resistance: context.lossColor,
          support: context.gainColor,
          pivot: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({
    required this.candles,
    required this.style,
    required this.bull,
    required this.bear,
    required this.grid,
    required this.line,
    required this.resistance,
    required this.support,
    required this.pivot,
    this.levels,
    this.showLevelLabels = true,
  });

  final List<CandleBar> candles;
  final ChartStyle style;
  final Color bull;
  final Color bear;
  final Color grid;
  final Color line;
  final Color resistance;
  final Color support;
  final Color pivot;
  final TechnicalLevels? levels;
  final bool showLevelLabels;

  @override
  void paint(Canvas canvas, Size size) {
    var minP = candles.first.lowPaise;
    var maxP = candles.first.highPaise;
    for (final c in candles) {
      if (c.lowPaise < minP) minP = c.lowPaise;
      if (c.highPaise > maxP) maxP = c.highPaise;
    }
    final lv = levels;
    if (lv != null) {
      for (final m in [lv.r2, lv.r1, lv.pivot, lv.s1, lv.s2]) {
        if (m.paise < minP) minP = m.paise;
        if (m.paise > maxP) maxP = m.paise;
      }
    }
    if (maxP == minP) {
      maxP += 100;
      minP -= 100;
    }
    final pad = (maxP - minP) * 0.1;
    minP = (minP - pad).round();
    maxP = (maxP + pad).round();

    final labelGutter = showLevelLabels && lv != null ? 56.0 : 0.0;
    final chartW = size.width - labelGutter;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(chartW, y), gridPaint);
    }

    final n = candles.length;
    final slot = chartW / n;

    double yFor(int paise) {
      return size.height * (1 - (paise - minP) / (maxP - minP));
    }

    if (style == ChartStyle.line) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final x = slot * (i + 0.5);
        final y = yFor(candles[i].closePaise);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final fill = Path.from(path)
        ..lineTo(slot * (n - 0.5), size.height)
        ..lineTo(slot * 0.5, size.height)
        ..close();
      canvas.drawPath(fill, Paint()..color = line.withValues(alpha: 0.12));
      canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      for (var i = 0; i < n; i++) {
        final c = candles[i];
        final color = c.isBullish ? bull : bear;
        final cx = slot * (i + 0.5);
        final bodyW = (slot * 0.55).clamp(2.0, 10.0);
        final yHigh = yFor(c.highPaise);
        final yLow = yFor(c.lowPaise);
        final yOpen = yFor(c.openPaise);
        final yClose = yFor(c.closePaise);
        final top = yOpen < yClose ? yOpen : yClose;
        final bottom = yOpen < yClose ? yClose : yOpen;
        final bodyH = (bottom - top).clamp(1.0, size.height);

        canvas.drawLine(
          Offset(cx, yHigh),
          Offset(cx, yLow),
          Paint()
            ..color = color
            ..strokeWidth = 1.2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - bodyW / 2, top, bodyW, bodyH),
            const Radius.circular(1.5),
          ),
          Paint()..color = color,
        );
      }
    }

    if (lv != null) {
      _drawLevel(canvas, size, chartW, yFor, 'R2', lv.r2, resistance);
      _drawLevel(canvas, size, chartW, yFor, 'R1', lv.r1, resistance);
      _drawLevel(canvas, size, chartW, yFor, 'P', lv.pivot, pivot, solid: true);
      _drawLevel(canvas, size, chartW, yFor, 'S1', lv.s1, support);
      _drawLevel(canvas, size, chartW, yFor, 'S2', lv.s2, support);
    }
  }

  void _drawLevel(
    Canvas canvas,
    Size size,
    double chartW,
    double Function(int) yFor,
    String label,
    Money money,
    Color color, {
    bool solid = false,
  }) {
    final y = yFor(money.paise);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = solid ? 1.4 : 1.1
      ..style = PaintingStyle.stroke;
    if (solid) {
      canvas.drawLine(Offset(0, y), Offset(chartW, y), paint);
    } else {
      const dash = 5.0;
      const gap = 4.0;
      var x = 0.0;
      while (x < chartW) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + dash).clamp(0, chartW), y),
          paint,
        );
        x += dash + gap;
      }
    }

    if (!showLevelLabels) return;
    final tp = TextPainter(
      text: TextSpan(
        text: '$label ${AppFormatters.money(money)}',
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - chartW);
    tp.paint(
      canvas,
      Offset(chartW + 4, (y - tp.height / 2).clamp(0, size.height - tp.height)),
    );
  }

  @override
  bool shouldRepaint(covariant _CandlePainter oldDelegate) {
    return oldDelegate.candles != candles ||
        oldDelegate.style != style ||
        oldDelegate.levels != levels ||
        oldDelegate.bull != bull ||
        oldDelegate.bear != bear;
  }
}
