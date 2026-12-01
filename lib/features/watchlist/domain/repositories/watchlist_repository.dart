import 'package:trading_021/features/watchlist/domain/models/watchlist.dart';

/// Persistence contract for watchlists.
abstract interface class WatchlistRepository {
  List<Watchlist> loadWatchlists();
  Future<void> saveWatchlists(List<Watchlist> watchlists);
  String? loadSelectedWatchlistId();
  Future<void> saveSelectedWatchlistId(String? id);
}
