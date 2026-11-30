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
  bool _detached = false;

  void attach() {
    _detached = false;
    feed.onTicks = _onTicks;
  }

  void _onTicks(Set<String> dirtySymbols) {
    if (_detached) return;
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
    if (_detached || _dirty.isEmpty) return;
    _dirty.clear();
    _frameId++;
    onFlush(
      MarketSnapshot(quotes: Map.unmodifiable(feed.latest), frameId: _frameId),
    );
  }

  void flushNow() {
    if (_detached) return;
    _dirty.clear();
    _frameId++;
    onFlush(
      MarketSnapshot(quotes: Map.unmodifiable(feed.latest), frameId: _frameId),
    );
  }

  void detach() {
    _detached = true;
    _dirty.clear();
    feed.onTicks = null;
  }
}
