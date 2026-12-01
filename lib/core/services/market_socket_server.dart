import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/features/market/domain/models/stock_quote.dart';

/// In-app loopback WebSocket server that simulates an exchange market feed.
/// Emits JSON tick frames at dynamic, randomized intervals rather than a
/// fixed static timer, mirroring real-world order-book arrival patterns.
class MarketSocketServer {
  MarketSocketServer({
    required Map<String, StockQuote> initialQuotes,
    int baseIntervalMs = 1500,
    Random? random,
  }) : _quotes = Map<String, StockQuote>.from(initialQuotes),
       _random = random ?? Random() {
    _baseIntervalMs = baseIntervalMs;
  }

  final Map<String, StockQuote> _quotes;
  final Random _random;
  late int _baseIntervalMs;

  HttpServer? _httpServer;
  final Set<WebSocket> _clients = {};
  final StreamController<String> _fallbackController =
      StreamController<String>.broadcast();

  Timer? _nextTickTimer;
  bool _running = false;
  bool _disposed = false;

  Uri? _wsUri;
  Uri? get wsUri => _wsUri;
  bool get isRunning => _running;
  int get baseIntervalMs => _baseIntervalMs;
  Stream<String> get fallbackStream => _fallbackController.stream;

  /// Binds the local loopback WebSocket server on an ephemeral port.
  Future<Uri?> startServer() async {
    if (_disposed) return null;
    if (_httpServer != null) return _wsUri;

    try {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _httpServer = server;
      _wsUri = Uri.parse('ws://127.0.0.1:${server.port}/ws/quotes');

      server.listen((HttpRequest request) async {
        if (request.uri.path == '/ws/quotes' &&
            WebSocketTransformer.isUpgradeRequest(request)) {
          final socket = await WebSocketTransformer.upgrade(request);
          _clients.add(socket);
          socket.listen(
            (_) {},
            onDone: () => _clients.remove(socket),
            onError: (_) => _clients.remove(socket),
            cancelOnError: true,
          );
        } else {
          request.response
            ..statusCode = HttpStatus.notFound
            ..close();
        }
      });

      return _wsUri;
    } catch (_) {
      // Graceful fallback to in-memory broadcast stream if socket bind fails.
      return null;
    }
  }

  void startStreaming() {
    if (_disposed || _running) return;
    _running = true;
    _scheduleNextDynamicTick();
  }

  void stopStreaming() {
    _running = false;
    _nextTickTimer?.cancel();
    _nextTickTimer = null;
  }

  void setBaseInterval(int intervalMs) {
    _baseIntervalMs = intervalMs;
    if (_running) {
      _nextTickTimer?.cancel();
      _scheduleNextDynamicTick();
    }
  }

  /// Schedules the next socket push using a randomized dynamic delay
  /// (between 45% and 155% of [_baseIntervalMs]) instead of a static timer.
  void _scheduleNextDynamicTick() {
    if (_disposed || !_running) return;

    final minMs = (_baseIntervalMs * 0.45).round().clamp(60, 4000);
    final maxMs = (_baseIntervalMs * 1.55).round().clamp(minMs + 40, 5000);
    final dynamicDelayMs = minMs + _random.nextInt(maxMs - minMs + 1);

    _nextTickTimer = Timer(Duration(milliseconds: dynamicDelayMs), () {
      if (_disposed || !_running) return;
      _emitRandomMarketBatch();
      _scheduleNextDynamicTick();
    });
  }

  /// Picks 1 to 3 stocks organically and pushes their updated quote frames
  /// over all connected WebSocket clients.
  void _emitRandomMarketBatch() {
    final symbols = StockConstants.stocks.map((s) => s.symbol).toList();
    if (symbols.isEmpty) return;

    final batchCount = 1 + _random.nextInt(min(3, symbols.length));
    symbols.shuffle(_random);

    final now = DateTime.now();
    for (var i = 0; i < batchCount; i++) {
      final updated = computeNextQuote(symbols[i], now);
      if (updated != null) {
        _broadcastQuote(updated);
      }
    }
  }

  /// Computes and stores the next realistic 0.05 INR tick for [symbol].
  StockQuote? computeNextQuote(String symbol, DateTime timestamp) {
    final current = _quotes[symbol];
    if (current == null) return null;

    final prevCloseDouble = current.previousClose.toDouble();
    final ltpDouble = current.ltp.toDouble();

    final deviationRatio = (ltpDouble - prevCloseDouble) / prevCloseDouble;
    final drift = -deviationRatio * 0.08;

    final randomStep = (_random.nextDouble() * 2 - 1) * 0.0028;
    final rawNewPrice = ltpDouble * (1 + drift + randomStep);

    final minBound = prevCloseDouble * 0.92;
    final maxBound = prevCloseDouble * 1.08;
    final clamped = rawNewPrice.clamp(minBound, maxBound);

    final paiseSteps = (clamped * 20).round();
    final nextLtp = DecimalUtils.round(
      Decimal.fromInt(paiseSteps) * Decimal.parse('0.05'),
    );

    if (nextLtp == current.ltp) return null;

    final nextHigh = nextLtp > current.dayHigh ? nextLtp : current.dayHigh;
    final nextLow = nextLtp < current.dayLow ? nextLtp : current.dayLow;

    final updated = current.copyWith(
      ltp: nextLtp,
      previousTickPrice: current.ltp,
      dayHigh: nextHigh,
      dayLow: nextLow,
      updatedAt: timestamp,
    );
    _quotes[symbol] = updated;
    return updated;
  }

  void _broadcastQuote(StockQuote quote) {
    final payload = jsonEncode({
      'symbol': quote.symbol,
      'ltp': quote.ltp.toString(),
      'previousTickPrice': quote.previousTickPrice.toString(),
      'dayHigh': quote.dayHigh.toString(),
      'dayLow': quote.dayLow.toString(),
      'updatedAt': quote.updatedAt.toIso8601String(),
    });

    if (_clients.isNotEmpty) {
      for (final client in List<WebSocket>.from(_clients)) {
        if (client.readyState == WebSocket.open) {
          client.add(payload);
        } else {
          _clients.remove(client);
        }
      }
    } else if (!_fallbackController.isClosed) {
      _fallbackController.add(payload);
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    stopStreaming();
    for (final client in List<WebSocket>.from(_clients)) {
      await client.close();
    }
    _clients.clear();
    await _httpServer?.close(force: true);
    _httpServer = null;
    await _fallbackController.close();
  }
}
