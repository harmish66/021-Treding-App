import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';

/// Aggregated portfolio valuation computed from the sum of individual holdings.
class PortfolioSummary {
  const PortfolioSummary({
    required this.totalInvested,
    required this.totalCurrent,
  });

  static final empty = PortfolioSummary(
    totalInvested: Decimal.zero,
    totalCurrent: Decimal.zero,
  );

  final Decimal totalInvested;
  final Decimal totalCurrent;

  Decimal get totalPnl => DecimalUtils.round(totalCurrent - totalInvested);

  Decimal get totalPnlPercent => DecimalUtils.percentageChange(
    current: totalCurrent,
    base: totalInvested,
  );

  bool get isGain => totalPnl > Decimal.zero;
  bool get isLoss => totalPnl < Decimal.zero;
}
