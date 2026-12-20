/// Limites de saisie côté client (UX uniquement : le backend reste l'autorité).
abstract final class AppLimits {
  static const int passwordMinLength = 12;
  static const int emailMaxLength = 254;
  static const int phoneMinDigits = 7;
  static const int phoneMaxDigits = 15;
  static const int otpLength = 6;
}
