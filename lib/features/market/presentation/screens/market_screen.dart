import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/empty_state.dart';
import 'package:trading_021/core/widgets/stock_row.dart';
import 'package:trading_021/features/market/presentation/providers/market_provider.dart';

/// Live market overview screen displaying all master NSE stocks
/// with search and sector filtering.
class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedSector = 'All';

  late final List<String> _sectors = [
    'All',
    ...{for (final s in StockConstants.stocks) s.sector},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final engineState = ref.watch(marketEngineControllerProvider);
    final snapshot = ref.watch(throttledMarketSnapshotProvider).asData?.value;

    var advancing = 0;
    var declining = 0;
    if (snapshot != null) {
      for (final q in snapshot) {
        if (q.change > Decimal.zero) {
          advancing++;
        } else if (q.change < Decimal.zero) {
          declining++;
        }
      }
    }

    final stocks = StockConstants.stocks.where((s) {
      if (_selectedSector != 'All' && s.sector != _selectedSector) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.symbol.toLowerCase().contains(q) ||
          s.companyName.toLowerCase().contains(q) ||
          s.sector.toLowerCase().contains(q);
    }).toList(growable: false);

    return Scaffold(
      appBar: AppAppBar(
        title: 'Market',
        subtitle: engineState.isRunning
            ? 'WebSocket feed active'
            : 'Feed paused',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: engineState.isRunning
                    ? fintech.gainBg
                    : fintech.surfaceElevated,
                borderRadius: AppRadius.chip,
                border: Border.all(
                  color: engineState.isRunning ? fintech.gain : fintech.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: engineState.isRunning
                          ? fintech.gain
                          : fintech.neutral,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    engineState.isRunning ? 'LIVE' : 'PAUSED',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: engineState.isRunning
                          ? fintech.gain
                          : fintech.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val.trim()),
              decoration: InputDecoration(
                hintText: 'Search symbol, company, or sector...',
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
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: _sectors.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final sector = _sectors[index];
                final isSelected = sector == _selectedSector;
                return InkWell(
                  onTap: () => setState(() => _selectedSector = sector),
                  borderRadius: AppRadius.chip,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? fintech.primarySoft
                          : fintech.surfaceElevated,
                      borderRadius: AppRadius.chip,
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : fintech.border,
                      ),
                    ),
                    child: Text(
                      sector,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : fintech.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (snapshot != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: fintech.gainBg,
                        borderRadius: AppRadius.chip,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.trending_up,
                            size: 14,
                            color: fintech.gain,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$advancing Advancing',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fintech.gain,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: fintech.lossBg,
                        borderRadius: AppRadius.chip,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.trending_down,
                            size: 14,
                            color: fintech.loss,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$declining Declining',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fintech.loss,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: stocks.isEmpty
                ? AppEmptyState(
                    icon: Icons.search_off,
                    title: 'No matching stocks',
                    description: 'Try clearing your search or sector filter.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedSector = 'All';
                      });
                    },
                  )
                : ListView.separated(
                    itemCount: stocks.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final stock = stocks[index];
                      return StockRow(
                        key: ValueKey('market_${stock.symbol}'),
                        symbol: stock.symbol,
                        showSector: true,
                        onTap: () => AppRouter.openBuySell(
                          context,
                          symbol: stock.symbol,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
