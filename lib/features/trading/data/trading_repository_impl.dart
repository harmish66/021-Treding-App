import 'package:decimal/decimal.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/services/storage_service.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/domain/repositories/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  TradingRepositoryImpl(this._storage);

  final StorageService _storage;

  @override
  Decimal loadWalletBalance() {
    final raw = _storage.getString(AppConstants.keyWalletBalance);
    if (raw == null) {
      return Decimal.parse(AppConstants.initialWalletBalance);
    }
    final parsed = Decimal.tryParse(raw);
    if (parsed == null || parsed < Decimal.zero) {
      return Decimal.parse(AppConstants.initialWalletBalance);
    }
    return DecimalUtils.round(parsed);
  }

  @override
  Future<void> saveWalletBalance(Decimal balance) async {
    await _storage.setString(
      AppConstants.keyWalletBalance,
      balance.toString(),
    );
  }

  @override
  Map<String, Holding> loadHoldings() {
    final rawList = _storage.getJsonList(AppConstants.keyHoldings);
    if (rawList == null) return const {};

    final result = <String, Holding>{};
    for (final item in rawList) {
      final holding = Holding.fromJson(item);
      if (StockConstants.findBySymbol(holding.symbol) != null &&
          holding.quantity > 0 &&
          holding.averagePrice > Decimal.zero) {
        result[holding.symbol] = holding;
      }
    }
    return Map<String, Holding>.unmodifiable(result);
  }

  @override
  Future<void> saveHoldings(Map<String, Holding> holdings) async {
    await _storage.setJsonList(
      AppConstants.keyHoldings,
      holdings.values.map((h) => h.toJson()).toList(),
    );
  }

  @override
  List<TradeOrder> loadOrders() {
    final rawList = _storage.getJsonList(AppConstants.keyOrderHistory);
    if (rawList == null) return const [];

    final orders = <TradeOrder>[];
    for (final item in rawList) {
      final order = TradeOrder.fromJson(item);
      if (order.id.isNotEmpty &&
          StockConstants.findBySymbol(order.symbol) != null &&
          order.quantity > 0) {
        orders.add(order);
      }
    }
    return List<TradeOrder>.unmodifiable(orders);
  }

  @override
  Future<void> saveOrders(List<TradeOrder> orders) async {
    await _storage.setJsonList(
      AppConstants.keyOrderHistory,
      orders.map((o) => o.toJson()).toList(),
    );
  }
}
