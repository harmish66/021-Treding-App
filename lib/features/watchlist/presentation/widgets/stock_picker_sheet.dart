import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/widgets/stock_row.dart';
import 'package:trading_021/features/watchlist/presentation/providers/watchlist_provider.dart';

/// Bottom sheet picker showing all 10 available stocks for adding/removing
/// from a specific watchlist.
class StockPickerSheet extends ConsumerStatefulWidget {
  const StockPickerSheet({super.key, required this.watchlistId});

  final String watchlistId;

  static Future<void> show(BuildContext context, String watchlistId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => StockPickerSheet(watchlistId: watchlistId),
    );
  }

  @override
  ConsumerState<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends ConsumerState<StockPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final wlState = ref.watch(watchlistProvider);
    final watchlist = wlState.watchlists
        .where((w) => w.id == widget.watchlistId)
        .firstOrNull;
    final existingSymbols = watchlist?.symbols.toSet() ?? const <String>{};

    final filtered = StockConstants.stocks.where((stock) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return stock.symbol.toLowerCase().contains(q) ||
          stock.companyName.toLowerCase().contains(q) ||
          stock.sector.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: fintech.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Stocks',
                          style: theme.textTheme.titleLarge,
                        ),
                        if (watchlist != null)
                          Text(
                            'To ${watchlist.name}',
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _query = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search symbol or company...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final stock = filtered[index];
                  final isAdded = existingSymbols.contains(stock.symbol);

                  return StockRow(
                    symbol: stock.symbol,
                    enableFlash: false,
                    showSector: true,
                    onTap: () => _toggleStock(stock.symbol, isAdded),
                    trailingAction: IconButton(
                      tooltip: isAdded ? 'Remove from watchlist' : 'Add to watchlist',
                      onPressed: () => _toggleStock(stock.symbol, isAdded),
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isAdded
                              ? fintech.gainBg
                              : fintech.surfaceElevated,
                          borderRadius: AppRadius.chip,
                          border: Border.all(
                            color: isAdded ? fintech.gain : fintech.border,
                          ),
                        ),
                        child: Icon(
                          isAdded ? Icons.check : Icons.add,
                          size: 16,
                          color: isAdded
                              ? fintech.gain
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleStock(String symbol, bool isAdded) async {
    final notifier = ref.read(watchlistProvider.notifier);
    if (isAdded) {
      await notifier.removeStock(widget.watchlistId, symbol);
    } else {
      await notifier.addStock(widget.watchlistId, symbol);
    }
  }
}
