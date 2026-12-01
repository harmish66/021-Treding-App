import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/services/market_data_service.dart';
import 'package:trading_021/core/services/storage_service.dart';

/// Overridden in main() after SharedPreferences is initialized.
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden');
});

/// Single-source-of-truth MarketDataService shared across the entire app.
final marketDataServiceProvider = Provider<MarketDataService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final savedInterval = storage.getInt(AppConstants.keyTickIntervalMs);
  final service = MarketDataService(
    tickIntervalMs: savedInterval ?? AppConstants.defaultTickIntervalMs,
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

/// Persisted ThemeMode controller.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final storage = ref.watch(storageServiceProvider);
    final raw = storage.getString(AppConstants.keyThemeMode);
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final storage = ref.read(storageServiceProvider);
    await storage.setString(AppConstants.keyThemeMode, mode.name);
  }
}
