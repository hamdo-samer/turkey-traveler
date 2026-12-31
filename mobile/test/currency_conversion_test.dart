import 'package:flutter_test/flutter_test.dart';
import 'package:turkey_traveler_app/features/currency/domain/currency_conversion.dart';

void main() {
  test('converts TRY to the selected currency', () {
    expect(convertFromTry(3300, 33), 100);
  });
  test('rejects a zero exchange rate', () {
    expect(() => convertFromTry(10, 0), throwsArgumentError);
  });
}
