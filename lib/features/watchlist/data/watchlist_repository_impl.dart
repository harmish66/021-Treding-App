import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/services/storage_service.dart';
import 'package:trading_021/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_021/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._storage);

  final StorageService _storage;

  static List<Watchlist> get defaultWatchlists => const [
    Watchlist(
      id: 'wl_default_1',
      name: 'Nifty Core',
      symbols: ['RELIANCE', 'TCS', 'HDFCBANK', 'INFY', 'ICICIBANK'],
    ),
    Watchlist(
      id: 'wl_default_2',
      name: 'Banking & Telecom',
      symbols: ['SBIN', 'AXISBANK', 'BHARTIARTL'],
    ),
  ];

  @override
  List<Watchlist> loadWatchlists() {
    final rawList = _storage.getJsonList(AppConstants.keyWatchlists);
    if (rawList == null) {
      return defaultWatchlists;
    }

    final parsed = <Watchlist>[];
    for (final item in rawList) {
      final wl = Watchlist.fromJson(item);
      if (wl.id.isEmpty) continue;
      // Filter to valid master symbols and deduplicate preserving order
      final seen = <String>{};
      final validSymbols = <String>[];
      for (final symbol in wl.symbols) {
        if (StockConstants.findBySymbol(symbol) != null && seen.add(symbol)) {
          validSymbols.add(symbol);
        }
      }
      parsed.add(wl.copyWith(symbols: List<String>.unmodifiable(validSymbols)));
    }

    return parsed.isEmpty ? defaultWatchlists : parsed;
  }

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    await _storage.setJsonList(
      AppConstants.keyWatchlists,
      watchlists.map((w) => w.toJson()).toList(),
    );
  }

  @override
  String? loadSelectedWatchlistId() {
    return _storage.getString(AppConstants.keySelectedWatchlistId);
  }

  @override
  Future<void> saveSelectedWatchlistId(String? id) async {
    if (id == null) {
      await _storage.remove(AppConstants.keySelectedWatchlistId);
    } else {
      await _storage.setString(AppConstants.keySelectedWatchlistId, id);
    }
  }
}
