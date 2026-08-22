import 'package:flutter/scheduler.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/market/domain/market_snapshot.dart';

class TickCoalescer {
  TickCoalescer({required this.feed, required this.onFlush});

  final MarketFeed feed;
  final void Function(MarketSnapshot snapshot) onFlush;

  final Set<String> _dirty = {};
  bool _flushScheduled = false;
  int _frameId = 0;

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
