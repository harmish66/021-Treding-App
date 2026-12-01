import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/core/utils/validators.dart';

void main() {
  group('DecimalUtils financial precision', () {
    test('avoids floating-point precision errors in orderValue', () {
      // Classic IEEE 754 trap: 0.1 * 3 = 0.30000000000000004
      final price = Decimal.parse('0.10');
      expect(
        DecimalUtils.orderValue(quantity: 3, price: price),
        Decimal.parse('0.30'),
      );

      // Realistic NSE price: 2945.55 * 7 = 20618.85
      expect(
        DecimalUtils.orderValue(
          quantity: 7,
          price: Decimal.parse('2945.55'),
        ),
        Decimal.parse('20618.85'),
      );
    });

    test('computes quantity-weighted average price accurately', () {
      // Buy 10 @ 100.00, then Buy 20 @ 130.00 -> (1000 + 2600) / 30 = 120.00
      final avg = DecimalUtils.weightedAveragePrice(
        existingQty: 10,
        existingAvgPrice: Decimal.parse('100.00'),
        buyQty: 20,
        buyPrice: Decimal.parse('130.00'),
      );
      expect(avg, Decimal.parse('120.00'));

      // Non-terminating division: (10*100 + 5*101) / 15 = 1505 / 15 = 100.33
      final roundedAvg = DecimalUtils.weightedAveragePrice(
        existingQty: 10,
        existingAvgPrice: Decimal.parse('100.00'),
        buyQty: 5,
        buyPrice: Decimal.parse('101.00'),
      );
      expect(roundedAvg, Decimal.parse('100.33'));
    });

    test('computes percentage change safely including zero base', () {
      expect(
        DecimalUtils.percentageChange(
          current: Decimal.parse('110.00'),
          base: Decimal.parse('100.00'),
        ),
        Decimal.parse('10.00'),
      );
      expect(
        DecimalUtils.percentageChange(
          current: Decimal.parse('95.00'),
          base: Decimal.parse('100.00'),
        ),
        Decimal.parse('-5.00'),
      );
      expect(
        DecimalUtils.percentageChange(
          current: Decimal.parse('100.00'),
          base: Decimal.zero,
        ),
        Decimal.zero,
      );
    });
  });

  group('Validators', () {
    test('rejects zero, negative, fractional, and non-numeric quantities', () {
      expect(Validators.validateQuantity(''), isNotNull);
      expect(Validators.validateQuantity('0'), isNotNull);
      expect(Validators.validateQuantity('-5'), isNotNull);
      expect(Validators.validateQuantity('1.5'), isNotNull);
      expect(Validators.validateQuantity('abc'), isNotNull);
      expect(Validators.validateQuantity('10'), isNull);
    });
  });
}
