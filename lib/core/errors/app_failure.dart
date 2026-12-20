import 'package:jobely/app/localization/generated/app_localizations.dart';

enum AppFailureType {
  network,
  invalidCredentials,
  invalidCode,
  rateLimited,
  notConfigured,
  unknown,
}

/// Échec métier ou technique, sans aucun détail interne exposable à l'utilisateur.
class AppFailure implements Exception {
  const AppFailure(this.type);

  final AppFailureType type;

  String message(AppLocalizations l10n) => switch (type) {
        AppFailureType.network => l10n.failureNetwork,
        AppFailureType.invalidCredentials => l10n.failureInvalidCredentials,
        AppFailureType.invalidCode => l10n.failureInvalidCode,
        AppFailureType.rateLimited => l10n.failureRateLimited,
        AppFailureType.notConfigured => l10n.failureNotConfigured,
        AppFailureType.unknown => l10n.stateErrorGeneric,
      };
}

/// Message affichable pour n'importe quelle erreur (jamais de trace technique).
String errorMessage(Object error, AppLocalizations l10n) =>
    error is AppFailure ? error.message(l10n) : l10n.stateErrorGeneric;
