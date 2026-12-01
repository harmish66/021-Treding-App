/// Application-wide constants for 021 Trading App.
abstract final class AppConstants {
  static const String appName = '021 Trading';
  static const String appTagline = 'NSE Equity Simulation';
  static const String currencySymbol = '₹';
  static const String defaultLocale = 'en_IN';

  /// Initial simulated wallet balance: ₹5,00,000.00
  static const String initialWalletBalance = '500000.00';

  /// Default market tick interval in milliseconds.
  /// 1500ms provides a calm, readable real-time price update cadence.
  static const int defaultTickIntervalMs = 1500;
  static const int minTickIntervalMs = 100;
  static const int maxTickIntervalMs = 3000;

  /// Persistence schema version for safe migration/recovery.
  static const int storageSchemaVersion = 1;

  /// Storage keys
  static const String keySchemaVersion = 'trading_021_schema_version';
  static const String keyWatchlists = 'trading_021_watchlists_v1';
  static const String keySelectedWatchlistId = 'trading_021_selected_wl_v1';
  static const String keyWalletBalance = 'trading_021_wallet_v1';
  static const String keyHoldings = 'trading_021_holdings_v1';
  static const String keyOrderHistory = 'trading_021_orders_v1';
  static const String keyThemeMode = 'trading_021_theme_mode_v1';
  static const String keyTickIntervalMs = 'trading_021_tick_ms_v1';
}
