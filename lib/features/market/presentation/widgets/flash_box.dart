import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/features/market/domain/quote.dart';

/// Wraps [child] with a brief background-colour flash whenever [tickId]
/// changes: a green tint for [Direction.up], red for [Direction.down],
/// nothing for [Direction.flat].
///
/// Retriggered on every `tickId` change and **restarted rather than
/// queued** if a new tick lands mid-flash — a fast-moving price should
/// look continuously "hot", not stack up a backlog of animations.
class FlashBox extends StatefulWidget {
  const FlashBox({
    super.key,
    required this.tickId,
    required this.direction,
    required this.child,
    this.borderRadius,
  });

  final int tickId;
  final Direction direction;
  final Widget child;
  final BorderRadius? borderRadius;

  @override
  State<FlashBox> createState() => _FlashBoxState();
}

class _FlashBoxState extends State<FlashBox> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 320);

  late final AnimationController _controller;
  late Animation<Color?> _colorAnim;
  int? _lastTickId;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
    _lastTickId = widget.tickId;
  }

  Animation<Color?> _buildAnimation(Direction direction) {
    final flashColor = switch (direction) {
      Direction.up => context.gainFlashBg,
      Direction.down => context.lossFlashBg,
      Direction.flat => Colors.transparent,
    };
    return ColorTween(begin: flashColor, end: Colors.transparent).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorAnim = _buildAnimation(widget.direction);
  }

  @override
  void didUpdateWidget(FlashBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tickId != _lastTickId) {
      _lastTickId = widget.tickId;
      _colorAnim = _buildAnimation(widget.direction);
      // Restart rather than queue: a tick mid-flash resets the flash.
      _controller
        ..stop()
        ..reset()
        ..forward();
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
      animation: _colorAnim,
      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(color: _colorAnim.value, borderRadius: widget.borderRadius),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
