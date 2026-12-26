import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/core/constants/app_limits.dart';

/// Erreurs de validation indépendantes de la langue.
enum ValidationError {
  required,
  invalidEmail,
  invalidPhone,
  passwordTooShort,
  passwordWeak,
  passwordMismatch,
  invalidCode,
  invalidSecondFactor,
  invalidAmount,
  invalidDays,
  invalidPercent,
  invalidName,
  invalidCardNumber,
  invalidCardExpiry,
  invalidSecurityCode,
  unchanged,
}

typedef Validator = ValidationError? Function(String? value);

/// Règles de mot de passe exposées séparément pour la liste de critères visuelle.
abstract final class PasswordRules {
  static bool hasMinLength(String v) => v.length >= AppLimits.passwordMinLength;

  static bool hasUpperAndDigit(String v) =>
      RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[0-9]').hasMatch(v);
}

/// Jours saisis, au centième au plus ; `null` si vide, hors limites ou nul
/// (sauf [allowZero]).
double? parseDays(
  String? value, {
  required double max,
  bool allowZero = false,
}) {
  final String v = (value ?? '').trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(v)) return null;
  final double days = double.parse(v);
  return (days > 0 || allowZero) && days <= max ? days : null;
}

/// Montant positif saisi librement (« 150 000 », « 12,50 »), rendu sous la forme
/// attendue par l'API ; `null` s'il est vide, ambigu ou nul (sauf [allowZero]).
String? parseAmount(
  String? value, {
  required int decimals,
  bool allowZero = false,
}) {
  final String v = (value ?? '')
      .replaceAll(RegExp(r'\s'), '') // espaces insécables compris
      .replaceAll(',', '.');
  final RegExp shape = decimals == 0
      ? RegExp(r'^\d{1,10}$')
      : RegExp('^\\d{1,10}(\\.\\d{1,$decimals})?\$');
  return shape.hasMatch(v) && (allowZero || double.parse(v) > 0) ? v : null;
}

/// Pourcentage de 0 (exclu) à 100, au millième au plus, rendu sous la forme
/// attendue par l'API ; `null` s'il est vide ou refusé.
String? parsePercent(String? value) {
  final String v = (value ?? '').trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,3})?$').hasMatch(v)) return null;
  final double n = double.parse(v);
  return n > 0 && n <= 100 ? v : null;
}

/// Validateurs réutilisables (aucune dépendance UI). Le backend revalide toujours.
abstract final class Validators {
  /// 6 chiffres, ou code de secours « ABCDE-FGHIJ » (tiret facultatif).
  static ValidationError? secondFactor(String? value) =>
      RegExp(r'^(\d{6}|[A-Za-z2-7]{5}[- ]?[A-Za-z2-7]{5})$')
          .hasMatch((value ?? '').trim())
      ? null
      : ValidationError.invalidSecondFactor;

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static ValidationError? required(String? value) =>
      (value == null || value.trim().isEmpty) ? ValidationError.required : null;

