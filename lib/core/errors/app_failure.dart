import 'package:jobely/app/localization/generated/app_localizations.dart';

enum AppFailureType {
  network,
  invalidCredentials,
  invalidCode,
  rateLimited,
  notConfigured,
  planLimitReached,
  forbidden,
  stepUpRequired,
  paymentDeclined,
  unknown,
}

/// Échec métier ou technique, sans aucun détail interne exposable à l'utilisateur.
class AppFailure implements Exception {
  const AppFailure(this.type, {this.permission});

  final AppFailureType type;

  /// Permission manquante (type `forbidden`), affichée sur l'écran d'accès refusé.
  final String? permission;

  String message(AppLocalizations l10n) => switch (type) {
    AppFailureType.network => l10n.failureNetwork,
    AppFailureType.invalidCredentials => l10n.failureInvalidCredentials,
    AppFailureType.invalidCode => l10n.failureInvalidCode,
    AppFailureType.rateLimited => l10n.failureRateLimited,
    AppFailureType.notConfigured => l10n.failureNotConfigured,
    AppFailureType.planLimitReached => l10n.failurePlanLimitReached,
    AppFailureType.forbidden => l10n.failureForbidden,
    AppFailureType.stepUpRequired => l10n.failureStepUpRequired,
    AppFailureType.paymentDeclined => l10n.failurePaymentDeclined,
    AppFailureType.unknown => l10n.stateErrorGeneric,
  };
}

/// Message affichable pour n'importe quelle erreur (jamais de trace technique).
String errorMessage(Object error, AppLocalizations l10n) =>
    error is AppFailure ? error.message(l10n) : l10n.stateErrorGeneric;

/// Échec explicite des dépôts non encore reliés à l'API : jamais de faux succès.
Future<T> notConfigured<T>() =>
    Future<T>.error(const AppFailure(AppFailureType.notConfigured));
