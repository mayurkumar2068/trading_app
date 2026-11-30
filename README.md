# 021 Trading App — Flutter Assignment

A production-style simulated trading app for the **021 Trade / DHLLP Flutter Developer** assignment. Built with Flutter stable, no backend — a single mock market feed powers live prices, watchlists, order entry, and portfolio P&L across **10 NSE stocks**.

**Repository:** https://github.com/mayurkumar2068/trading_app

---

## Walkthrough video

End-to-end demo of all four required features (watchlists, live prices, buy/sell ticket, holdings):

**[Paste your Loom / screen recording link here before submitting on Naukri]**

---

## Quick start

Requires Flutter stable (tested on **3.44.3**, Dart **3.12.2**).

```bash
flutter pub get
flutter run
```

No code generation, no extra setup — runs as-is on iOS/Android simulators.

```bash
flutter test    # 28 automated tests
```

---

## Assignment features

### 1. Watchlists
- Create, rename, and delete multiple watchlists
- Add stocks from a searchable picker (10 assignment symbols)
- Drag-to-reorder within a watchlist; swipe or checkbox to remove
- Each row: **symbol, LTP, change, change %** with live updates
- Tap a row → **Buy/Sell ticket** pre-filled for that stock
- Empty states for no watchlists and empty watchlist
- **Persists across app restarts** (`shared_preferences` + debounced writes)

### 2. Live prices
- Continuous mock feed for all 10 stocks
- **Green/red flash** on tick direction (up/down)
- **Configurable tick rate** — Live Prices → tune icon → Debug Settings (slider + 1×–10× presets)
- Single source of truth: `MarketFeed` → coalesced snapshot → entire app
- Per-symbol rebuilds only (`quoteProvider` + `RepaintBoundary`); smooth under stress (50–100 ticks/sec)

### 3. Buy / Sell ticket
- Side toggle (Buy / Sell), quantity input with validation
- **Live LTP** and projected order value on the form
- Balance check (buy) and quantity-held check (sell); inline errors
- Executes at **LTP at submit time**; confirmation screen with receipt
- Wallet balance and order history **persist across restarts**
- Money math in **integer paise** — no floating-point drift

### 4. Holdings
- Per row: **symbol, qty, avg cost, LTP, current value, P&L (₹ and %)**
- Live P&L as ticks arrive; aggregate summary (invested, current, total P&L)
- Sort by P&L (default), symbol, or current value
- Tap row → sell ticket pre-filled; empty state when no positions
- **Persists across restarts**

---

## Stocks (assignment set)

`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`

Defined in `lib/core/constants.dart`.

---

## Tech stack

| Layer | Choice |
|--------|--------|
| UI | Flutter (Material 3), Zerodha Kite-inspired compact market UI |
| State | Riverpod 2 — granular `.select()` rebuilds |
| Navigation | go_router — shell tabs + deep links |
| Persistence | `shared_preferences` behind `KeyValueStore` |
| Money | Custom `Money` type (int paise) |
| Fonts | Google Fonts (Plus Jakarta Sans) |

---

## Architecture (high level)

```
MarketFeed (Timer, random-walk ticks)
        │
        ▼
TickCoalescer (one flush per frame)
        │
        ▼
marketSnapshotProvider  ──►  quoteProvider(symbol)  ──►  PriceCell / rows
        │                         │
        │                         └──►  TradeController (reads feed.latest at submit)
        │
        └──►  holdingViewProvider  ──►  Holdings P&L + summary
```

**Key design choices**
- Prices keyed by **symbol**, never list index → correct binding after reorder; same price in two watchlists
- **Immutable per-frame snapshot** → summary always equals sum of rows
- **Holdings store total cost (paise)**, not averaged averages → no drift on repeated buys/sells
- Orders fill at authoritative `MarketFeed.latest`, not the throttled UI snapshot

Folder layout: `lib/features/{market,watchlist,trading,portfolio}/` with `application`, `data`, `domain`, `presentation`.

---

## Stress demo (for reviewers)

1. Open **Live Prices** (Explore → Live tape, or `/prices`)
2. Tap **tune icon** → Debug Settings
3. Set **10×** preset (~100 ticks/sec overall)
4. Scroll the list — only changed cells flash; UI stays responsive

---

## Testing

| Area | Coverage |
|------|----------|
| Money arithmetic + 1000-op fuzz | `test/core/money_test.dart` |
| Order validation (balance, qty, edge cases) | `test/features/trading/domain/order_validator_test.dart` |
| Holdings avg-cost buy/sell lifecycle | `test/features/portfolio/application/holdings_controller_test.dart` |
| Feed determinism, price bands, stress tick volume and runtime rate changes | `test/features/market/data/market_feed_test.dart` |
| Rebuild isolation (one symbol tick ≠ other row rebuild) | `test/widget/rebuild_count_test.dart` |
| App boot smoke | `test/widget_test.dart` |

---

## Also included (beyond minimum)

- Onboarding flow with optional sell TPIN setup
- Stock detail with live candle chart + pivot S/R levels
- Order receipt screen, profile sheet, order history
- Custom app icon (Android adaptive + iOS)
- Automated coverage for money arithmetic, order validation, holdings lifecycle, market feed behavior, and widget rebuild isolation

---

## Known limitations

- Mock feed runs on the UI isolate (fine at assignment tick rates; isolate would scale further)
- Market orders only — full fill at LTP, no brokerage model
- Order history persisted but viewed via Profile sheet (no dedicated screen)

---

## Author

**Mayur Bobade** — submitted for 021 Trading App Flutter Assignment (Naukri / DHLLP), deadline 04 Dec 2026.
