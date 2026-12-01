import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/validators.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/app_button.dart';
import 'package:trading_021/core/widgets/app_text_field.dart';
import 'package:trading_021/core/widgets/confirmation_dialog.dart';
import 'package:trading_021/core/widgets/empty_state.dart';
import 'package:trading_021/core/widgets/stock_row.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';
import 'package:trading_021/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_021/features/watchlist/presentation/providers/watchlist_provider.dart';
import 'package:trading_021/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:trading_021/features/watchlist/presentation/widgets/watchlist_selector.dart';

/// Watchlist management screen with multi-watchlist CRUD,
/// live price updates, and drag-and-drop stock reordering.
class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wlState = ref.watch(watchlistProvider);
    final walletBalance = ref.watch(
      tradingProvider.select((s) => s.walletBalance),
    );
    final selected = wlState.selectedWatchlist;
    final fintech = context.fintechColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Watchlist',
        subtitle: selected != null
            ? '${selected.symbols.length}/${StockConstants.stocks.length} stocks  |  Funds ${CurrencyFormatter.format(walletBalance)}'
            : 'Funds ${CurrencyFormatter.format(walletBalance)}',
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          if (selected != null) ...[
            IconButton(
              tooltip: 'Add stocks',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => StockPickerSheet.show(context, selected.id),
            ),
            PopupMenuButton<_WatchlistAction>(
              tooltip: 'Watchlist options',
              onSelected: (action) => _handleMenuAction(
                context,
                ref,
                action,
                selected,
                wlState.watchlists,
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _WatchlistAction.rename,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Rename watchlist'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _WatchlistAction.delete,
                  enabled: wlState.watchlists.length > 1,
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: wlState.watchlists.length > 1
                            ? fintech.loss
                            : fintech.textTertiary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Delete watchlist',
                        style: TextStyle(
                          color: wlState.watchlists.length > 1
                              ? fintech.loss
                              : fintech.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          WatchlistSelector(
            watchlists: wlState.watchlists,
            selectedId: wlState.selectedWatchlistId,
            onSelect: (id) =>
                ref.read(watchlistProvider.notifier).selectWatchlist(id),
            onCreate: () => _showNameDialog(
              context,
              ref,
              title: 'New Watchlist',
              confirmLabel: 'Create',
              existingNames: wlState.watchlists.map((w) => w.name),
              onSubmit: (name) =>
                  ref.read(watchlistProvider.notifier).createWatchlist(name),
            ),
          ),
          Expanded(
            child: selected == null || selected.symbols.isEmpty
                ? AppEmptyState(
                    icon: Icons.bookmark_border,
                    title: 'This watchlist is empty',
                    description:
                        'Add stocks from the ${StockConstants.stocks.length} available NSE equities to track live prices.',
                    actionLabel: 'Add Stocks',
                    onAction: selected == null
                        ? null
                        : () => StockPickerSheet.show(context, selected.id),
                  )
                : Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        color: fintech.surfaceElevated,
                        child: Text(
                          'Drag handle to reorder  |  Tap stock to trade',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                      Expanded(
                        child: ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          itemCount: selected.symbols.length,
                          onReorderItem: (oldIndex, newIndex) {
                            ref.read(watchlistProvider.notifier).reorderStock(
                                  selected.id,
                                  oldIndex,
                                  newIndex,
                                  adjustForRemoval: false,
                                );
                          },
                          itemBuilder: (context, index) {
                            final symbol = selected.symbols[index];
                            return Column(
                              key: ValueKey('${selected.id}_$symbol'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StockRow(
                                  symbol: symbol,
                                  onTap: () => AppRouter.openBuySell(
                                    context,
                                    symbol: symbol,
                                  ),
                                  leading: ReorderableDragStartListener(
                                    index: index,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: Icon(
                                        Icons.drag_indicator,
                                        size: 20,
                                        color: fintech.textTertiary,
                                      ),
                                    ),
                                  ),
                                  trailingAction: IconButton(
                                    tooltip: 'Remove from watchlist',
                                    icon: Icon(
                                      Icons.close,
                                      size: 18,
                                      color: fintech.textTertiary,
                                    ),
                                    onPressed: () => ref
                                        .read(watchlistProvider.notifier)
                                        .removeStock(selected.id, symbol),
                                  ),
                                ),
                                const Divider(height: 1),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    _WatchlistAction action,
    Watchlist selected,
    List<Watchlist> allWatchlists,
  ) async {
    switch (action) {
      case _WatchlistAction.rename:
        await _showNameDialog(
          context,
          ref,
          title: 'Rename Watchlist',
          confirmLabel: 'Save',
          initialValue: selected.name,
          existingNames: allWatchlists.map((w) => w.name),
          onSubmit: (name) => ref
              .read(watchlistProvider.notifier)
              .renameWatchlist(selected.id, name),
        );
      case _WatchlistAction.delete:
        final confirmed = await ConfirmationDialog.show(
          context,
          title: 'Delete "${selected.name}"?',
          message:
              'This removes the watchlist and its stock ordering. Your holdings and orders are not affected.',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
        if (confirmed) {
          await ref
              .read(watchlistProvider.notifier)
              .deleteWatchlist(selected.id);
        }
    }
  }

  Future<void> _showNameDialog(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String confirmLabel,
    String? initialValue,
    required Iterable<String> existingNames,
    required Future<void> Function(String name) onSubmit,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _WatchlistNameDialog(
        title: title,
        confirmLabel: confirmLabel,
        initialValue: initialValue,
        existingNames: existingNames,
        onSubmit: onSubmit,
      ),
    );
  }
}

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.existingNames,
    required this.onSubmit,
    this.initialValue,
  });

  final String title;
  final String confirmLabel;
  final String? initialValue;
  final Iterable<String> existingNames;
  final Future<void> Function(String name) onSubmit;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final err = Validators.validateWatchlistName(
      _controller.text,
      existingNames: widget.existingNames,
      currentName: widget.initialValue,
    );
    if (err != null) {
      setState(() => _errorText = err);
      return;
    }
    final trimmed = _controller.text.trim();
    Navigator.of(context).pop();
    widget.onSubmit(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      title: Text(widget.title),
      content: AppTextField(
        controller: _controller,
        label: 'Watchlist Name',
        hintText: 'e.g. Banking Picks',
        errorText: _errorText,
        autofocus: true,
        maxLength: 24,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.text,
          compact: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: widget.confirmLabel,
          compact: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}

enum _WatchlistAction { rename, delete }
