import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/services/storage_service.dart';
import 'package:trading_021/features/watchlist/presentation/providers/watchlist_provider.dart';

void main() {
  Future<ProviderContainer> createContainer() async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    await storage.initialize();
    return ProviderContainer(
      overrides: [storageServiceProvider.overrideWithValue(storage)],
    );
  }

  group('Watchlist CRUD, Reordering, and Persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('creates, renames, and deletes watchlists including selected fallback', () async {
      final container = await createContainer();
      addTearDown(container.dispose);

      final notifier = container.read(watchlistProvider.notifier);
      final initialCount = container.read(watchlistProvider).watchlists.length;
      expect(initialCount, 2);

      await notifier.createWatchlist('IT Leaders');
      var state = container.read(watchlistProvider);
      expect(state.watchlists.length, 3);
      expect(state.selectedWatchlist?.name, 'IT Leaders');

      final createdId = state.selectedWatchlistId;
      await notifier.renameWatchlist(createdId, 'Tech Giants');
      state = container.read(watchlistProvider);
      expect(state.selectedWatchlist?.name, 'Tech Giants');

      // Delete currently selected watchlist
      final deleted = await notifier.deleteWatchlist(createdId);
      expect(deleted, isTrue);
      state = container.read(watchlistProvider);
      expect(state.watchlists.length, 2);
      expect(state.selectedWatchlist, isNotNull);
      expect(state.selectedWatchlistId, isNot(createdId));
    });

    test('adds, prevents duplicates, removes, and reorders stocks', () async {
      final container = await createContainer();
      addTearDown(container.dispose);

      final notifier = container.read(watchlistProvider.notifier);
      await notifier.createWatchlist('Custom');
      final wlId = container.read(watchlistProvider).selectedWatchlistId;

      expect(await notifier.addStock(wlId, 'RELIANCE'), isTrue);
      expect(await notifier.addStock(wlId, 'TCS'), isTrue);
      expect(await notifier.addStock(wlId, 'INFY'), isTrue);

      // Duplicate add rejected
      expect(await notifier.addStock(wlId, 'TCS'), isFalse);
      expect(
        container.read(watchlistProvider).selectedWatchlist?.symbols,
        ['RELIANCE', 'TCS', 'INFY'],
      );

      // Reorder RELIANCE (index 0) to index 2 (adjustForRemoval: false)
      await notifier.reorderStock(wlId, 0, 2, adjustForRemoval: false);
      expect(
        container.read(watchlistProvider).selectedWatchlist?.symbols,
        ['TCS', 'INFY', 'RELIANCE'],
      );

      // Remove TCS
      await notifier.removeStock(wlId, 'TCS');
      expect(
        container.read(watchlistProvider).selectedWatchlist?.symbols,
        ['INFY', 'RELIANCE'],
      );
    });

    test('persists watchlists and stock ordering across restarts', () async {
      final container1 = await createContainer();
      final notifier1 = container1.read(watchlistProvider.notifier);
      await notifier1.createWatchlist('Persisted List');
      final wlId = container1.read(watchlistProvider).selectedWatchlistId;
      await notifier1.addStock(wlId, 'SBIN');
      await notifier1.addStock(wlId, 'LT');
      await notifier1.reorderStock(wlId, 0, 1, adjustForRemoval: false);
      container1.dispose();

      // Simulate fresh app restart using same SharedPreferences backing store
      final container2 = await createContainer();
      addTearDown(container2.dispose);
      final restored = container2.read(watchlistProvider);
      expect(restored.selectedWatchlist?.name, 'Persisted List');
      expect(restored.selectedWatchlist?.symbols, ['LT', 'SBIN']);
    });
  });
}