  static ValidationError? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    if (v.length > AppLimits.emailMaxLength || !_email.hasMatch(v)) {
      return ValidationError.invalidEmail;
    }
    return null;
  }

  static ValidationError? phone(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9 ().-]+$').hasMatch(v)) {
      return ValidationError.invalidPhone;
    }
    final int digits = v.replaceAll(RegExp(r'\D'), '').length;
    if (digits < AppLimits.phoneMinDigits ||
        digits > AppLimits.phoneMaxDigits) {
      return ValidationError.invalidPhone;
    }
    return null;
  }

  static ValidationError? password(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return null;
    if (!PasswordRules.hasMinLength(v)) return ValidationError.passwordTooShort;
    if (!PasswordRules.hasUpperAndDigit(v)) return ValidationError.passwordWeak;
    return null;
  }

  /// Valide l'égalité avec une autre valeur (confirmation de mot de passe).
  static Validator sameAs(String Function() other) {
    return (String? value) {
      if ((value ?? '').isEmpty) return null;
      return value == other() ? null : ValidationError.passwordMismatch;
    };
  }

  /// Code à usage unique numérique de longueur fixe.
  static ValidationError? otpCode(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return null;
    return RegExp('^[0-9]{${AppLimits.otpLength}}\$').hasMatch(v)
        ? null
        : ValidationError.invalidCode;
  }

  /// Numéro de carte : 13 à 19 chiffres (espaces tolérés) et clé de Luhn.
  static ValidationError? cardNumber(String? value) {
    final String v = (value ?? '').replaceAll(' ', '');
    if (v.isEmpty) return null;
    if (!RegExp(r'^[0-9]{13,19}$').hasMatch(v)) {
      return ValidationError.invalidCardNumber;
    }
    int sum = 0;
    bool doubleIt = false;
    for (int i = v.length - 1; i >= 0; i--) {
      int d = int.parse(v[i]);
      if (doubleIt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0 ? null : ValidationError.invalidCardNumber;
  }

  /// Expiration MM/AA, non dépassée à la date [now].
  static ValidationError? cardExpiryAt(String? value, DateTime now) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    final RegExpMatch? m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(v);
    if (m == null) return ValidationError.invalidCardExpiry;
    final int month = int.parse(m.group(1)!);
    final int year = 2000 + int.parse(m.group(2)!);
    if (month < 1 || month > 12) return ValidationError.invalidCardExpiry;
    final bool expired =
        year < now.year || (year == now.year && month < now.month);
    return expired ? ValidationError.invalidCardExpiry : null;
  }

  static ValidationError? cardExpiry(String? value) =>
      cardExpiryAt(value, DateTime.now());

  static ValidationError? cardSecurityCode(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    return RegExp(r'^[0-9]{3,4}$').hasMatch(v)
        ? null
        : ValidationError.invalidSecurityCode;
  }

  /// Montant positif ou nul, séparateur « . » ou « , ».
  static ValidationError? amount(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    final double? parsed = double.tryParse(v.replaceAll(',', '.'));
    return (parsed == null || parsed < 0)
        ? ValidationError.invalidAmount
        : null;
  }

  /// Montant strictement positif (vide accepté), dans la devise.
  static Validator positiveAmount({required int decimals}) =>
      (String? value) =>
          (value ?? '').trim().isEmpty ||
              parseAmount(value, decimals: decimals) != null
          ? null
          : ValidationError.invalidAmount;

  /// Pourcentage (vide accepté), séparateur « . » ou « , ».
  static ValidationError? percent(String? value) =>
      (value ?? '').trim().isEmpty || parsePercent(value) != null
      ? null
      : ValidationError.invalidPercent;

  static final RegExp _plainName = RegExp(
    r"^[\p{L}\p{N}][\p{L}\p{M}\p{N} .,:'’()/&%+°-]*$",
    unicode: true,
  );

  /// Lettres, chiffres et ponctuation courante (vide accepté).
  static ValidationError? plainName(String? value) {
    final String v = (value ?? '').trim();
    return v.isEmpty || _plainName.hasMatch(v)
        ? null
        : ValidationError.invalidName;
  }

  /// Nombre de jours positif (vide accepté), séparateur « . » ou « , ».
  static Validator days({required double max}) =>
      (String? value) =>
          (value ?? '').trim().isEmpty || parseDays(value, max: max) != null
          ? null
          : ValidationError.invalidDays;

  /// Exécute les validateurs dans l'ordre et retourne la première erreur.
  static Validator compose(List<Validator> validators) {
    return (String? value) {
      for (final Validator validator in validators) {
        final ValidationError? error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}

extension ValidationErrorMessage on ValidationError {
  String message(AppLocalizations l10n) => switch (this) {
    ValidationError.required => l10n.validationRequired,
    ValidationError.invalidEmail => l10n.validationEmailInvalid,
    ValidationError.invalidPhone => l10n.validationPhoneInvalid,
    ValidationError.passwordTooShort => l10n.validationPasswordTooShort(
      AppLimits.passwordMinLength,
    ),
    ValidationError.passwordWeak => l10n.validationPasswordWeak,
    ValidationError.passwordMismatch => l10n.validationPasswordMismatch,
    ValidationError.invalidCode => l10n.validationCodeInvalid,
    ValidationError.invalidSecondFactor => l10n.validationSecondFactor,
    ValidationError.invalidAmount => l10n.validationAmountInvalid,
    ValidationError.invalidDays => l10n.validationDaysInvalid,
    ValidationError.invalidPercent => l10n.validationPercentInvalid,
    ValidationError.invalidName => l10n.validationNameInvalid,
    ValidationError.invalidCardNumber => l10n.validationCardNumberInvalid,
    ValidationError.invalidCardExpiry => l10n.validationCardExpiryInvalid,
    ValidationError.invalidSecurityCode => l10n.validationSecurityCodeInvalid,
    ValidationError.unchanged => l10n.validationUnchanged,
  };
}
