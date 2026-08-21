# Trading App

A simulated trading app built in Flutter: live prices for 10 stocks, watchlists,
a buy/sell ticket, and a holdings screen with live P&L.

## Run instructions

Tested on Flutter 3.44.3 (stable channel), Dart 3.12.2.

```bash
flutter pub get
flutter run
```

No code generation, no `build_runner` step — the repo runs as-is.

## Architecture

```
MarketFeed (Timer.periodic, 50ms)
   │  mutates authoritative Map<String, Quote> on every tick
   ▼
TickCoalescer (marks symbols dirty, flushes once per frame)
   │  via SchedulerBinding.addPostFrameCallback
   ▼
marketSnapshotProvider  (immutable MarketSnapshot: Map<String, Quote> + frameId)
   │
   ├─ quoteProvider.family(symbol)  →  PriceCell rows (live prices, watchlists, ticket)
   ├─ holdingViewProvider.family(symbol) → holdings rows (P&L)
   └─ portfolioTotalsProvider → summary header
```

Order execution reads `MarketFeed.latest` directly (the authoritative,
un-throttled map) — never the throttled snapshot — so a fill is always at the
true price at the instant of submission.

## Design decisions & tradeoffs

**Money is `int` paise, everywhere.** No `double`, no `decimal` package.
`qty × ltp` is exact integer math with zero float drift. A 1000-operation
random fuzz test (`test/core/money_test.dart`) asserts this against an
independently-tracked total.

**Holdings store `totalCostPaise`, not `avgPrice`.** Average price is derived
for display only (`Holding.avgCost`). Averaging an average accumulates
rounding error across many buys; summing cost never does. Sells use the
proportional average-cost method and remove the holding entirely at qty 0,
which discards any 1-paise rounding residue rather than leaving a ghost row.

**The feed publishes an immutable per-frame snapshot, not a tick firehose.**
At the 10× stress setting (100 ticks/sec across 10 stocks), naively pushing
every tick to the UI would mean ~100 rebuild+repaint passes per second. The
`TickCoalescer` instead marks symbols dirty and flushes one snapshot per
frame via `SchedulerBinding.addPostFrameCallback`. Consequence: repaints are
capped at one per frame regardless of tick rate — the app cannot be made to
drop frames by turning the rate up, it just skips intermediate prices,
exactly like a real terminal. Rows and the aggregate summary both read the
same snapshot, so the summary provably equals the sum of visible rows at any
moment.

**Every price binding is keyed by symbol, never list index.** A row's only
price-relevant input is its own `symbol`; it resolves its quote via
`ref.watch(quoteProvider(symbol))`. This is the entire mechanism behind "no
stale ticks on the wrong row after reorder" and "same stock in two
watchlists shows the same price" — every subscriber reads the same map
entry, never a value passed down by position.

**Throttled re-sort on holdings.** Re-sorting the holdings list on every
frame while prices tick would rebuild the whole list, contradicting "P&L
updates without re-rendering the entire list." Row *values* update every
frame via per-symbol `.select`; the *order* is recomputed on a 500ms timer.
Membership (a buy/sell adding or removing a row) is reflected immediately —
only the reordering among existing rows is throttled.

**`shared_preferences` over SQLite/Drift.** Total persisted data is a few KB
(4 watchlists, 10 holdings, a few hundred orders) — SQLite would be justified
at 10k+ rows or with real query needs; here it's ceremony. Persistence is
behind a `KeyValueStore` interface, so swapping to Drift later is a one-file
change (`data/store/prefs_store.dart`).

**No code generation.** No freezed / json_serializable / riverpod_generator.
Hand-written models are short here, and this removes any `build_runner`
dependency from `flutter pub get && flutter run`.

## Scenario → mechanism traceability

| Scenario | Mechanism | Test |
|---|---|---|
| Watchlists restored on restart | `PrefsStore` + `appBootstrapProvider` | `test/widget_test.dart` |
| Reorder keeps price binding correct | Row keyed by symbol, resolves own quote | manual / `quoteProvider` design |
| Removed stock stops updating & stays gone | Row widget disposed; debounced write | manual |
| Same stock in 2 watchlists shows same price | Single shared snapshot map | manual |
| Only affected cells rebuild | `.select()` + value-equality `Quote` | `test/widget/rebuild_count_test.dart` |
| No jank at 50+ ticks/sec | Per-frame `TickCoalescer` | manual: DevTools timeline, 10× preset |
| Up vs down flash differs | `FlashBox` direction tween | manual |
| Prices current after navigating back | Feed is widget-independent | manual |
| LTP & order value update live on ticket | Shared snapshot provider | manual |
| Over-balance buy blocked | `OrderValidator` | `test/features/trading/domain/order_validator_test.dart` |
| Buy updates balance + avg cost | `TradeController` + `HoldingsController` | `test/features/portfolio/application/holdings_controller_test.dart` |
| Oversized sell blocked | `OrderValidator` | `order_validator_test.dart` |
| Fractional/negative/zero qty blocked | Input formatter + validator | `order_validator_test.dart` |
| No visible float drift | `int` paise end to end | `money_test.dart` (1000-op fuzz) |
| Sell to zero removes holding | Explicit zero-qty removal | `holdings_controller_test.dart` |
| Sort-by-P&L reorders as prices move | 500ms re-sort timer | `sort_providers.dart` design + manual |
| Summary equals sum of rows | Both read one frame snapshot | `portfolioTotalsProvider` design |
| Smooth with all 10 held | Same coalescer + `RepaintBoundary` per row | manual: DevTools timeline |

## Stress demo

Live Prices → tune icon (top right) → Debug Settings → drag the slider or tap
the `10x` preset (100 ticks/sec overall). Scroll the list while it's running;
only ticked cells flash, and frame pacing stays smooth because repaints are
capped at one per frame by the coalescer regardless of tick rate.

## Testing

- **Unit:** `Money` arithmetic + 1000-op drift fuzz; avg-cost across
  buy→buy→partial sell→full exit; every `OrderValidator` branch; feed
  determinism under a fixed seed and its price-band guard.
- **Widget:** app boot smoke test; the rebuild-count test, which proves
  (rather than asserts) that a tick for one symbol never rebuilds another
  symbol's cell.

Run everything with:

```bash
flutter test
```

## Known limitations & what's next

- The feed runs multiply-adds on the UI isolate. At the tick rates this app
  reaches (≤100/sec) that's negligible — the actual per-frame repaint cost is
  what the coalescer addresses — but an isolate-backed feed would be the
  next step for materially higher throughput.
- No order-book depth or partial fills; every order fills completely at LTP.
- No brokerage/charges modelling — fill value is `qty × ltp` exactly.
- Order history is persisted (`OrdersController` + `PrefsOrderRepository`)
  but has no dedicated screen yet.
- Migrating `shared_preferences` to Drift only touches `data/store/`.
