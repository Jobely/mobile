import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Jobely'**
  String get appName;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// No description provided for @commonShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get commonHidePassword;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment'**
  String get stateEmptyTitle;

  /// No description provided for @stateErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de terminer l\'opération. Veuillez réessayer.'**
  String get stateErrorGeneric;

  /// No description provided for @pendingFeatureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get pendingFeatureTitle;

  /// No description provided for @pendingFeatureMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran sera disponible dans une prochaine version.'**
  String get pendingFeatureMessage;

  /// No description provided for @failureNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau et réessayez.'**
  String get failureNetwork;

  /// No description provided for @failureInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail ou mot de passe incorrect.'**
  String get failureInvalidCredentials;

  /// No description provided for @failureInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide ou expiré.'**
  String get failureInvalidCode;

  /// No description provided for @failureRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get failureRateLimited;

  /// No description provided for @failureNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Ce service n\'est pas encore disponible.'**
  String get failureNotConfigured;

  /// No description provided for @validationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get validationRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une adresse e-mail valide.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un numéro de téléphone valide.'**
  String get validationPhoneInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins {min} caractères.'**
  String validationPasswordTooShort(int min);

  /// No description provided for @validationPasswordWeak.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez au moins une majuscule et un chiffre.'**
  String get validationPasswordWeak;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get validationPasswordMismatch;

  /// No description provided for @validationCodeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez les 6 chiffres du code.'**
  String get validationCodeInvalid;

  /// No description provided for @validationAmountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un montant valide.'**
  String get validationAmountInvalid;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez votre équipe, simplement.'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Heures, congés et paie au même endroit, en toute confidentialité.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeCardHoursLabel.
  ///
  /// In fr, this message translates to:
  /// **'Heures confirmées'**
  String get welcomeCardHoursLabel;

  /// No description provided for @welcomeCardHoursValue.
  ///
  /// In fr, this message translates to:
  /// **'32 h cette semaine'**
  String get welcomeCardHoursValue;

  /// No description provided for @welcomeCardLeaveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Congé approuvé'**
  String get welcomeCardLeaveLabel;

  /// No description provided for @welcomeCardLeaveValue.
  ///
  /// In fr, this message translates to:
  /// **'4 – 8 janvier'**
  String get welcomeCardLeaveValue;

  /// No description provided for @welcomeCardPayrollLabel.
  ///
  /// In fr, this message translates to:
  /// **'Paie prête'**
  String get welcomeCardPayrollLabel;

  /// No description provided for @welcomeCardPayrollValue.
  ///
  /// In fr, this message translates to:
  /// **'Décembre 2026'**
  String get welcomeCardPayrollValue;

  /// No description provided for @authLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour parmi nous'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à l\'espace de votre entreprise.'**
  String get authLoginSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail professionnelle'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPasswordLabel;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgotPasswordLink;

  /// No description provided for @authLoginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authLoginButton;

  /// No description provided for @authTwoFactorNotice.
  ///
  /// In fr, this message translates to:
  /// **'Une vérification en deux étapes peut être demandée pour les accès sensibles.'**
  String get authTwoFactorNotice;

  /// No description provided for @authNewCompanyPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle entreprise ?'**
  String get authNewCompanyPrompt;

  /// No description provided for @authCreateCompanyLink.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon espace'**
  String get authCreateCompanyLink;

  /// No description provided for @authForgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get authForgotTitle;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre e-mail professionnel. Nous vous enverrons un code pour réinitialiser votre mot de passe.'**
  String get authForgotSubtitle;

  /// No description provided for @authSendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get authSendCode;

  /// No description provided for @authVerifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez vos e-mails'**
  String get authVerifyTitle;

  /// No description provided for @authVerifySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un code à 6 chiffres a été envoyé à {email}.'**
  String authVerifySubtitle(String email);

  /// No description provided for @authOtpDigitLabel.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre {position}'**
  String authOtpDigitLabel(int position);

  /// No description provided for @authResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {time}'**
  String authResendIn(String time);

  /// No description provided for @authResendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get authResendCode;

  /// No description provided for @authVerifyButton.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get authVerifyButton;

  /// No description provided for @authResetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get authResetTitle;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get authNewPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authRuleMinLength.
  ///
  /// In fr, this message translates to:
  /// **'{min} caractères minimum'**
  String authRuleMinLength(int min);

  /// No description provided for @authRuleUpperAndDigit.
  ///
  /// In fr, this message translates to:
  /// **'Une majuscule et un chiffre'**
  String get authRuleUpperAndDigit;

  /// No description provided for @authResetButton.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get authResetButton;

  /// No description provided for @authUpdatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe mis à jour'**
  String get authUpdatedTitle;

  /// No description provided for @authUpdatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos autres sessions ont été déconnectées pour votre sécurité.'**
  String get authUpdatedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
