# 021 Trading App

A simulated Indian NSE equity trading application built with Flutter, Dart, Riverpod, and decimal-safe financial arithmetic, following a Zerodha Kite-style Watchlist-first layout.

## Features

1. **Watchlist (Default Tab)**
   - Multiple watchlists with create, rename, and delete support (including safe fallback when deleting the selected watchlist).
   - Stock picker displaying all 10 supported NSE equities with search and duplicate prevention.
   - Drag-and-drop stock reordering (`ReorderableListView.builder`) that preserves live price stream bindings.
   - Live price and change updates in place; tapping any stock opens the Buy/Sell ticket preselected.
   - Light and dark theme toggle persisted across restarts.
   - Full persistence of watchlists, stock ordering, and selected watchlist across restarts.

2. **Market (Live Prices Mimic)**
   - Real-time simulated WebSocket feed for all 10 NSE stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).
   - Sector filter chips and text search.
   - Localized `Consumer` listeners per stock row so price ticks only rebuild the affected numeric readout.

3. **Buy / Sell Ticket & Orders**
   - Supports **Delivery**, **Intraday**, and **F&O** (Futures, Call CE, Put PE with strike/expiry/lot sizing) as well as **Market**, **Limit**, and **SL** order types.
   - Market orders execute at the latest LTP at submission time.
   - Decimal-safe projected order value (`quantity * price`) and post-trade balance/shares preview.
   - Inline validation rejecting zero, negative, fractional, and non-numeric quantities, plus insufficient wallet balance (Buy) and insufficient holdings (Sell).
   - Transactional execution service (`TradeExecutionService`) ensuring failed orders never partially mutate wallet or holdings.
   - Order confirmation screen and persisted **Orders** tab.

4. **Portfolio (Holdings)**
   - Displays symbol, quantity, quantity-weighted average purchase price, live LTP, current market value, and live P&L (currency & percentage).
   - Portfolio summary always equals the exact sum of individual holdings.
   - Sorting by P&L (High to Low / Low to High), Symbol (A to Z), and Current Value.
   - Zero-quantity holdings are automatically removed on full exit.

## Architecture

The project follows Clean Architecture with feature-first organization:

```text
lib/
  main.dart
  app/
    app.dart                  # Root MaterialApp with theme & Riverpod
    providers/                # Shared storage, market engine, and theme providers
    router/                   # Kite-style 4-tab navigation shell (Watchlist, Market, Orders, Portfolio)
  core/
    constants/                # App constants and 10-stock master list
    services/                 # StorageService, MarketSocketServer, and MarketDataService
    theme/                    # Centralized colors, typography, spacing, radii, dimensions
    utils/                    # DecimalUtils, CurrencyFormatter, PercentageFormatter, Validators
    widgets/                  # Reusable UI components (StockRow, StockPriceText, AppButton, etc.)
  features/
    watchlist/
    market/
    trading/
    holdings/
test/                         # Unit and widget test suite
```

## Mock Market Engine

`MarketSocketServer` (`lib/core/services/market_socket_server.dart`) + `MarketDataService` (`lib/core/services/market_data_service.dart`) act as the single source of truth for all stock quotes:
- Binds an in-app loopback WebSocket (`ws://127.0.0.1:<port>/ws/quotes`) with an automatic in-memory fallback.
- Emits JSON ticks in realistic `0.05` INR increments at dynamic intervals using a gentle mean-reverting random walk bounded within +/-8% of starting price.
- Exposes per-symbol broadcast streams (`streamForSymbol(symbol)`) so widgets watching `RELIANCE` only rebuild on `RELIANCE` ticks.

## Dependencies

- `flutter_riverpod`: State management and dependency injection.
- `shared_preferences`: Local persistence for watchlists, wallet, holdings, orders, and preferences.
- `decimal`: Exact base-10 arithmetic for all financial calculations.
- `intl`: Indian Rupee (`en_IN`) currency and timestamp formatting.

## Setup & Run Instructions

```bash
flutter pub get
flutter run
```

No environment variables, API keys, or backend services are required.

## Testing

Run static analysis and the full unit + widget test suite:

```bash
flutter analyze
flutter test
```

## Walkthrough Recording Plan

1. **Watchlist**: Switch watchlists, create a new watchlist, add stocks via the picker, drag-and-drop reorder stocks while prices tick live, and rename/delete a watchlist.
2. **Market**: Show all 10 live NSE stocks, filter by sector/search, and tap a stock to trade.
3. **Buy/Sell & Orders**: Test invalid/excessive quantity validation, switch between Delivery / F&O and Market / Limit, execute a Buy order, and view Order Confirmation and the Orders tab.
4. **Portfolio & Persistence**: Open Portfolio to view live P&L and sorting options, execute a partial/full Sell order, and restart the app to verify watchlists, wallet balance, holdings, and orders are restored.
