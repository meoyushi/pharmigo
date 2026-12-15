import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/config.dart';
import 'package:app/shared/models/models.dart';
import 'package:app/shared/money.dart';
import 'package:app/shared/widgets/status_chip.dart';

void main() {
  test('demo mode is on for debug runs and tests', () {
    // Release builds default to false; see Config.demoMode.
    expect(Config.demoMode, isTrue);
  });

  group('formatPaise', () {
    test('uses Indian digit grouping', () {
      expect(formatPaise(68450), '₹684.50');
      expect(formatPaise(125000), '₹1,250.00');
      expect(formatPaise(12345678), '₹1,23,456.78');
      expect(formatPaise(5), '₹0.05');
    });
  });

  group('parseRupeesToPaise', () {
    test('accepts whole rupees and up to two decimals', () {
      expect(parseRupeesToPaise('45'), 4500);
      expect(parseRupeesToPaise('45.5'), 4550);
      expect(parseRupeesToPaise(' 45.50 '), 4550);
    });
    test('rejects anything else', () {
      expect(parseRupeesToPaise(''), isNull);
      expect(parseRupeesToPaise('45.555'), isNull);
      expect(parseRupeesToPaise('abc'), isNull);
      expect(parseRupeesToPaise('-5'), isNull);
    });
  });

  test('order statuses round-trip through API values', () {
    for (final status in OrderStatus.values) {
      expect(OrderStatusText.fromApi(status.apiValue), status);
    }
    expect(OrderStatus.outForDelivery.apiValue, 'out_for_delivery');
    expect(OrderStatus.awaitingQuotes.apiValue, 'awaiting_quotes');
  });
}
