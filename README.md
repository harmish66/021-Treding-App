# 021 Trading App

A Flutter-based simulated Indian NSE stock trading application featuring live mock market prices over a local WebSocket feed, multiple persistent watchlists, simulated Buy/Sell order execution (Equity Delivery, Intraday, and F&O), wallet management, and real-time portfolio tracking.

## Features

1. **Watchlist (Default Tab)**
   - Multiple watchlists with create, rename, and delete support (including safe fallback when deleting the selected watchlist).
   - Stock picker displaying all 10 supported NSE equities with search and duplicate prevention.
   - Drag-and-drop stock reordering (`ReorderableListView.builder`) that preserves live price stream bindings.
   - Live price and change updates in place; tapping any stock opens the Buy/Sell ticket preselected.
   - Available wallet funds displayed in the Watchlist header.
   - Full persistence of watchlists, stock ordering, and selected watchlist across restarts.

2. **Market (Live Prices Mimic)**
   - Real-time simulated WebSocket feed for all 10 NSE stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).
   - Live Advancing / Declining breadth strip, sector filter chips, and text search.
   - Localized `Consumer` listeners per stock row so price ticks only rebuild the affected numeric readout.

3. **Buy / Sell Ticket & Orders**
   - Supports **Delivery**, **Intraday**, and **F&O** (Futures, Call CE, Put PE with strike/expiry/lot sizing) as well as **Market**, **Limit**, and **SL** order types with **DAY** / **IOC** validity.
   - Market orders execute at the latest LTP at submission time; Limit/SL inputs include a **Use LTP** quick-fill button.
   - Decimal-safe projected order value (`quantity * price`), indicative SEBI/exchange statutory charges, post-trade balance/shares preview, and SEBI risk disclosure notice.
   - Inline validation rejecting zero, negative, fractional, and non-numeric quantities, plus insufficient wallet balance (Buy) and insufficient holdings (Sell).
   - Transactional execution service (`TradeExecutionService`) ensuring failed orders never partially mutate wallet or holdings.
   - Order confirmation screen and persisted **Orders** tab.

4. **Portfolio (Holdings)**
   - Displays symbol, quantity, quantity-weighted average purchase price, live LTP, current market value, and live P&L (currency and percentage).
   - Portfolio summary always equals the exact sum of individual holdings.
   - Sorting by P&L (High to Low / Low to High), Symbol (A to Z), and Current Value.
   - Zero-quantity holdings are automatically removed on full exit.
   - Polished empty state when no holdings exist.

## Technology Stack

- **Flutter** (Stable channel, Material 3 light theme, portrait-locked)
- **Dart** (Sound null safety)
- **State Management**: `flutter_riverpod`
- **Local Persistence**: `shared_preferences` (versioned JSON storage)
- **Financial Precision**: `decimal` (exact base-10 arithmetic, no IEEE 754 float drift)
- **Formatting**: `intl` (Indian Rupee `en_IN` formatting and timestamps)

## Architecture

The project follows Clean Architecture with feature-first organization:
- **Presentation**: Screens, localized Riverpod consumers, and reusable widgets.
- **State Management**: Riverpod `Notifier` and `StreamProvider.family` providers isolated by feature.
- **Domain**: Immutable entities, repository interfaces, and pure transactional services (`TradeExecutionService`).
- **Data**: Repository implementations backed by `StorageService` with graceful fallback on missing/corrupted data.
- **Services**: Singleton `MarketSocketServer` and `MarketDataService` shared across the entire application.

## Folder Structure

```text
lib/
  main.dart
  app/
    app.dart                  # Root MaterialApp (Material 3 light theme)
    providers/                # Shared StorageService and MarketDataService providers
    router/                   # Kite-style 4-tab shell (Watchlist, Market, Orders, Portfolio)
  core/
    constants/                # App constants and 10-stock master list
    services/                 # StorageService, MarketSocketServer, and MarketDataService
    theme/                    # Centralized colors, typography, spacing, radii, dimensions
    utils/                    # DecimalUtils, CurrencyFormatter, PercentageFormatter, Validators
    widgets/                  # Reusable UI components (AppLogo, StockRow, AppButton, etc.)
  features/
    splash/                   # Branded splash screen
    watchlist/                # Watchlist CRUD, picker, reordering, persistence
    market/                   # Live market overview, sector filters, quote streams
    trading/                  # Buy/Sell ticket, F&O panel, order execution, confirmation, history
    holdings/                 # Portfolio summary, live P&L, sorting, holdings persistence
test/                         # Unit and widget test suite
```

## Installation Instructions

1. Ensure Flutter (stable channel) is installed and on your `PATH`.
2. Clone the repository and fetch dependencies:

```bash
git clone https://github.com/harmish66/021-Treding-App.git
cd 021-Treding-App
flutter pub get
```

No environment variables, API keys, or external backend services are required.

## Running Instructions

```bash
flutter run
```

To build a debug APK:

```bash
flutter build apk --debug
```

## Testing Instructions

Run static analysis and the full unit + widget test suite:

```bash
flutter analyze
flutter test
```

## Mock Market-Data Engine

`MarketSocketServer` (`lib/core/services/market_socket_server.dart`) and `MarketDataService` (`lib/core/services/market_data_service.dart`) serve as the single source of truth for all stock quotes:
- Binds an in-app loopback WebSocket (`ws://127.0.0.1:<port>/ws/quotes`) with an automatic in-memory fallback.
- Emits JSON ticks in `0.05` INR increments at dynamic, randomized intervals using a mean-reverting random walk bounded within +/-8% of starting price.
- Exposes per-symbol broadcast streams (`streamForSymbol(symbol)`) so widgets watching a stock only rebuild when that specific stock ticks.

## Screenshots

*(Add real device screenshots here before final submission.)*

| Watchlist | Market | Buy / Sell Ticket | Portfolio |
| --- | --- | --- | --- |
| Pending | Pending | Pending | Pending |

## Walkthrough Video

- **Video Link**: *(Add Loom / screen recording link here after recording on a device or emulator.)*

### 2-4 Minute Walkthrough Script

1. **App Launch & Watchlist (0:00 - 0:45)**: Launch the app to show the splash screen transitioning into the Watchlist tab. Switch between watchlists, create a new watchlist, add stocks from the 10-stock picker, drag-and-drop reorder stocks while live prices update, and rename/delete a watchlist.
2. **Live Market (0:45 - 1:20)**: Open the Market tab, show all 10 NSE stocks updating live, filter by sector/search, and scroll smoothly during updates.
3. **Buy / Sell Order Ticket (1:20 - 2:20)**: Tap a stock to open the pre-filled Buy/Sell ticket. Demonstrate inline validation (0, negative, fractional, and insufficient balance), switch between Delivery / F&O and Market / Limit (`Use LTP`), place a Buy order, and view Order Confirmation and the Orders tab.
4. **Portfolio & Persistence (2:20 - 3:15)**: Open Portfolio to show live P&L, aggregate summary, and sorting (P&L, Symbol, Current Value). Execute a partial and full Sell order (showing zero-quantity removal), then restart the app to verify watchlists, wallet balance, holdings, and orders are restored.
