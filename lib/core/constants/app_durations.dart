abstract final class AppDurations {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration floatingCard = Duration(seconds: 4);
  static const Duration otpResendDelay = Duration(seconds: 30);

  /// Un code vaut 15 minutes sur le serveur ; on garde le temps de le saisir.
  static const Duration emailCodeReuse = Duration(minutes: 10);
  static const Duration networkTimeout = Duration(seconds: 30);
}
