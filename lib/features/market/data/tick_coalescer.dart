import 'package:flutter/scheduler.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/market/domain/market_snapshot.dart';

/// Ticks -> per-frame snapshot. The key perf mechanism of the market
/// feature.
///
/// At 100 ticks/sec, naively pushing each tick to the UI means ~100
/// rebuild+repaint passes per second competing for a 60fps budget. This
/// class instead marks symbols dirty as they tick and schedules *one*
/// flush per frame via [SchedulerBinding.addPostFrameCallback].
///
/// Consequence: repaints are capped at one per frame no matter the tick
/// rate. Tick rate and frame rate are decoupled — the app cannot be made
/// to drop frames by turning the rate up; it just skips intermediate
/// prices, exactly like a real terminal. No isolate is needed: 100
/// multiply-adds per second is nothing, the cost is in rendering, and
/// this coalescer is the correct fix for that cost.
class TickCoalescer {
  TickCoalescer({required this.feed, required this.onFlush});

  final MarketFeed feed;
  final void Function(MarketSnapshot snapshot) onFlush;

  final Set<String> _dirty = {};
  bool _flushScheduled = false;
  int _frameId = 0;

  /// Subscribes to the feed. Call once, e.g. from the owning provider's
  /// constructor.
  void attach() {
    feed.onTicks = _onTicks;
  }

  void _onTicks(Set<String> dirtySymbols) {
    _dirty.addAll(dirtySymbols);
    _scheduleFlush();
  }

  void _scheduleFlush() {
    if (_flushScheduled) return;
    _flushScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _flush());
    // The app may not otherwise be producing frames (e.g. nothing is
    // animating) — explicitly ask for one so the callback above fires
    // promptly instead of waiting for unrelated UI activity.
    SchedulerBinding.instance.scheduleFrame();
  }

  void _flush() {
    _flushScheduled = false;
    if (_dirty.isEmpty) return;
    _dirty.clear();
    _frameId++;
    onFlush(
      MarketSnapshot(quotes: Map.unmodifiable(feed.latest), frameId: _frameId),
    );
  }

  /// Emits a snapshot immediately, bypassing the frame scheduler. Used
  /// once at startup so the UI has real data before the first tick.
  void flushNow() {
    _frameId++;
    onFlush(
      MarketSnapshot(quotes: Map.unmodifiable(feed.latest), frameId: _frameId),
    );
  }

  void detach() {
    feed.onTicks = null;
  }
}
