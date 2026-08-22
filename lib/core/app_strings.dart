/// Central user-facing copy. Grouped by feature for reuse and future i18n.
abstract final class AppStrings {
  // ── App ──────────────────────────────────────────────────────────────────
  static const appName = 'Trading App';
  static const appTagline = 'Invest with clarity';
  static String bootstrapFailed(Object error) => 'Failed to start: $error';

  // ── Common actions ───────────────────────────────────────────────────────
  static const cancel = 'Cancel';
  static const done = 'Done';
  static const skip = 'Skip';
  static const next = 'Next';
  static const continueLabel = 'Continue';
  static const getStarted = 'Get started';
  static const back = 'Back';
  static const create = 'Create';
  static const delete = 'Delete';
  static const rename = 'Rename';
  static const undo = 'Undo';
  static const save = 'Save';
  static const gotIt = 'Got it';
  static const max = 'Max';
  static const buy = 'Buy';
  static const sell = 'Sell';

  // ── Navigation ───────────────────────────────────────────────────────────
  static const tabExplore = 'Explore';
  static const tabWatchlists = 'Watchlists';
  static const tabHoldings = 'Holdings';
  static const heyTrader = 'Hey, Trader';
  static const livePrices = 'Live Prices';
  static const debugSettings = 'Debug Settings';

  // ── Explore / dashboard ──────────────────────────────────────────────────
  static const availableToInvest = 'Available to invest';
  static String holdingsValue(String formatted) => 'Holdings $formatted';
  static const liveTape = 'Live tape';
  static const topMovers = 'Top movers';
  static const allStocks = 'All stocks';

  // ── Watchlists ───────────────────────────────────────────────────────────
  static const watchlistsTitle = 'Watchlists';
  static const watchlistsSubtitle = 'Track the stocks you care about';
  static const noWatchlistsYet = 'No watchlists yet';
  static const noWatchlistsBody =
      'Create a watchlist to track the stocks you care about.';
  static const newWatchlist = 'New watchlist';
  static const renameWatchlist = 'Rename watchlist';
  static const createWatchlist = 'Create a watchlist';
  static const selectStocks = 'Select stocks';
  static String stocksSelected(int count) =>
      '$count stock${count == 1 ? '' : 's'} selected';
  static const newWatchlistFab = 'New watchlist';
  static const watchlistNameHelper =
      'Name is optional — pick stocks below, then tap create.';
  static const watchlistNameLabel = 'Watchlist name (optional)';
  static const watchlistNameHint = 'e.g. IT favourites';
  static const watchlistNotFound = 'Watchlist not found';
  static const watchlistEmpty = 'This watchlist is empty';
  static const watchlistEmptyBody =
      'Add stocks to start tracking their price.';
  static const addStocks = 'Add stocks';
  static const searchStocks = 'Search stocks';
  static const noSearchResults = 'No stocks match your search';
  static const inYourList = 'In your list';
  static const removeFromWatchlist = 'Remove from watchlist';
  static const deleteWatchlistTitle = 'Delete watchlist?';
  static String deleteWatchlistBody(String name) =>
      '"$name" will be removed. This can\'t be undone.';
  static String removedSymbol(String symbol) => 'Removed $symbol';
  static const chartAndLevels = 'Chart & levels';
  static const chart = 'Chart';

  // ── Holdings ─────────────────────────────────────────────────────────────
  static const holdingsTitle = 'Holdings';
  static const noHoldingsYet = 'No holdings yet';
  static const noHoldingsBody = 'Buy a stock to see it appear here.';
  static const browseLivePrices = 'Browse live prices';
  static const sort = 'Sort';
  static const sortByPnl = 'Sort by P&L';
  static const sortBySymbol = 'Sort by symbol';
  static const sortByValue = 'Sort by current value';
  static String holdingCount(int count) =>
      '$count holding${count == 1 ? '' : 's'}';
  static String sharesAvg(int qty, String avgCost) => '$qty sh · avg $avgCost';

  // ── Stock detail ─────────────────────────────────────────────────────────
  static const chartMode = 'Chart';
  static const candle = 'Candle';
  static const line = 'Line';
  static const chartFootnote =
      'Realtime candles · R1/R2 resistance · S1/S2 support · P pivot';
  static const dayRange = 'Day range';
  static const ltpInRange = 'LTP position in session range';
  static const technicalOverview = 'Technical overview';
  static const technicalOverviewBody =
      'Pivot points & RSI from the live candle series (Groww-style)';
  static const resistance2 = 'Resistance 2';
  static const resistance1 = 'Resistance 1';
  static const pivot = 'Pivot';
  static const support1 = 'Support 1';
  static const support2 = 'Support 2';
  static const performance = 'Performance';
  static const open = 'Open';
  static const sessionHigh = 'Session high';
  static const sessionLow = 'Session low';
  static const change = 'Change';
  static const rsi14 = 'RSI (14)';

  // ── Trading ticket ───────────────────────────────────────────────────────
  static String orderTitle(String symbol) => symbol;
  static String orderSubtitle(String side) => '$side order';
  static const quantity = 'Quantity';
  static const orderValue = 'Order value';
  static const availableBalance = 'Available balance';
  static const sharesHeld = 'Shares held';
  static String sellRequiresTpin(String masked) =>
      'Sell requires your TPIN ($masked)';
  static String submitOrder(String side, String symbol) => '$side $symbol';

