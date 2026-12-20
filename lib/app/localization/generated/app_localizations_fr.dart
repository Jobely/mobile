// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Jobely';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonShowPassword => 'Afficher le mot de passe';

  @override
  String get commonHidePassword => 'Masquer le mot de passe';

  @override
  String get stateEmptyTitle => 'Rien à afficher pour le moment';

  @override
  String get stateErrorTitle => 'Une erreur est survenue';

  @override
  String get stateErrorGeneric =>
      'Impossible de terminer l\'opération. Veuillez réessayer.';

  @override
  String get pendingFeatureTitle => 'Bientôt disponible';

  @override
  String get pendingFeatureMessage =>
      'Cet écran sera disponible dans une prochaine version.';

  @override
  String get failureNetwork =>
      'Connexion impossible. Vérifiez votre réseau et réessayez.';

  @override
  String get failureInvalidCredentials =>
      'Adresse e-mail ou mot de passe incorrect.';

  @override
  String get failureInvalidCode => 'Code invalide ou expiré.';

  @override
  String get failureRateLimited =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get failureNotConfigured => 'Ce service n\'est pas encore disponible.';

  @override
  String get validationRequired => 'Ce champ est obligatoire.';

  @override
  String get validationEmailInvalid => 'Saisissez une adresse e-mail valide.';

  @override
  String get validationPhoneInvalid =>
      'Saisissez un numéro de téléphone valide.';

  @override
  String validationPasswordTooShort(int min) {
    return 'Le mot de passe doit contenir au moins $min caractères.';
  }

  @override
  String get validationPasswordWeak =>
      'Utilisez au moins une majuscule et un chiffre.';

  @override
  String get validationPasswordMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get validationCodeInvalid => 'Saisissez les 6 chiffres du code.';

  @override
  String get validationAmountInvalid => 'Saisissez un montant valide.';

  @override
  String get welcomeTitle => 'Gérez votre équipe, simplement.';

  @override
  String get welcomeSubtitle =>
      'Heures, congés et paie au même endroit, en toute confidentialité.';

  @override
  String get welcomeStart => 'Commencer';

  @override
  String get welcomeHaveAccount => 'J\'ai déjà un compte';

  @override
  String get welcomeCardHoursLabel => 'Heures confirmées';

  @override
  String get welcomeCardHoursValue => '32 h cette semaine';

  @override
  String get welcomeCardLeaveLabel => 'Congé approuvé';

  @override
  String get welcomeCardLeaveValue => '4 – 8 janvier';

  @override
  String get welcomeCardPayrollLabel => 'Paie prête';

  @override
  String get welcomeCardPayrollValue => 'Décembre 2026';

  @override
  String get authLoginTitle => 'Bon retour parmi nous';

  @override
  String get authLoginSubtitle =>
      'Connectez-vous à l\'espace de votre entreprise.';

  @override
  String get authEmailLabel => 'Adresse e-mail professionnelle';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get authLoginButton => 'Se connecter';

  @override
  String get authTwoFactorNotice =>
      'Une vérification en deux étapes peut être demandée pour les accès sensibles.';

  @override
  String get authNewCompanyPrompt => 'Nouvelle entreprise ?';

  @override
  String get authCreateCompanyLink => 'Créer mon espace';

  @override
  String get authForgotTitle => 'Mot de passe oublié';

  @override
  String get authForgotSubtitle =>
      'Saisissez votre e-mail professionnel. Nous vous enverrons un code pour réinitialiser votre mot de passe.';

  @override
  String get authSendCode => 'Envoyer le code';

  @override
  String get authVerifyTitle => 'Vérifiez vos e-mails';

  @override
  String authVerifySubtitle(String email) {
    return 'Un code à 6 chiffres a été envoyé à $email.';
  }

  @override
  String authOtpDigitLabel(int position) {
    return 'Chiffre $position';
  }

  @override
  String authResendIn(String time) {
    return 'Renvoyer le code dans $time';
  }

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String get authVerifyButton => 'Vérifier';

  @override
  String get authResetTitle => 'Nouveau mot de passe';

  @override
  String get authNewPasswordLabel => 'Nouveau mot de passe';

  @override
  String get authConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String authRuleMinLength(int min) {
    return '$min caractères minimum';
  }

  @override
  String get authRuleUpperAndDigit => 'Une majuscule et un chiffre';

  @override
  String get authResetButton => 'Mettre à jour';

  @override
  String get authUpdatedTitle => 'Mot de passe mis à jour';

  @override
  String get authUpdatedMessage =>
      'Vos autres sessions ont été déconnectées pour votre sécurité.';
}
