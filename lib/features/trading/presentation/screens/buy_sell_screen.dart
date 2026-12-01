import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/core/utils/validators.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/app_button.dart';
import 'package:trading_021/core/widgets/app_card.dart';
import 'package:trading_021/core/widgets/app_text_field.dart';
import 'package:trading_021/core/widgets/price_change_indicator.dart';
import 'package:trading_021/core/widgets/stock_logo.dart';
import 'package:trading_021/core/widgets/stock_price_text.dart';
import 'package:trading_021/features/market/presentation/providers/market_provider.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/domain/services/trade_execution_service.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';
import 'package:trading_021/features/trading/presentation/screens/order_confirmation_screen.dart';
import 'package:trading_021/features/trading/presentation/screens/order_history_screen.dart';
import 'package:trading_021/features/trading/presentation/widgets/buy_sell_toggle.dart';
import 'package:trading_021/features/trading/presentation/widgets/fno_options_panel.dart';
import 'package:trading_021/features/trading/presentation/widgets/order_summary_card.dart';
import 'package:trading_021/features/trading/presentation/widgets/quantity_input.dart';

/// Complete order ticket supporting Equity (Delivery / Intraday), F&O
/// (Futures, Call CE, Put PE), and Market / Limit / SL order types.
class BuySellScreen extends ConsumerStatefulWidget {
  const BuySellScreen({
    super.key,
    this.initialSymbol,
    this.initialSide = OrderSide.buy,
  });

  final String? initialSymbol;
  final OrderSide initialSide;

  @override
  ConsumerState<BuySellScreen> createState() => _BuySellScreenState();
}

class _BuySellScreenState extends ConsumerState<BuySellScreen> {
  late String _selectedSymbol;
  late OrderSide _side;
  TradingProduct _product = TradingProduct.delivery;
  OrderType _orderType = OrderType.market;
  OrderValidity _validity = OrderValidity.day;
  FnoInstrument _fnoInstrument = FnoInstrument.callOption;
  int _expiryIndex = 0;
  int? _selectedStrike;

  final _qtyController = TextEditingController(text: '1');
  final _limitPriceController = TextEditingController();
  String? _validationError;
  String? _priceError;
  String? _submissionError;

  @override
  void initState() {
    super.initState();
    _selectedSymbol =
        widget.initialSymbol ?? StockConstants.stocks.first.symbol;
    _side = widget.initialSide;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _limitPriceController.dispose();
    super.dispose();
  }

  int? get _parsedQtyOrLots {
    final err = Validators.validateQuantity(_qtyController.text);
    if (err != null) return null;
    return int.tryParse(_qtyController.text.trim());
  }

  Decimal? get _parsedCustomPrice {
    final raw = _limitPriceController.text.trim();
    if (raw.isEmpty) return null;
    final val = Decimal.tryParse(raw);
    if (val == null || val <= Decimal.zero) return null;
    return DecimalUtils.round(val);
  }

  void _onQuantityChanged(String value) {
    setState(() {
      _validationError = Validators.validateQuantity(value);
      _submissionError = null;
    });
  }

  void _onCustomPriceChanged(String value) {
    final parsed = Decimal.tryParse(value.trim());
    setState(() {
      if (value.trim().isEmpty || parsed == null || parsed <= Decimal.zero) {
        _priceError = 'Enter a valid price greater than 0';
      } else {
        _priceError = null;
      }
      _submissionError = null;
    });
  }

  void _syncDefaultLimitPrice(Decimal referencePrice) {
    if (_limitPriceController.text.trim().isEmpty) {
      _limitPriceController.text = referencePrice.toStringAsFixed(2);
    }
  }

