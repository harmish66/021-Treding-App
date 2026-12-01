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
