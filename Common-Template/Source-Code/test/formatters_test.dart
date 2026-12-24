import 'package:agrismart/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupees', () {
    test('formats small amounts', () {
      expect(formatRupees(0), '₹0');
      expect(formatRupees(800), '₹800');
    });

    test('adds thousands separators', () {
      expect(formatRupees(1800), '₹1,800');
      expect(formatRupees(5200), '₹5,200');
      expect(formatRupees(1234567), '₹1,234,567');
    });

    test('formats negative amounts with a leading minus', () {
      expect(formatRupees(-1400), '−₹1,400');
    });
  });

  group('formatSignedRupees', () {
    test('uses plus for income', () {
      expect(formatSignedRupees(5200, positive: true), '+₹5,200');
    });

    test('uses minus for expenses', () {
      expect(formatSignedRupees(1800, positive: false), '−₹1,800');
    });
  });
}
