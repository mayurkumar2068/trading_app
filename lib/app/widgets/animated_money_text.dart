import 'package:flutter/material.dart';
import 'package:trading_app/app/motion.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/core/money.dart';

/// A currency label that counts smoothly between values instead of
/// snapping, whenever [value] changes between builds.
///
/// Deliberately **not** used anywhere driven by live market ticks — a
/// value that updates multiple times a second animating its digits on
/// every tick reads as jittery, not premium (real trading apps swap the
/// number instantly and let a colour flash carry the "it moved" signal
/// instead). This is for values that change rarely and meaningfully —
/// a one-time reveal of the new balance right after an order fills, by
/// building this widget once at the old value and updating it to the
/// new one a frame later, is the one place in this app that earns it.
class AnimatedMoneyText extends StatefulWidget {
  const AnimatedMoneyText({
    super.key,
    required this.value,
    this.style,
    this.duration = AppMotion.moneyCount,
  });

  final Money value;
  final TextStyle? style;
  final Duration duration;

  @override
  State<AnimatedMoneyText> createState() => _AnimatedMoneyTextState();
}

class _AnimatedMoneyTextState extends State<AnimatedMoneyText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = AlwaysStoppedAnimation(widget.value.paise.toDouble());
  }

  @override
  void didUpdateWidget(covariant AnimatedMoneyText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value.paise != widget.value.paise) {
      final from = _animation.value;
      _animation =
          Tween<double>(
            begin: from,
            end: widget.value.paise.toDouble(),
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
          );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Text(
          AppFormatters.money(Money(_animation.value.round())),
          style: widget.style,
        );
      },
    );
  }
}
