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
    expect(
      AppFormatters.money(const Money(minorUnits: 9840, currency: 'XOF'), 'en'),
      '9,840\u00A0F CFA',
    );
  });

  test('place la devise devant ou derrière selon la devise et la langue', () {
    String format(int minor, String currency, String locale) =>
        AppFormatters.money(
          Money(minorUnits: minor, currency: currency),
          locale,
        ).replaceAll(RegExp(r'\s'), ' ');
    // Francs, dirham et dinars : toujours derrière.
    expect(format(150000, 'XOF', 'fr'), '150 000 F CFA');
    expect(format(150000, 'XOF', 'en'), '150,000 F CFA');
    expect(format(-150000, 'XAF', 'en'), '-150,000 F CFA');
    expect(format(150000, 'GNF', 'en'), '150,000 FG');
    expect(format(1250, 'MAD', 'en'), '12.50 dh');
    // Euro, dollar, livre : la langue décide.
    expect(format(1500, 'EUR', 'fr'), '15,00 €');
    expect(format(1500, 'EUR', 'en'), '€15.00');
    expect(format(-1500, 'EUR', 'en'), '-€15.00');
    expect(format(1500, 'USD', 'fr'), '15,00 \$');
    expect(format(1500, 'USD', 'en'), '\$15.00');
    expect(format(1500, 'CHF', 'en'), 'CHF 15.00');
  });

  test('francs CFA sans décimales, euros avec leur symbole', () {
    String format(int minor, String currency) => AppFormatters.money(
      Money(minorUnits: minor, currency: currency),
      'fr',
    ).replaceAll(RegExp(r'\s'), ' ');
    expect(format(9840, 'XOF'), '9 840 F CFA');
    expect(format(1500, 'EUR'), '15,00 €');
    expect(Money.parse('15.00', 'EUR').minorUnits, 1500);
    expect(Money.parse('9840', 'XOF').minorUnits, 9840);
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
