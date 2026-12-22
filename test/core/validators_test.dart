import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/utils/validators.dart';

void main() {
  group('Validators.required', () {
    test('rejette vide et espaces', () {
      expect(Validators.required(null), ValidationError.required);
      expect(Validators.required('  '), ValidationError.required);
      expect(Validators.required('a'), isNull);
    });
  });

  group('Validators.email', () {
    test('accepte une adresse valide et le vide', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email(''), isNull);
    });
    test('rejette une adresse invalide', () {
      expect(Validators.email('abc'), ValidationError.invalidEmail);
      expect(Validators.email('a@b'), ValidationError.invalidEmail);
    });
  });

  group('Validators.phone', () {
    test('valide les formats courants', () {
      expect(Validators.phone('+49 30 1234567'), isNull);
      expect(Validators.phone('12'), ValidationError.invalidPhone);
      expect(Validators.phone('abc'), ValidationError.invalidPhone);
    });
  });

  group('Validators.password', () {
    test('longueur minimale de 12 caractères', () {
      expect(Validators.password('Abc1'), ValidationError.passwordTooShort);
      expect(
        Validators.password('Abcdefghij1'),
        ValidationError.passwordTooShort,
      );
    });
    test('exige une majuscule et un chiffre', () {
      expect(
        Validators.password('abcdefghijkl1'),
        ValidationError.passwordWeak,
      );
      expect(Validators.password('Abcdefghijkl'), ValidationError.passwordWeak);
      expect(Validators.password('Abcdefghijk1'), isNull);
    });
  });

  group('PasswordRules', () {
    test('évalue chaque critère séparément', () {
      expect(PasswordRules.hasMinLength('a' * 12), isTrue);
      expect(PasswordRules.hasMinLength('a' * 11), isFalse);
      expect(PasswordRules.hasUpperAndDigit('Abc1'), isTrue);
      expect(PasswordRules.hasUpperAndDigit('abc1'), isFalse);
    });
  });

  group('Validators.sameAs', () {
    test('compare à la valeur courante', () {
      String other = 'x';
      final Validator v = Validators.sameAs(() => other);
      expect(v('x'), isNull);
      expect(v('y'), ValidationError.passwordMismatch);
      other = 'y';
      expect(v('y'), isNull);
    });
  });

  group('Validators.otpCode', () {
    test('6 chiffres exactement', () {
      expect(Validators.otpCode('123456'), isNull);
      expect(Validators.otpCode('12345'), ValidationError.invalidCode);
      expect(Validators.otpCode('12a456'), ValidationError.invalidCode);
    });
  });

  group('Validators.amount', () {
    test('accepte virgule et point, rejette négatif', () {
      expect(Validators.amount('12,50'), isNull);
      expect(Validators.amount('12.5'), isNull);
      expect(Validators.amount('-1'), ValidationError.invalidAmount);
      expect(Validators.amount('x'), ValidationError.invalidAmount);
    });
  });

  test('compose retourne la première erreur', () {
    final Validator v = Validators.compose(<Validator>[
      Validators.required,
      Validators.email,
    ]);
    expect(v(''), ValidationError.required);
    expect(v('x'), ValidationError.invalidEmail);
    expect(v('a@b.co'), isNull);
  });

  group('Validators.cardNumber', () {
    test('contrôle la longueur et la clé de Luhn', () {
      expect(Validators.cardNumber('4242 4242 4242 4242'), isNull);
      expect(
        Validators.cardNumber('4242 4242 4242 4243'),
        ValidationError.invalidCardNumber,
      );
      expect(Validators.cardNumber('1234'), ValidationError.invalidCardNumber);
    });
  });

  group('Validators.cardExpiryAt', () {
    final DateTime now = DateTime(2026, 12, 21);
    test('refuse les dates dépassées ou mal formées', () {
      expect(
        Validators.cardExpiryAt('11/26', now),
        ValidationError.invalidCardExpiry,
      );
      expect(Validators.cardExpiryAt('12/26', now), isNull);
      expect(Validators.cardExpiryAt('01/28', now), isNull);
      expect(
        Validators.cardExpiryAt('13/28', now),
        ValidationError.invalidCardExpiry,
      );
      expect(
        Validators.cardExpiryAt('1228', now),
        ValidationError.invalidCardExpiry,
      );
    });
  });

  group('Validators.cardSecurityCode', () {
    test('3 ou 4 chiffres', () {
      expect(Validators.cardSecurityCode('123'), isNull);
      expect(Validators.cardSecurityCode('1234'), isNull);
      expect(
        Validators.cardSecurityCode('12'),
        ValidationError.invalidSecurityCode,
      );
    });
  });
}
