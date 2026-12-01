import 'package:decimal/decimal.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';

/// Persistence contract for wallet balance, holdings, and order history.
abstract interface class TradingRepository {
  Decimal loadWalletBalance();
  Future<void> saveWalletBalance(Decimal balance);

  Map<String, Holding> loadHoldings();
  Future<void> saveHoldings(Map<String, Holding> holdings);

  List<TradeOrder> loadOrders();
  Future<void> saveOrders(List<TradeOrder> orders);
}
