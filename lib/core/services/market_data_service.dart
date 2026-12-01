import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/services/market_socket_server.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/features/market/domain/models/stock_quote.dart';

/// Centralized, single-source-of-truth market data client.
/// Connects over a local loopback WebSocket to [MarketSocketServer] and
/// dispatches incoming JSON quote frames to per-symbol broadcast streams.
class MarketDataService {
  MarketDataService({
    int tickIntervalMs = AppConstants.defaultTickIntervalMs,
    Random? random,
  }) : _tickIntervalMs = tickIntervalMs.clamp(
         AppConstants.minTickIntervalMs,
         AppConstants.maxTickIntervalMs,
       ),
       _random = random ?? Random() {
    _initializeQuotes();
    _server = MarketSocketServer(
      initialQuotes: _quotes,
      baseIntervalMs: _tickIntervalMs,
      random: _random,
    );
  }

  final Random _random;
  late final MarketSocketServer _server;
  int _tickIntervalMs;
  bool _isRunning = false;
  bool _isSocketConnected = false;
  bool _disposed = false;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSub;
  StreamSubscription<String>? _fallbackSub;

  final Map<String, StockQuote> _quotes = {};
  final Map<String, StreamController<StockQuote>> _symbolControllers = {};
  final StreamController<StockQuote> _allTicksController =
      StreamController<StockQuote>.broadcast();

  int get tickIntervalMs => _tickIntervalMs;
  bool get isRunning => _isRunning;
  bool get isSocketConnected => _isSocketConnected;
  String? get socketUrl => _server.wsUri?.toString();

  void _initializeQuotes() {
    final now = DateTime.now();
    for (final stock in StockConstants.stocks) {
      _quotes[stock.symbol] = StockQuote(
        symbol: stock.symbol,
        companyName: stock.companyName,
        sector: stock.sector,
        ltp: stock.startingPrice,
        previousClose: stock.startingPrice,
        previousTickPrice: stock.startingPrice,
        dayHigh: stock.startingPrice,
        dayLow: stock.startingPrice,
        updatedAt: now,
      );
      _symbolControllers[stock.symbol] =
          StreamController<StockQuote>.broadcast();
    }
  }

  /// Synchronous snapshot of a stock's latest quote.
  StockQuote getQuote(String symbol) {
    final quote = _quotes[symbol];
    if (quote == null) {
      throw ArgumentError('Unknown stock symbol: $symbol');
    }
    return quote;
  }

  /// Synchronous snapshot of all stocks in master order.
  List<StockQuote> getAllQuotes() {
    return StockConstants.stocks
        .map((s) => _quotes[s.symbol]!)
        .toList(growable: false);
  }

  /// Broadcast stream of ticks for a specific [symbol].
  Stream<StockQuote> streamForSymbol(String symbol) {
    final controller = _symbolControllers[symbol];
    if (controller == null) {
      throw ArgumentError('Unknown stock symbol: $symbol');
    }
    return controller.stream;
  }

  /// Broadcast stream of all ticks across all stocks.
  Stream<StockQuote> get allTicksStream => _allTicksController.stream;

  /// Connects the WebSocket client and starts receiving dynamic market frames.
  void start() {
    if (_disposed || _isRunning) return;
    _isRunning = true;
    unawaited(_connectAndStream());
  }

  Future<void> _connectAndStream() async {
    if (_disposed || !_isRunning) return;

    if (_socket == null) {
      final uri = await _server.startServer();
      if (_disposed || !_isRunning) return;

      if (uri != null) {
        try {
          final ws = await WebSocket.connect(uri.toString());
          if (_disposed) {
            await ws.close();
            return;
          }
          _socket = ws;
          _isSocketConnected = true;
          _socketSub = ws.listen(
            _handleIncomingFrame,
            onDone: () => _isSocketConnected = false,
            onError: (_) => _isSocketConnected = false,
          );
        } catch (_) {
          _attachFallbackStream();
        }
      } else {
        _attachFallbackStream();
      }
    }

    if (_isRunning && !_disposed) {
      _server.startStreaming();
    }
  }

  void _attachFallbackStream() {
    _fallbackSub ??= _server.fallbackStream.listen(_handleIncomingFrame);
  }

  void _handleIncomingFrame(dynamic raw) {
    if (_disposed || raw is! String) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final symbol = decoded['symbol'] as String?;
      if (symbol == null) return;
      final current = _quotes[symbol];
      if (current == null) return;

      final updated = current.copyWith(
        ltp: DecimalUtils.tryParse(
          decoded['ltp']?.toString(),
          fallback: current.ltp,
        ),
        previousTickPrice: DecimalUtils.tryParse(
          decoded['previousTickPrice']?.toString(),
          fallback: current.ltp,
        ),
        dayHigh: DecimalUtils.tryParse(
          decoded['dayHigh']?.toString(),
          fallback: current.dayHigh,
        ),
        dayLow: DecimalUtils.tryParse(
          decoded['dayLow']?.toString(),
          fallback: current.dayLow,
        ),
        updatedAt:
            DateTime.tryParse(decoded['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

      _quotes[symbol] = updated;
      _symbolControllers[symbol]?.add(updated);
      _allTicksController.add(updated);
    } catch (_) {
      // Ignore malformed frames
    }
  }

  /// Pauses incoming socket stream generation.
  void stop() {
    _isRunning = false;
    _server.stopStreaming();
  }

  /// Updates the base dynamic cadence on the socket server.
  void setTickInterval(int intervalMs) {
    final clamped = intervalMs.clamp(
      AppConstants.minTickIntervalMs,
      AppConstants.maxTickIntervalMs,
    );
    if (clamped == _tickIntervalMs) return;
    _tickIntervalMs = clamped;
    _server.setBaseInterval(clamped);
  }

  /// Generates one tick for every stock in the master list.
  /// Exposed publicly for deterministic testing.
  void tickAll() {
    if (_disposed) return;
    final now = DateTime.now();
    for (final stock in StockConstants.stocks) {
      _tickSymbol(stock.symbol, now);
    }
  }

  /// Generates one tick for a single [symbol].
  void tickSymbol(String symbol) {
    if (_disposed) return;
    _tickSymbol(symbol, DateTime.now());
  }

  void _tickSymbol(String symbol, DateTime timestamp) {
    final updated = _server.computeNextQuote(symbol, timestamp);
    if (updated == null) return;
    _quotes[symbol] = updated;
    _symbolControllers[symbol]?.add(updated);
    _allTicksController.add(updated);
  }

  /// Disposes socket connections, server, and stream controllers.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _isRunning = false;
    _isSocketConnected = false;
    _socketSub?.cancel();
    _fallbackSub?.cancel();
    unawaited(_socket?.close());
    unawaited(_server.dispose());
    for (final controller in _symbolControllers.values) {
      controller.close();
    }
    _allTicksController.close();
  }
}
