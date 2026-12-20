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
  invalidAmount,
}

typedef Validator = ValidationError? Function(String? value);

/// Règles de mot de passe exposées séparément pour la liste de critères visuelle.
abstract final class PasswordRules {
  static bool hasMinLength(String v) => v.length >= AppLimits.passwordMinLength;

  static bool hasUpperAndDigit(String v) =>
      RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[0-9]').hasMatch(v);
}

/// Validateurs réutilisables (aucune dépendance UI). Le backend revalide toujours.
abstract final class Validators {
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

  /// Montant positif ou nul, séparateur « . » ou « , ».
  static ValidationError? amount(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return null;
    final double? parsed = double.tryParse(v.replaceAll(',', '.'));
    return (parsed == null || parsed < 0) ? ValidationError.invalidAmount : null;
  }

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
        ValidationError.passwordTooShort =>
          l10n.validationPasswordTooShort(AppLimits.passwordMinLength),
        ValidationError.passwordWeak => l10n.validationPasswordWeak,
        ValidationError.passwordMismatch => l10n.validationPasswordMismatch,
        ValidationError.invalidCode => l10n.validationCodeInvalid,
        ValidationError.invalidAmount => l10n.validationAmountInvalid,
      };
}
