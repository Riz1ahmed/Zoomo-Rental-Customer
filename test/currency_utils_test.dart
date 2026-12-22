import 'package:ebike_customer/core/utils/currency_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds one euro symbol and preserves the stored amount', () {
    expect(euroAmountLabel('150'), '€150');
    expect(euroAmountLabel('150.50'), '€150.50');
    expect(euroAmountLabel('150,50'), '€150,50');
    expect(euroAmountLabel('€150'), '€150');
    expect(euroAmountLabel('150 €'), '€150');
    expect(euroAmountLabel(' EUR 150 '), '€150');
    expect(euroAmountLabel(''), isNull);
  });
}
