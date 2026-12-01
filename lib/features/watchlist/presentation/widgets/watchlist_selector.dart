import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/features/watchlist/domain/models/watchlist.dart';

/// Horizontal selector bar for switching between user watchlists.
class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({
    super.key,
    required this.watchlists,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
  });

  final List<Watchlist> watchlists;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: fintech.border)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        itemCount: watchlists.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == watchlists.length) {
            return InkWell(
              onTap: onCreate,
              borderRadius: AppRadius.chip,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.chip,
                  border: Border.all(color: fintech.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'New',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final wl = watchlists[index];
          final isSelected = wl.id == selectedId;
          return InkWell(
            onTap: () => onSelect(wl.id),
            borderRadius: AppRadius.chip,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14),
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
                '${wl.name} (${wl.symbols.length})',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : fintech.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
