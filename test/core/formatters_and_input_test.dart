import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/input_formatters.dart';

void main() {
  test('formate un montant en unités mineures', () {
    expect(
      AppFormatters.money(const Money(minorUnits: 1990, currency: 'EUR'), 'en'),
      contains('19.90'),
    );
  });

  test('groupe les chiffres de la carte par 4', () {
    const CardNumberFormatter f = CardNumberFormatter();
    final TextEditingValue out = f.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '4242424242424242'),
    );
    expect(out.text, '4242 4242 4242 4242');
  });

  test("insère le « / » de la date d'expiration", () {
    const CardExpiryFormatter f = CardExpiryFormatter();
    final TextEditingValue out = f.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '1228'),
    );
    expect(out.text, '12/28');
  });
}
