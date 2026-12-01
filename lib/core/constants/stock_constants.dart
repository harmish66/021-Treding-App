import 'package:decimal/decimal.dart';

/// Immutable definition of a stock in the centralized master list.
class StockMaster {
  const StockMaster({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.startingPrice,
    required this.brandColorValue,
    this.lotSize = 250,
  });

  final String symbol;
  final String companyName;
  final String sector;
  final Decimal startingPrice;
  final int brandColorValue;
  final int lotSize;
}

/// Centralized master list of the exact 10 NSE stocks supported by the app.
abstract final class StockConstants {
  static final List<StockMaster> stocks = List<StockMaster>.unmodifiable([
    StockMaster(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      sector: 'Energy & Retail',
      startingPrice: Decimal.parse('2945.50'),
      brandColorValue: 0xFF1D4ED8,
    ),
    StockMaster(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services Ltd.',
      sector: 'IT Services',
      startingPrice: Decimal.parse('4120.75'),
      brandColorValue: 0xFF0F766E,
    ),
    StockMaster(
      symbol: 'INFY',
      companyName: 'Infosys Ltd.',
      sector: 'IT Services',
      startingPrice: Decimal.parse('1865.20'),
      brandColorValue: 0xFF0284C7,
    ),
    StockMaster(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd.',
      sector: 'Banking',
      startingPrice: Decimal.parse('1725.40'),
      brandColorValue: 0xFF1E40AF,
    ),
    StockMaster(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd.',
      sector: 'Banking',
      startingPrice: Decimal.parse('1285.90'),
      brandColorValue: 0xFFB45309,
    ),
    StockMaster(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'Banking',
      startingPrice: Decimal.parse('815.60'),
      brandColorValue: 0xFF0369A1,
    ),
    StockMaster(
      symbol: 'ITC',
      companyName: 'ITC Ltd.',
      sector: 'FMCG',
      startingPrice: Decimal.parse('482.35'),
      brandColorValue: 0xFF334155,
    ),
    StockMaster(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      sector: 'Infrastructure',
      startingPrice: Decimal.parse('3640.15'),
      brandColorValue: 0xFF475569,
    ),
    StockMaster(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd.',
      sector: 'Telecom',
      startingPrice: Decimal.parse('1592.80'),
      brandColorValue: 0xFFDC2626,
    ),
    StockMaster(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd.',
      sector: 'Banking',
      startingPrice: Decimal.parse('1168.45'),
      brandColorValue: 0xFF9F1239,
    ),
  ]);

  static final Map<String, StockMaster> bySymbol = Map<String, StockMaster>.unmodifiable({
    for (final stock in stocks) stock.symbol: stock,
  });

  static StockMaster? findBySymbol(String symbol) => bySymbol[symbol];
}