  // ── Order receipt ────────────────────────────────────────────────────────
  static const orderReceipt = 'Order receipt';
  static String orderSuccessful(String side) => '$side order successful';
  static const orderExecutedBody =
      'Your order has been placed and executed.';
  static const orderId = 'Order ID';
  static const successful = 'Successful';
  static const fillPrice = 'Fill price';
  static const orderType = 'Order type';
  static const orderTypeMarket = 'Market · Instant';
  static const totalAmount = 'Total amount';
  static const previousBalance = 'Previous balance';
  static const updatedBalance = 'Updated balance';
  static const marketOrderInstant =
      'Market order · Executed instantly at live price';
  static const viewHoldings = 'View holdings';

  // ── TPIN ─────────────────────────────────────────────────────────────────
  static const defaultTpin = '2468';
  static String enterTpinTo(String side) => 'Enter TPIN to ${side.toLowerCase()}';
  static const tpinSellHint =
      'Authorise this sell order. Set or change TPIN from Profile.';
  static const tpinIncorrect = 'Incorrect TPIN';
  static const tpinEnterFourDigits = 'Enter all 4 digits';
  static String confirmSide(String side) => 'Confirm $side';
  static const setSellTpin = 'Set sell TPIN';
  static String tpinCurrent(String masked) => 'Current: $masked';
  static const tpinRequiredForSell =
      ' · Required for every sell order.';
  static const newTpin = 'New TPIN';
  static const confirmTpin = 'Confirm TPIN';
  static const saveTpin = 'Save TPIN';
  static String tpinUpdated(String masked) => 'Sell TPIN updated ($masked)';
  static const tpinMismatch = 'TPINs do not match';
  static const tpinSaveFailed = 'Could not save TPIN';
  static const tpinSetOptional = 'Set sell TPIN (optional)';
  static String tpinOnboardingHint(String defaultPin) =>
      'Default is $defaultPin. Choose your own 4-digit PIN for sells.';
  static const tpinEnterFourDigit = 'Enter a 4-digit TPIN';
  static const tpinEnterOrSkip = 'Enter a 4-digit TPIN or skip';
  static const profileSetTpin = 'Set sell TPIN';
  static String profileTpinCurrent(String masked) => 'Current $masked';

  // ── Profile ──────────────────────────────────────────────────────────────
  static const profile = 'Profile';
  static const orderHistory = 'Order history';
  static const orderHistorySubtitle = 'All filled buy/sell orders';
  static const holdingsNav = 'Holdings';
  static const holdingsNavSubtitle = 'Positions & live P&L';
  static const marketTickRate = 'Market tick rate';
  static const marketTickRateSubtitle = 'Stress demo · 1× / 5× / 10×';
  static const aboutBuild = 'About this build';
  static const aboutBuildSubtitle = 'Integer paise · coalesced live feed';
  static const aboutBuildBody =
      'Groww-inspired UI on top of the assignment architecture: '
      'int paise, per-frame snapshots, and TPIN-gated sells.';
  static const noOrdersYet = 'No orders yet';

  // ── Onboarding ───────────────────────────────────────────────────────────
  static const onboardingStep1Tag = 'Live prices';
  static const onboardingStep1Title = 'Markets that\nfeel alive';
  static const onboardingStep1Body =
      'Ten NSE stocks tick in real time. Only the cells that move flash — '
      'one coalesced snapshot, zero jank.';
  static const onboardingStep2Tag = 'Charts & lists';
  static const onboardingStep2Title = 'Research before\nyou trade';
  static const onboardingStep2Body =
      'Candle & line charts with support/resistance, custom watchlists, '
      'and drag-to-reorder without breaking live bindings.';
  static const onboardingStep3Tag = 'Paper trading';
  static const onboardingStep3Title = 'Trade with a\n₹10L wallet';
  static const onboardingStep3Body =
      'Buy & sell with live validation, integer paise math, instant fills, '
      'and holdings that update as the tape moves.';

  // ── Debug ────────────────────────────────────────────────────────────────
  static const tickRate = 'Tick rate';
  static String tickRateSummary(double perStock, double overall) =>
      '${perStock.toStringAsFixed(1)}/sec/stock · '
      '${overall.toStringAsFixed(0)}/sec overall';
  static String tickPreset(int preset) => '${preset}x';
  static const tickRateHint =
      'Push the rate to 10x and watch Live Prices — only ticked cells '
      'repaint, and frame pacing stays smooth because the coalescer caps '
      'repaints at one per frame regardless of tick rate.';

  // ── Validation (domain errors shown in UI) ───────────────────────────────
  static const qtyMustBePositive = 'Enter a quantity greater than 0';
  static String qtyMaxDigits(int max) =>
      'Quantity can have at most $max digits';
  static String orderExceedsBalance(String orderValue, String balance) =>
      'Order value $orderValue exceeds available balance $balance';
  static String heldSharesOnly(int held, String symbol) =>
      'You hold only $held shares of $symbol';
  static const selectAtLeastOneStock = 'Select at least one stock';
  static String defaultWatchlistName(int index) => 'Watchlist $index';
  static const watchlistNameBlank = 'Name cannot be blank';
  static const unknownSymbol = 'Unknown symbol';

  // ── Tooltips ─────────────────────────────────────────────────────────────
  static const tooltipBack = 'Back';
  static const tooltipProfile = 'Profile';
}
