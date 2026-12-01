import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/features/watchlist/data/watchlist_repository_impl.dart';
import 'package:trading_021/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_021/features/watchlist/domain/repositories/watchlist_repository.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return WatchlistRepositoryImpl(storage);
});

class WatchlistState {
  const WatchlistState({
    required this.watchlists,
    required this.selectedWatchlistId,
  });

  final List<Watchlist> watchlists;
  final String selectedWatchlistId;

  Watchlist? get selectedWatchlist {
    for (final wl in watchlists) {
      if (wl.id == selectedWatchlistId) return wl;
    }
    return watchlists.isNotEmpty ? watchlists.first : null;
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? selectedWatchlistId,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
    );
  }
}

final watchlistProvider = NotifierProvider<WatchlistNotifier, WatchlistState>(
  WatchlistNotifier.new,
);

class WatchlistNotifier extends Notifier<WatchlistState> {
  @override
  WatchlistState build() {
    final repo = ref.watch(watchlistRepositoryProvider);
    final watchlists = repo.loadWatchlists();
    final savedSelectedId = repo.loadSelectedWatchlistId();
    final hasSaved = watchlists.any((w) => w.id == savedSelectedId);
    final selectedId = hasSaved
        ? savedSelectedId!
        : (watchlists.isNotEmpty ? watchlists.first.id : '');
    return WatchlistState(
      watchlists: watchlists,
      selectedWatchlistId: selectedId,
    );
  }

  WatchlistRepository get _repo => ref.read(watchlistRepositoryProvider);

  Future<void> selectWatchlist(String id) async {
    if (!state.watchlists.any((w) => w.id == id)) return;
    state = state.copyWith(selectedWatchlistId: id);
    await _repo.saveSelectedWatchlistId(id);
  }

  Future<void> createWatchlist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = 'wl_${DateTime.now().microsecondsSinceEpoch}';
    final created = Watchlist(id: id, name: trimmed, symbols: const []);
    final updated = [...state.watchlists, created];
    state = WatchlistState(watchlists: updated, selectedWatchlistId: id);
    await _repo.saveWatchlists(updated);
    await _repo.saveSelectedWatchlistId(id);
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final updated = state.watchlists
        .map((w) => w.id == id ? w.copyWith(name: trimmed) : w)
        .toList();
    state = state.copyWith(watchlists: updated);
    await _repo.saveWatchlists(updated);
  }

  /// Deletes a watchlist. Prevents deleting the last remaining watchlist
  /// or handles deleting the currently selected watchlist by falling back cleanly.
  Future<bool> deleteWatchlist(String id) async {
    if (state.watchlists.length <= 1) {
      return false;
    }
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return false;

    final updated = state.watchlists.where((w) => w.id != id).toList();
    String nextSelectedId = state.selectedWatchlistId;
    if (nextSelectedId == id) {
      final fallbackIndex = index > 0 ? index - 1 : 0;
      nextSelectedId = updated[fallbackIndex].id;
    }

    state = WatchlistState(
      watchlists: updated,
      selectedWatchlistId: nextSelectedId,
    );
    await _repo.saveWatchlists(updated);
    await _repo.saveSelectedWatchlistId(nextSelectedId);
    return true;
  }

  /// Adds [symbol] to [watchlistId]. Returns false if duplicate or invalid.
  Future<bool> addStock(String watchlistId, String symbol) async {
    if (StockConstants.findBySymbol(symbol) == null) return false;
    final target = state.watchlists.where((w) => w.id == watchlistId).firstOrNull;
    if (target == null || target.symbols.contains(symbol)) return false;

    final updated = state.watchlists.map((w) {
      if (w.id != watchlistId) return w;
      return w.copyWith(
        symbols: List<String>.unmodifiable([...w.symbols, symbol]),
      );
    }).toList();

    state = state.copyWith(watchlists: updated);
    await _repo.saveWatchlists(updated);
    return true;
  }

  Future<void> removeStock(String watchlistId, String symbol) async {
    final updated = state.watchlists.map((w) {
      if (w.id != watchlistId) return w;
      return w.copyWith(
        symbols: List<String>.unmodifiable(
          w.symbols.where((s) => s != symbol),
        ),
      );
    }).toList();

    state = state.copyWith(watchlists: updated);
    await _repo.saveWatchlists(updated);
  }

  Future<void> reorderStock(
    String watchlistId,
    int oldIndex,
    int newIndex, {
    bool adjustForRemoval = true,
  }) async {
    final target = state.watchlists.where((w) => w.id == watchlistId).firstOrNull;
    if (target == null) return;
    if (oldIndex < 0 || oldIndex >= target.symbols.length) return;

    final mutable = List<String>.from(target.symbols);
    var adjustedNewIndex = newIndex;
    if (adjustForRemoval && adjustedNewIndex > oldIndex) {
      adjustedNewIndex -= 1;
    }
    if (adjustedNewIndex < 0 || adjustedNewIndex >= mutable.length) return;

    final item = mutable.removeAt(oldIndex);
    mutable.insert(adjustedNewIndex, item);

    final updated = state.watchlists.map((w) {
      if (w.id != watchlistId) return w;
      return w.copyWith(symbols: List<String>.unmodifiable(mutable));
    }).toList();

    state = state.copyWith(watchlists: updated);
    await _repo.saveWatchlists(updated);
  }
}