  Future<void> _submitOrder({
    required Decimal effectivePrice,
    required int effectiveQuantity,
    required String? contractLabel,
  }) async {
    final qtyErr = Validators.validateQuantity(_qtyController.text);
    if (qtyErr != null) {
      setState(() => _validationError = qtyErr);
      return;
    }
    if (_orderType != OrderType.market && _parsedCustomPrice == null) {
      setState(() => _priceError = 'Enter a valid price greater than 0');
      return;
    }

    final result = await ref.read(tradingProvider.notifier).placeOrder(
          symbol: _selectedSymbol,
          side: _side,
          quantity: effectiveQuantity,
          overridePrice: _orderType == OrderType.market && _product != TradingProduct.fno
              ? null
              : effectivePrice,
          productTag: _product.label,
          orderTypeTag: _orderType.label,
          contractLabel: contractLabel,
          isFno: _product == TradingProduct.fno,
        );

    if (!mounted) return;

    switch (result) {
      case TradeExecutionSuccess(:final order):
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderConfirmationScreen(order: order),
          ),
        );
      case TradeExecutionFailure(:final message):
        setState(() {
          _submissionError = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final master = StockConstants.findBySymbol(_selectedSymbol);
    final quote = ref.watch(stockQuoteProvider(_selectedSymbol)).asData?.value;
    final tradingState = ref.watch(tradingProvider);

    final spotLtp = quote?.ltp ?? master?.startingPrice ?? Decimal.zero;
    final lotSize = master?.lotSize ?? 250;
    final strikes = FnoPricingHelper.generateStrikes(spotLtp);
    final activeStrike = (_selectedStrike != null && strikes.contains(_selectedStrike))
        ? _selectedStrike!
        : strikes[2]; // ATM strike by default

    final isFno = _product == TradingProduct.fno;
    final contractPrice = isFno
        ? FnoPricingHelper.contractPrice(
            instrument: _fnoInstrument,
            ltp: spotLtp,
            strike: activeStrike,
            expiryIndex: _expiryIndex,
          )
        : spotLtp;

    final effectivePrice = _orderType == OrderType.market
        ? contractPrice
        : (_parsedCustomPrice ?? contractPrice);

    final rawInputQty = _parsedQtyOrLots ?? 0;
    final effectiveQuantity = isFno ? rawInputQty * lotSize : rawInputQty;
    final projectedValue = DecimalUtils.orderValue(
      quantity: effectiveQuantity,
      price: effectivePrice,
    );

    final String? contractLabel;
    if (!isFno) {
      contractLabel = null;
    } else if (_fnoInstrument == FnoInstrument.futures) {
      contractLabel = '$_selectedSymbol FUT';
    } else {
      final suffix = _fnoInstrument == FnoInstrument.callOption ? 'CE' : 'PE';
      contractLabel = '$_selectedSymbol $activeStrike $suffix';
    }

    final availableHolding = tradingState.holdingFor(_selectedSymbol);
    final availableHoldingQty = availableHolding?.quantity ?? 0;

    final bool hasSufficientFundsOrHoldings = (_side == OrderSide.buy || isFno)
        ? projectedValue <= tradingState.walletBalance
        : effectiveQuantity <= availableHoldingQty;

    final String? inlineError;
    if (_validationError != null) {
      inlineError = _validationError;
    } else if ((_side == OrderSide.buy || isFno) &&
        effectiveQuantity > 0 &&
        projectedValue > tradingState.walletBalance) {
      inlineError =
          'Insufficient wallet balance (need ${CurrencyFormatter.format(projectedValue)})';
    } else if (_side == OrderSide.sell &&
        !isFno &&
        effectiveQuantity > availableHoldingQty) {
      inlineError =
          'Insufficient holdings (available: $availableHoldingQty shares)';
    } else {
      inlineError = null;
    }

    final canSubmit = !tradingState.isSubmitting &&
        effectiveQuantity > 0 &&
        inlineError == null &&
        (_orderType == OrderType.market || _priceError == null);

    return Scaffold(
      appBar: AppAppBar(
        title: 'Place Order',
        subtitle: contractLabel ?? _selectedSymbol,
        actions: [
          IconButton(
            tooltip: 'Order history',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: fintech.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isFno ? 'Margin / Value' : 'Order Value',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(projectedValue),
                      style: AppTypography.numericMedium(
                        hasSufficientFundsOrHoldings
                            ? fintech.textPrimary
                            : fintech.loss,
                      ),
                    ),
                    Text(
                      'Avail: ${CurrencyFormatter.format(tradingState.walletBalance)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: fintech.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: AppButton(
                  label:
                      '${_side == OrderSide.buy ? 'BUY' : 'SELL'} ${contractLabel ?? _selectedSymbol}',
                  variant: _side == OrderSide.buy
                      ? AppButtonVariant.buy
                      : AppButtonVariant.sell,
                  isLoading: tradingState.isSubmitting,
                  onPressed: canSubmit
                      ? () => _submitOrder(
                            effectivePrice: effectivePrice,
                            effectiveQuantity: effectiveQuantity,
                            contractLabel: contractLabel,
                          )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stock Selector & Live Quote Header
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StockLogo(symbol: _selectedSymbol),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSymbol,
                            isExpanded: true,
                            isDense: true,
                            items: StockConstants.stocks.map((stock) {
                              return DropdownMenuItem<String>(
                                value: stock.symbol,
                                child: Text(
                                  stock.symbol,
                                  style: theme.textTheme.titleMedium,
                                ),
                              );
                            }).toList(),
                            onChanged: (nextSymbol) {
                              if (nextSymbol != null) {
                                setState(() {
                                  _selectedSymbol = nextSymbol;
                                  _selectedStrike = null;
                                  _limitPriceController.clear();
                                  _priceError = null;
                                  _submissionError = null;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      if (quote != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            StockPriceText(
                              price: quote.ltp,
                              tickDirection: quote.tickDirection,
                            ),
                            const SizedBox(height: 2),
                            PriceChangeIndicator(
                              change: quote.change,
                              changePercent: quote.changePercent,
                              compact: true,
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: fintech.surfaceElevated,
                          borderRadius: AppRadius.badge,
                          border: Border.all(color: fintech.border),
                        ),
                        child: Text(
                          isFno ? 'NFO' : 'NSE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          master?.companyName ?? '',
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (availableHolding != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Holding: ${availableHolding.quantity} shares @ Avg ${CurrencyFormatter.format(availableHolding.averagePrice)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (quote != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'High: ${CurrencyFormatter.format(quote.dayHigh)}',
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          'Low: ${CurrencyFormatter.format(quote.dayLow)}',
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          'Prev: ${CurrencyFormatter.format(quote.previousClose)}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Buy / Sell Segmented Toggle
            BuySellToggle(
              side: _side,
              onChanged: (nextSide) {
                setState(() {
                  _side = nextSide;
                  _submissionError = null;
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Product, Order Type & Validity Card
            AppCard(
              padding: AppSpacing.compactCardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Product Segment', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: TradingProduct.values.map((prod) {
                      final selected = prod == _product;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: prod == TradingProduct.values.last
                                ? 0
                                : AppSpacing.xs,
                          ),
                          child: _TicketOptionChip(
                            label: prod.label,
                            selected: selected,
                            onTap: () {
                              setState(() {
                                _product = prod;
                                _limitPriceController.clear();
                                _priceError = null;
                                _submissionError = null;
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order Type', style: theme.textTheme.titleSmall),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: OrderType.values.map((type) {
                                final selected = type == _orderType;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: type == OrderType.values.last
                                          ? 0
                                          : AppSpacing.xs,
                                    ),
                                    child: _TicketOptionChip(
                                      label: type.label,
                                      selected: selected,
                                      onTap: () {
                                        setState(() {
                                          _orderType = type;
                                          _priceError = null;
                                          if (type != OrderType.market) {
                                            _syncDefaultLimitPrice(contractPrice);
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Validity', style: theme.textTheme.titleSmall),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: OrderValidity.values.map((val) {
                                final selected = val == _validity;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: val == OrderValidity.values.last
                                          ? 0
                                          : AppSpacing.xs,
                                    ),
                                    child: _TicketOptionChip(
                                      label: val.label,
                                      selected: selected,
                                      onTap: () => setState(() => _validity = val),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // F&O Contract Options (shown when F&O is selected)
            if (isFno) ...[
              FnoOptionsPanel(
                instrument: _fnoInstrument,
                expiryIndex: _expiryIndex,
                selectedStrike: activeStrike,
                strikes: strikes,
                lotSize: lotSize,
                contractPrice: contractPrice,
                onInstrumentChanged: (val) => setState(() {
                  _fnoInstrument = val;
                  _limitPriceController.clear();
                }),
                onExpiryChanged: (idx) => setState(() {
                  _expiryIndex = idx;
                  _limitPriceController.clear();
                }),
                onStrikeChanged: (strike) => setState(() {
                  _selectedStrike = strike;
                  _limitPriceController.clear();
                }),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // Custom Limit / SL Price input when not Market
            if (_orderType != OrderType.market) ...[
              AppTextField(
                controller: _limitPriceController,
                label: _orderType == OrderType.limit
                    ? 'Limit Price (₹)'
                    : 'Stop-Loss Trigger Price (₹)',
                hintText: 'Enter price',
                errorText: _priceError,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                suffixIcon: TextButton(
                  onPressed: () {
                    final formatted = contractPrice.toStringAsFixed(2);
                    _limitPriceController.text = formatted;
                    _limitPriceController.selection = TextSelection.collapsed(
                      offset: formatted.length,
                    );
                    _onCustomPriceChanged(formatted);
                  },
                  child: const Text('Use LTP'),
                ),
                onChanged: _onCustomPriceChanged,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Current ${isFno ? 'Contract' : 'Market'} Price: ${CurrencyFormatter.format(contractPrice)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fintech.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // Quantity / Lots Input
            QuantityInput(
              controller: _qtyController,
              label: isFno ? 'Lots (1 Lot = $lotSize qty)' : 'Quantity (NSE)',
              errorText: inlineError,
              maxSellableQty: (!isFno && _side == OrderSide.sell)
                  ? availableHoldingQty
                  : null,
              onChanged: _onQuantityChanged,
            ),
            if (isFno && rawInputQty > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$rawInputQty lot${rawInputQty == 1 ? '' : 's'} x $lotSize = $effectiveQuantity total units',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),

            // Order Summary
            OrderSummaryCard(
              side: _side,
              ltp: effectivePrice,
              quantity: effectiveQuantity,
              projectedValue: projectedValue,
              walletBalance: tradingState.walletBalance,
              availableHoldingQty: availableHoldingQty,
              hasSufficientFundsOrHoldings: hasSufficientFundsOrHoldings,
              productLabel: _product.label,
              orderTypeLabel: _orderType.label,
              validityLabel: _validity.label,
              isFno: isFno,
            ),
            const SizedBox(height: AppSpacing.md),

            // SEBI Risk & Regulatory Disclosure Notice
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: fintech.surfaceElevated,
                borderRadius: AppRadius.button,
                border: Border.all(color: fintech.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: fintech.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      isFno
                          ? 'SEBI Risk Disclosure: 9 out of 10 individual traders in equity Futures and Options incurred net losses. Simulated order for practice only.'
                          : 'SEBI Notice: Investments in securities market are subject to market risks. Simulated order for educational practice only.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: fintech.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_submissionError != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: fintech.lossBg,
                  borderRadius: AppRadius.button,
                  border: Border.all(
                    color: fintech.loss.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: fintech.loss, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _submissionError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: fintech.loss,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _TicketOptionChip extends StatelessWidget {
  const _TicketOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chip,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? fintech.primarySoft : fintech.surfaceElevated,
          borderRadius: AppRadius.chip,
          border: Border.all(
            color: selected ? theme.colorScheme.primary : fintech.border,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? theme.colorScheme.primary : fintech.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
