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
  /// **'Code incorrect. Vérifiez les chiffres saisis.'**
  String get failureInvalidCode;

  /// No description provided for @failureCodeExpired.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'est plus valable. Demandez-en un nouveau.'**
  String get failureCodeExpired;

  /// No description provided for @failurePasswordUnchanged.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe différent de l\'actuel.'**
  String get failurePasswordUnchanged;

  /// No description provided for @failureEmailNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez d\'abord votre adresse e-mail, ou partagez un lien.'**
  String get failureEmailNotVerified;

  /// No description provided for @failureEmailAlreadyVerified.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse e-mail est déjà confirmée.'**
  String get failureEmailAlreadyVerified;

  /// No description provided for @failureCodeNotSent.
  ///
  /// In fr, this message translates to:
  /// **'L\'e-mail n\'a pas pu être envoyé. Réessayez dans un instant.'**
  String get failureCodeNotSent;

  /// No description provided for @emailVerifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre adresse e-mail'**
  String get emailVerifyTitle;

  /// No description provided for @emailVerifySent.
  ///
  /// In fr, this message translates to:
  /// **'Un code à 6 chiffres a été envoyé à {email}. Il est valable 15 minutes. Pensez à regarder les courriers indésirables.'**
  String emailVerifySent(String email);

  /// No description provided for @emailVerifyIntro.
  ///
  /// In fr, this message translates to:
  /// **'Un code va être envoyé à {email}.'**
  String emailVerifyIntro(String email);

  /// No description provided for @emailVerifyWrong.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse n\'est pas la bonne ?'**
  String get emailVerifyWrong;

  /// No description provided for @emailVerifiedDone.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail confirmée.'**
  String get emailVerifiedDone;

  /// No description provided for @emailChangeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger l\'adresse'**
  String get emailChangeTitle;

  /// No description provided for @emailChangeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un code sera envoyé à la nouvelle adresse. Elle remplacera l\'ancienne une fois le code saisi.'**
  String get emailChangeMessage;

  /// No description provided for @emailChangePageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'adresse e-mail'**
  String get emailChangePageTitle;

  /// No description provided for @emailChangePageMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse actuelle est {email}. Un code sera envoyé à la nouvelle, qui la remplacera une fois le code saisi. Vous vous connecterez alors avec la nouvelle adresse.'**
  String emailChangePageMessage(String email);

  /// No description provided for @emailNewLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse e-mail'**
  String get emailNewLabel;

  /// No description provided for @emailUnverifiedNotice.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre adresse {email} : c\'est elle qui vous permet de retrouver votre compte si vous oubliez votre mot de passe.'**
  String emailUnverifiedNotice(String email);

  /// No description provided for @emailUnverifiedInvite.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre adresse {email} pour pouvoir envoyer des invitations par e-mail.'**
  String emailUnverifiedInvite(String email);

  /// No description provided for @emailUnverifiedAction.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer mon adresse'**
  String get emailUnverifiedAction;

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
  /// **'Si un compte existe pour {email}, un code à 6 chiffres vient d\'y être envoyé. Il est valable 15 minutes. Pensez à regarder les courriers indésirables.'**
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
  /// **'Pour votre sécurité, tous vos appareils ont été déconnectés.'**
  String get authUpdatedMessage;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @commonLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get commonLater;

  /// No description provided for @stepProgress.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @failurePlanLimitReached.
  ///
  /// In fr, this message translates to:
  /// **'La limite de collaborateurs de votre formule est atteinte.'**
  String get failurePlanLimitReached;

  /// No description provided for @failurePaymentDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a été refusé.'**
  String get failurePaymentDeclined;

  /// No description provided for @validationCardNumberInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte invalide.'**
  String get validationCardNumberInvalid;

  /// No description provided for @validationCardExpiryInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration invalide ou dépassée.'**
  String get validationCardExpiryInvalid;

  /// No description provided for @validationSecurityCodeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Code de sécurité invalide.'**
  String get validationSecurityCodeInvalid;

  /// No description provided for @companyCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créons l\'espace de votre entreprise'**
  String get companyCreateTitle;

  /// No description provided for @companyCreateSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le pays sert à préparer les règles de congés et de paie, et fixe la devise.'**
  String get companyCreateSubtitle;

  /// No description provided for @companyNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'entreprise'**
  String get companyNameLabel;

  /// No description provided for @companyCountryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get companyCountryLabel;

  /// No description provided for @companyCountryHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un pays'**
  String get companyCountryHint;

  /// No description provided for @companyCurrencyNote.
  ///
  /// In fr, this message translates to:
  /// **'Devise : {currency}. Elle servira pour les salaires et ne pourra plus être changée.'**
  String companyCurrencyNote(String currency);

  /// No description provided for @companyTimeZoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Fuseau horaire'**
  String get companyTimeZoneLabel;

  /// No description provided for @companyHeadcountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de collaborateurs'**
  String get companyHeadcountLabel;

  /// No description provided for @companyHeadcountRange.
  ///
  /// In fr, this message translates to:
  /// **'{min} à {max}'**
  String companyHeadcountRange(int min, int max);

  /// No description provided for @companyHeadcountOpen.
  ///
  /// In fr, this message translates to:
  /// **'{min} et plus'**
  String companyHeadcountOpen(int min);

  /// No description provided for @plansTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre formule'**
  String get plansTitle;

  /// No description provided for @plansSubtitleMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Essai gratuit de {days} jours, sans engagement.'**
  String plansSubtitleMonthly(int days);

  /// No description provided for @plansSubtitleAnnual.
  ///
  /// In fr, this message translates to:
  /// **'Facturation annuelle : {percent} % d\'économie.'**
  String plansSubtitleAnnual(int percent);

  /// No description provided for @plansCycleMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Mensuel'**
  String get plansCycleMonthly;

  /// No description provided for @plansCycleAnnual.
  ///
  /// In fr, this message translates to:
  /// **'Annuel'**
  String get plansCycleAnnual;

  /// No description provided for @plansPerMonth.
  ///
  /// In fr, this message translates to:
  /// **'/ mois'**
  String get plansPerMonth;

  /// No description provided for @plansPerYear.
  ///
  /// In fr, this message translates to:
  /// **'/ an'**
  String get plansPerYear;

  /// No description provided for @plansRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandée'**
  String get plansRecommended;

  /// No description provided for @plansCollaboratorLimit.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {limit} collaborateurs'**
  String plansCollaboratorLimit(int limit);

  /// No description provided for @plansEnterprisePrompt.
  ///
  /// In fr, this message translates to:
  /// **'Grande entreprise ?'**
  String get plansEnterprisePrompt;

  /// No description provided for @plansLaterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir votre formule plus tard ?'**
  String get plansLaterTitle;

  /// No description provided for @plansLaterMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre espace entreprise est créé et votre essai gratuit est ouvert ({days, plural, =1{1 jour} other{{days} jours}}). Vous pourrez choisir une formule à tout moment dans les réglages.'**
  String plansLaterMessage(int days);

  /// No description provided for @plansLaterConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec l\'essai'**
  String get plansLaterConfirm;

  /// No description provided for @plansLaterStay.
  ///
  /// In fr, this message translates to:
  /// **'Rester ici'**
  String get plansLaterStay;

  /// No description provided for @plansContactTeam.
  ///
  /// In fr, this message translates to:
  /// **'contacter l\'équipe'**
  String get plansContactTeam;

  /// No description provided for @plansTrialLink.
  ///
  /// In fr, this message translates to:
  /// **'Essayer gratuitement {days} jours · payer plus tard'**
  String plansTrialLink(int days);

  /// No description provided for @trialActivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Essai de {days} jours activé'**
  String trialActivatedTitle(int days);

  /// No description provided for @trialActivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Profitez de Jobely jusqu\'au {date}. Aucun paiement n\'est demandé maintenant. Nous vous prévenons avant la fin de l\'essai.'**
  String trialActivatedMessage(String date);

  /// No description provided for @trialChoosePlan.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une formule payante'**
  String get trialChoosePlan;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In fr, this message translates to:
  /// **'Moyen de paiement'**
  String get paymentMethodTitle;

  /// No description provided for @paymentSummaryPlan.
  ///
  /// In fr, this message translates to:
  /// **'{plan} · {cycle}'**
  String paymentSummaryPlan(String plan, String cycle);

  /// No description provided for @paymentRenewsOn.
  ///
  /// In fr, this message translates to:
  /// **'Renouvellement le {date}'**
  String paymentRenewsOn(String date);

  /// No description provided for @paymentMethodCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte bancaire'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodCardHint.
  ///
  /// In fr, this message translates to:
  /// **'Visa, Mastercard'**
  String get paymentMethodCardHint;

  /// No description provided for @paymentMethodPaypal.
  ///
  /// In fr, this message translates to:
  /// **'PayPal'**
  String get paymentMethodPaypal;

  /// No description provided for @paymentMethodPaypalHint.
  ///
  /// In fr, this message translates to:
  /// **'Compte PayPal'**
  String get paymentMethodPaypalHint;

  /// No description provided for @paymentMethodSepa.
  ///
  /// In fr, this message translates to:
  /// **'Prélèvement SEPA'**
  String get paymentMethodSepa;

  /// No description provided for @paymentMethodSepaHint.
  ///
  /// In fr, this message translates to:
  /// **'Mandat bancaire'**
  String get paymentMethodSepaHint;

  /// No description provided for @paymentMethodMobileMoney.
  ///
  /// In fr, this message translates to:
  /// **'Mobile Money'**
  String get paymentMethodMobileMoney;

  /// No description provided for @paymentMethodMobileMoneyHint.
  ///
  /// In fr, this message translates to:
  /// **'Paiement depuis votre téléphone'**
  String get paymentMethodMobileMoneyHint;

  /// No description provided for @paymentCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement par carte'**
  String get paymentCardTitle;

  /// No description provided for @cardNumberLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte'**
  String get cardNumberLabel;

  /// No description provided for @cardNumberHint.
  ///
  /// In fr, this message translates to:
  /// **'1234 1234 1234 1234'**
  String get cardNumberHint;

  /// No description provided for @cardHolderLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom sur la carte'**
  String get cardHolderLabel;

  /// No description provided for @cardHolderHint.
  ///
  /// In fr, this message translates to:
  /// **'Prénom Nom'**
  String get cardHolderHint;

  /// No description provided for @cardExpiryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Expiration'**
  String get cardExpiryLabel;

  /// No description provided for @cardExpiryHint.
  ///
  /// In fr, this message translates to:
  /// **'MM/AA'**
  String get cardExpiryHint;

  /// No description provided for @cardSecurityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code de sécurité'**
  String get cardSecurityLabel;

  /// No description provided for @cardSecurityHint.
  ///
  /// In fr, this message translates to:
  /// **'CVC'**
  String get cardSecurityHint;

  /// No description provided for @cardSecureNotice.
  ///
  /// In fr, this message translates to:
  /// **'Vos données de carte sont traitées par un prestataire de paiement sécurisé.'**
  String get cardSecureNotice;

  /// No description provided for @paymentPayButton.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String paymentPayButton(String amount);

  /// No description provided for @paymentProcessingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en cours…'**
  String get paymentProcessingTitle;

  /// No description provided for @paymentProcessingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ne fermez pas l\'application. La confirmation de votre banque peut être demandée.'**
  String get paymentProcessingMessage;

  /// No description provided for @subscriptionActivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement activé'**
  String get subscriptionActivatedTitle;

  /// No description provided for @subscriptionActivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement a été confirmé.'**
  String get subscriptionActivatedMessage;

  /// No description provided for @summaryPlan.
  ///
  /// In fr, this message translates to:
  /// **'Formule'**
  String get summaryPlan;

  /// No description provided for @summaryAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get summaryAmount;

  /// No description provided for @summaryNextRenewal.
  ///
  /// In fr, this message translates to:
  /// **'Prochain renouvellement'**
  String get summaryNextRenewal;

  /// No description provided for @subscriptionInviteTeam.
  ///
  /// In fr, this message translates to:
  /// **'Inviter mes collaborateurs'**
  String get subscriptionInviteTeam;

  /// No description provided for @paymentFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a échoué'**
  String get paymentFailedTitle;

  /// No description provided for @paymentFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre moyen de paiement a été refusé. Vérifiez les informations ou essayez un autre moyen.'**
  String get paymentFailedMessage;

  /// No description provided for @paymentChooseOther.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un autre moyen'**
  String get paymentChooseOther;

  /// No description provided for @inviteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Invitez votre équipe'**
  String get inviteTitle;

  /// No description provided for @inviteCapacityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateurs inclus dans la formule'**
  String get inviteCapacityLabel;

  /// No description provided for @inviteCapacityValue.
  ///
  /// In fr, this message translates to:
  /// **'{used} / {limit}'**
  String inviteCapacityValue(int used, int limit);

  /// No description provided for @inviteEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get inviteEmailLabel;

  /// No description provided for @inviteRoleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Rôle initial'**
  String get inviteRoleLabel;

  /// No description provided for @inviteSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer l\'invitation'**
  String get inviteSend;

  /// No description provided for @inviteSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer cette étape · inviter plus tard'**
  String get inviteSkip;

  /// No description provided for @inviteStatusAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get inviteStatusAccepted;

  /// No description provided for @inviteStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée'**
  String get inviteStatusPending;

  /// No description provided for @inviteStatusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get inviteStatusExpired;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get navHours;

  /// No description provided for @navLeave.
  ///
  /// In fr, this message translates to:
  /// **'Congés'**
  String get navLeave;

  /// No description provided for @navPay.
  ///
  /// In fr, this message translates to:
  /// **'Paie'**
  String get navPay;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get navTeam;

  /// No description provided for @navRoles.
  ///
  /// In fr, this message translates to:
  /// **'Rôles'**
  String get navRoles;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// No description provided for @commonSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get commonSeeAll;

  /// No description provided for @daysCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} jour} other{{count} jours}}'**
  String daysCount(num count);

  /// No description provided for @durationHours.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes}'**
  String durationHoursMinutes(int hours, String minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @timeNow.
  ///
  /// In fr, this message translates to:
  /// **'À l\'instant'**
  String get timeNow;

  /// No description provided for @timeYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get timeYesterday;

  /// No description provided for @timeHoursAgo.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @failureForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas l\'autorisation d\'effectuer cette action.'**
  String get failureForbidden;

  /// No description provided for @failureStepUpRequired.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre mot de passe pour continuer.'**
  String get failureStepUpRequired;

  /// No description provided for @failureNetworkTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible'**
  String get failureNetworkTitle;

  /// No description provided for @failureNetworkMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre connexion puis réessayez. Aucune action n\'a été enregistrée.'**
  String get failureNetworkMessage;

  /// No description provided for @forbiddenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accès non autorisé'**
  String get forbiddenTitle;

  /// No description provided for @forbiddenMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre rôle ne permet pas de consulter cet écran. Contactez un administrateur si vous pensez que c\'est une erreur.'**
  String get forbiddenMessage;

  /// No description provided for @forbiddenPermission.
  ///
  /// In fr, this message translates to:
  /// **'Permission requise : {permission}'**
  String forbiddenPermission(String permission);

  /// No description provided for @forbiddenBackHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get forbiddenBackHome;

  /// No description provided for @activateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activez votre compte'**
  String get activateTitle;

  /// No description provided for @activateSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez été invité(e) à rejoindre {company}. Choisissez votre mot de passe.'**
  String activateSubtitle(String company);

  /// No description provided for @activateChoosePassword.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe'**
  String get activateChoosePassword;

  /// No description provided for @activateButton.
  ///
  /// In fr, this message translates to:
  /// **'Activer mon compte'**
  String get activateButton;

  /// No description provided for @privacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyTitle;

  /// No description provided for @privacyUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : {date}'**
  String privacyUpdated(String date);

  /// No description provided for @privacyUnderstood.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai compris'**
  String get privacyUnderstood;

  /// No description provided for @contactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contacter l\'équipe Jobely'**
  String get contactTitle;

  /// No description provided for @contactSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre messagerie s\'ouvre avec le message prêt à envoyer.'**
  String get contactSubtitle;

  /// No description provided for @contactMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get contactMessageLabel;

  /// No description provided for @homeGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, {name} 👋'**
  String homeGreeting(String name);

  /// No description provided for @homeTodoTitle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get homeTodoTitle;

  /// No description provided for @homeToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get homeToday;

  /// No description provided for @homeThisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get homeThisWeek;

  /// No description provided for @homeWeekOf.
  ///
  /// In fr, this message translates to:
  /// **'sur {total}'**
  String homeWeekOf(String total);

  /// No description provided for @homeLeaveBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde de congés'**
  String get homeLeaveBalance;

  /// No description provided for @homeLeaveRequestAction.
  ///
  /// In fr, this message translates to:
  /// **'Demander'**
  String get homeLeaveRequestAction;

  /// No description provided for @homeDeclareHours.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer mes heures'**
  String get homeDeclareHours;

  /// No description provided for @calendarToday.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à aujourd\'hui'**
  String get calendarToday;

  /// No description provided for @calendarShowWeek.
  ///
  /// In fr, this message translates to:
  /// **'Réduire à une semaine'**
  String get calendarShowWeek;

  /// No description provided for @calendarShowMonth.
  ///
  /// In fr, this message translates to:
  /// **'Afficher tout le mois'**
  String get calendarShowMonth;

  /// No description provided for @calendarAddHours.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer des heures pour ce jour'**
  String get calendarAddHours;

  /// No description provided for @calendarWork.
  ///
  /// In fr, this message translates to:
  /// **'Temps de travail'**
  String get calendarWork;

  /// No description provided for @calendarHoliday.
  ///
  /// In fr, this message translates to:
  /// **'Jour férié'**
  String get calendarHoliday;

  /// No description provided for @calendarAllDay.
  ///
  /// In fr, this message translates to:
  /// **'Toute la journée'**
  String get calendarAllDay;

  /// No description provided for @calendarNothing.
  ///
  /// In fr, this message translates to:
  /// **'Rien d\'enregistré pour ce jour.'**
  String get calendarNothing;

  /// No description provided for @calendarHoursFailed.
  ///
  /// In fr, this message translates to:
  /// **'Vos heures n\'ont pas pu être chargées.'**
  String get calendarHoursFailed;

  /// No description provided for @calendarAbsencesFailed.
  ///
  /// In fr, this message translates to:
  /// **'Vos absences et les jours fériés n\'ont pas pu être chargés : le calendrier est incomplet.'**
  String get calendarAbsencesFailed;

  /// No description provided for @calendarChartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Heures travaillées par semaine'**
  String get calendarChartTitle;

  /// No description provided for @calendarChartTotal.
  ///
  /// In fr, this message translates to:
  /// **'{month} · {total} au total'**
  String calendarChartTotal(String month, String total);

  /// No description provided for @calendarChartNote.
  ///
  /// In fr, this message translates to:
  /// **'Toutes vos heures déclarées, confirmées ou non.'**
  String get calendarChartNote;

  /// No description provided for @calendarLegendTitle.
  ///
  /// In fr, this message translates to:
  /// **'Couleurs et signes du calendrier'**
  String get calendarLegendTitle;

  /// No description provided for @calendarLegendDays.
  ///
  /// In fr, this message translates to:
  /// **'Jours'**
  String get calendarLegendDays;

  /// No description provided for @calendarLegendHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get calendarLegendHours;

  /// No description provided for @calendarLegendAbsences.
  ///
  /// In fr, this message translates to:
  /// **'Absences'**
  String get calendarLegendAbsences;

  /// No description provided for @calendarMarkFilled.
  ///
  /// In fr, this message translates to:
  /// **'Heures remplies, à confirmer'**
  String get calendarMarkFilled;

  /// No description provided for @calendarMarkConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Heures confirmées'**
  String get calendarMarkConfirmed;

  /// No description provided for @calendarMarkCorrection.
  ///
  /// In fr, this message translates to:
  /// **'Correction demandée'**
  String get calendarMarkCorrection;

  /// No description provided for @calendarMarkDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Heures contestées'**
  String get calendarMarkDisputed;

  /// No description provided for @calendarLegendSelected.
  ///
  /// In fr, this message translates to:
  /// **'Jour choisi'**
  String get calendarLegendSelected;

  /// No description provided for @calendarLegendOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre absence'**
  String get calendarLegendOther;

  /// No description provided for @calendarLegendPending.
  ///
  /// In fr, this message translates to:
  /// **'Cercle en pointillé : demande en attente'**
  String get calendarLegendPending;

  /// No description provided for @assistantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jobe'**
  String get assistantTitle;

  /// No description provided for @assistantNotice.
  ///
  /// In fr, this message translates to:
  /// **'Les réponses de Jobe sont des suggestions à vérifier. Il lit et conseille, mais ne valide et ne modifie rien.'**
  String get assistantNotice;

  /// No description provided for @assistantEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Posez une question sur les heures, les absences ou ce qui vous attend.'**
  String get assistantEmpty;

  /// No description provided for @assistantHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre question'**
  String get assistantHint;

  /// No description provided for @assistantSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get assistantSend;

  /// No description provided for @assistantThinking.
  ///
  /// In fr, this message translates to:
  /// **'Jobe prépare sa réponse…'**
  String get assistantThinking;

  /// No description provided for @assistantPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'N\'écrivez pas de détail privé : santé, salaire, adresse.'**
  String get assistantPrivacy;

  /// No description provided for @assistantRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Vous avez utilisé tous vos messages du jour. Jobe revient demain.} one{1 message restant aujourd\'hui} other{{count} messages restants aujourd\'hui}}'**
  String assistantRemaining(int count);

  /// No description provided for @assistantIdeaPriorities.
  ///
  /// In fr, this message translates to:
  /// **'Que dois-je faire en priorité ?'**
  String get assistantIdeaPriorities;

  /// No description provided for @assistantIdeaMissingHours.
  ///
  /// In fr, this message translates to:
  /// **'Qui a des jours sans déclaration ce mois-ci ?'**
  String get assistantIdeaMissingHours;

  /// No description provided for @assistantIdeaAbsences.
  ///
  /// In fr, this message translates to:
  /// **'Qui sera absent prochainement ?'**
  String get assistantIdeaAbsences;

  /// No description provided for @assistantHoursToAnswer.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 de vos déclarations à revoir} other{{count} de vos déclarations à revoir}}'**
  String assistantHoursToAnswer(int count);

  /// No description provided for @assistantMonthToClose.
  ///
  /// In fr, this message translates to:
  /// **'{month} : mois à clôturer'**
  String assistantMonthToClose(String month);

  /// No description provided for @assistantUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Jobe n\'est pas encore disponible.'**
  String get assistantUnavailable;

  /// No description provided for @assistantAskOwner.
  ///
  /// In fr, this message translates to:
  /// **'Jobe n\'est pas activé dans votre entreprise. Seul le propriétaire peut l\'activer.'**
  String get assistantAskOwner;

  /// No description provided for @assistantEnableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activer Jobe pour votre entreprise ?'**
  String get assistantEnableTitle;

  /// No description provided for @assistantEnableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Jobe aide les responsables à suivre leur équipe. Pour répondre, il envoie des chiffres à un service d\'IA (Cloudflare) : heures, activités et dates d\'absence. Les noms sont remplacés par des codes. Les salaires et les motifs d\'absence ne sont jamais envoyés.\n\nChacun n\'obtient que ce que ses droits permettent, et sa conversation n\'est visible que de lui. Vous pouvez désactiver Jobe à tout moment.'**
  String get assistantEnableMessage;

  /// No description provided for @assistantEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer Jobe'**
  String get assistantEnable;

  /// No description provided for @assistantDisable.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver Jobe'**
  String get assistantDisable;

  /// No description provided for @assistantDisableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver Jobe ?'**
  String get assistantDisableTitle;

  /// No description provided for @assistantDisableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Plus personne dans l\'entreprise ne pourra lui poser de question. Les conversations s\'effacent d\'elles-mêmes après 30 jours.'**
  String get assistantDisableMessage;

  /// No description provided for @assistantClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la conversation'**
  String get assistantClear;

  /// No description provided for @assistantClearTitle.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la conversation ?'**
  String get assistantClearTitle;

  /// No description provided for @assistantClearMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos questions et les réponses de Jobe seront supprimées. Les messages déjà utilisés aujourd\'hui restent décomptés.'**
  String get assistantClearMessage;

  /// No description provided for @failureAssistantLimit.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez utilisé tous vos messages du jour. Jobe revient demain.'**
  String get failureAssistantLimit;

  /// No description provided for @failureAssistantExhausted.
  ///
  /// In fr, this message translates to:
  /// **'Jobe a atteint sa limite du jour et revient demain. Ce message n\'est pas décompté.'**
  String get failureAssistantExhausted;

  /// No description provided for @failureAssistantUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Jobe ne répond pas pour le moment. Ce message n\'est pas décompté.'**
  String get failureAssistantUnavailable;

  /// No description provided for @auditActAssistantEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Jobe activé'**
  String get auditActAssistantEnabled;

  /// No description provided for @auditActAssistantDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Jobe désactivé'**
  String get auditActAssistantDisabled;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notifFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get notifFilterAll;

  /// No description provided for @notifFilterUnread.
  ///
  /// In fr, this message translates to:
  /// **'Non lues · {count}'**
  String notifFilterUnread(int count);

  /// No description provided for @notifEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes à jour. Les nouveautés apparaîtront ici.'**
  String get notifEmptyMessage;

  /// No description provided for @notifFootnote.
  ///
  /// In fr, this message translates to:
  /// **'Aucun montant de salaire n\'apparaît dans les notifications.'**
  String get notifFootnote;

  /// No description provided for @notifCategoryHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get notifCategoryHours;

  /// No description provided for @notifCategoryLeave.
  ///
  /// In fr, this message translates to:
  /// **'Congés'**
  String get notifCategoryLeave;

  /// No description provided for @notifCategoryPayroll.
  ///
  /// In fr, this message translates to:
  /// **'Paie'**
  String get notifCategoryPayroll;

  /// No description provided for @notifCategoryTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get notifCategoryTeam;

  /// No description provided for @tsStatusSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Soumise'**
  String get tsStatusSubmitted;

  /// No description provided for @tsStatusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get tsStatusConfirmed;

  /// No description provided for @tsStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contestée'**
  String get tsStatusDisputed;

  /// No description provided for @tsStatusCorrectionRequested.
  ///
  /// In fr, this message translates to:
  /// **'Correction demandée'**
  String get tsStatusCorrectionRequested;

  /// No description provided for @tsStatusCorrected.
  ///
  /// In fr, this message translates to:
  /// **'Corrigée'**
  String get tsStatusCorrected;

  /// No description provided for @tsStatusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturée'**
  String get tsStatusClosed;

  /// No description provided for @hoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes heures'**
  String get hoursTitle;

  /// No description provided for @hoursPreviousWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine précédente'**
  String get hoursPreviousWeek;

  /// No description provided for @hoursNextWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine suivante'**
  String get hoursNextWeek;

  /// No description provided for @hoursTotalDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Total déclaré : {total}'**
  String hoursTotalDeclared(String total);

  /// No description provided for @hoursEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune heure cette semaine'**
  String get hoursEmptyTitle;

  /// No description provided for @hoursEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Déclarez vos heures pour qu\'elles soient contrôlées par votre chef d\'équipe.'**
  String get hoursEmptyMessage;

  /// No description provided for @hoursErrorBreakTooLong.
  ///
  /// In fr, this message translates to:
  /// **'La pause doit être plus courte que la plage déclarée.'**
  String get hoursErrorBreakTooLong;

  /// No description provided for @declareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer des heures'**
  String get declareTitle;

  /// No description provided for @declareDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get declareDate;

  /// No description provided for @declareStart.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get declareStart;

  /// No description provided for @declareEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get declareEnd;

  /// No description provided for @declareBreak.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get declareBreak;

  /// No description provided for @declareComment.
  ///
  /// In fr, this message translates to:
  /// **'Note de description (facultatif)'**
  String get declareComment;

  /// No description provided for @declareEstimatedDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée estimée'**
  String get declareEstimatedDuration;

  /// No description provided for @declareServerNote.
  ///
  /// In fr, this message translates to:
  /// **'La durée officielle est confirmée par le serveur à l\'envoi.'**
  String get declareServerNote;

  /// No description provided for @declareSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la déclaration'**
  String get declareSubmit;

  /// No description provided for @declareFixErrors.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont à corriger. Rien n\'a été envoyé.'**
  String get declareFixErrors;

  /// No description provided for @summaryAmountDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get summaryAmountDuration;

  /// No description provided for @disputeManagerDefault.
  ///
  /// In fr, this message translates to:
  /// **'votre chef d\'équipe'**
  String get disputeManagerDefault;

  /// No description provided for @leaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes congés'**
  String get leaveTitle;

  /// No description provided for @leaveMyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Mes absences'**
  String get leaveMyRequests;

  /// No description provided for @leaveNoRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune absence pour le moment.'**
  String get leaveNoRequests;

  /// No description provided for @leaveTeamAbsences.
  ///
  /// In fr, this message translates to:
  /// **'Absences de l\'équipe'**
  String get leaveTeamAbsences;

  /// No description provided for @leaveStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get leaveStatusPending;

  /// No description provided for @leaveStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Accordée'**
  String get leaveStatusApproved;

  /// No description provided for @leaveStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get leaveStatusRejected;

  /// No description provided for @leaveStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get leaveStatusCancelled;

  /// No description provided for @leaveRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle absence'**
  String get leaveRequestTitle;

  /// No description provided for @leaveType.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'absence'**
  String get leaveType;

  /// No description provided for @leaveFrom.
  ///
  /// In fr, this message translates to:
  /// **'Du'**
  String get leaveFrom;

  /// No description provided for @leaveTo.
  ///
  /// In fr, this message translates to:
  /// **'Au'**
  String get leaveTo;

  /// No description provided for @leavePreviewDays.
  ///
  /// In fr, this message translates to:
  /// **'Jours décomptés'**
  String get leavePreviewDays;

  /// No description provided for @leavePreviewBalanceAfter.
  ///
  /// In fr, this message translates to:
  /// **'Solde après demande'**
  String get leavePreviewBalanceAfter;

  /// No description provided for @leaveRequestSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get leaveRequestSubmit;

  /// No description provided for @teamLeaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Congés de l\'équipe'**
  String get teamLeaveTitle;

  /// No description provided for @teamLeavePending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune demande en attente} one{1 demande en attente} other{{count} demandes en attente}}'**
  String teamLeavePending(int count);

  /// No description provided for @leaveApprove.
  ///
  /// In fr, this message translates to:
  /// **'Accorder'**
  String get leaveApprove;

  /// No description provided for @leaveRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get leaveRefuse;

  /// No description provided for @leaveRefuseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande'**
  String get leaveRefuseTitle;

  /// No description provided for @leaveRefuseReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus (obligatoire)'**
  String get leaveRefuseReason;

  /// No description provided for @payTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma paie'**
  String get payTitle;

  /// No description provided for @payEstimateCaption.
  ///
  /// In fr, this message translates to:
  /// **'Estimation indicative : elle peut changer jusqu\'à la validation.'**
  String get payEstimateCaption;

  /// No description provided for @payHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get payHistory;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get profileSecurity;

  /// No description provided for @profileTwoFactor.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification'**
  String get profileTwoFactor;

  /// No description provided for @profileBiometric.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouillage biométrique'**
  String get profileBiometric;

  /// No description provided for @profileDevices.
  ///
  /// In fr, this message translates to:
  /// **'Appareils connectés'**
  String get profileDevices;

  /// No description provided for @profileEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get profileEmail;

  /// No description provided for @profileEmailToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get profileEmailToConfirm;

  /// No description provided for @profileChangePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get profileChangePassword;

  /// No description provided for @profileMyData.
  ///
  /// In fr, this message translates to:
  /// **'Mes données'**
  String get profileMyData;

  /// No description provided for @profileExportData.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get profileExportData;

  /// No description provided for @profileExportRequested.
  ///
  /// In fr, this message translates to:
  /// **'Demande d\'export enregistrée.'**
  String get profileExportRequested;

  /// No description provided for @profileRectification.
  ///
  /// In fr, this message translates to:
  /// **'Demander une rectification'**
  String get profileRectification;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre session sera fermée sur cet appareil.'**
  String get signOutConfirmMessage;

  /// No description provided for @teamTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon équipe'**
  String get teamTitle;

  /// No description provided for @teamPendingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune déclaration à contrôler} one{1 déclaration à contrôler} other{{count} déclarations à contrôler}}'**
  String teamPendingCount(int count);

  /// No description provided for @teamHoursToReview.
  ///
  /// In fr, this message translates to:
  /// **'Déclarations à contrôler'**
  String get teamHoursToReview;

  /// No description provided for @teamLeavesToDecide.
  ///
  /// In fr, this message translates to:
  /// **'Absences à traiter'**
  String get teamLeavesToDecide;

  /// No description provided for @teamAbsentToday.
  ///
  /// In fr, this message translates to:
  /// **'Absents aujourd\'hui'**
  String get teamAbsentToday;

  /// No description provided for @teamMembersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 personne} other{{count} personnes}}'**
  String teamMembersCount(int count);

  /// No description provided for @teamMemberAbsent.
  ///
  /// In fr, this message translates to:
  /// **'{name}, absent aujourd\'hui'**
  String teamMemberAbsent(String name);

  /// No description provided for @teamInvite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get teamInvite;

  /// No description provided for @teamToReview.
  ///
  /// In fr, this message translates to:
  /// **'À contrôler'**
  String get teamToReview;

  /// No description provided for @teamAwaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get teamAwaiting;

  /// No description provided for @teamDeclarationsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 déclaration} other{{count} déclarations}}'**
  String teamDeclarationsCount(int count);

  /// No description provided for @teamShowMore.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Afficher 1 autre personne} other{Afficher {count} autres personnes}}'**
  String teamShowMore(int count);

  /// No description provided for @teamBreak.
  ///
  /// In fr, this message translates to:
  /// **'Pause {duration}'**
  String teamBreak(String duration);

  /// No description provided for @teamManageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get teamManageTitle;

  /// No description provided for @teamEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout est à jour'**
  String get teamEmptyTitle;

  /// No description provided for @teamEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucune déclaration à contrôler pour le moment.'**
  String get teamEmptyMessage;

  /// No description provided for @teamConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get teamConfirm;

  /// No description provided for @employeeTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get employeeTeam;

  /// No description provided for @employeeContract.
  ///
  /// In fr, this message translates to:
  /// **'Contrat'**
  String get employeeContract;

  /// No description provided for @employeeArrival.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée'**
  String get employeeArrival;

  /// No description provided for @employeeMonthHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures du mois'**
  String get employeeMonthHours;

  /// No description provided for @employeeDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Déclarations contestées'**
  String get employeeDisputed;

  /// No description provided for @employeeCompensation.
  ///
  /// In fr, this message translates to:
  /// **'Rémunération'**
  String get employeeCompensation;

  /// No description provided for @employeeRestricted.
  ///
  /// In fr, this message translates to:
  /// **'Accès restreint'**
  String get employeeRestricted;

  /// No description provided for @employeePrivacyNote.
  ///
  /// In fr, this message translates to:
  /// **'Les données personnelles sont affichées selon vos permissions.'**
  String get employeePrivacyNote;

  /// No description provided for @scheduleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Planning'**
  String get scheduleTitle;

  /// No description provided for @scheduleLeave.
  ///
  /// In fr, this message translates to:
  /// **'Congé'**
  String get scheduleLeave;

  /// No description provided for @rolesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilités'**
  String get rolesTitle;

  /// No description provided for @rolesNote.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire a tous les droits. Chaque changement est immédiat et journalisé.'**
  String get rolesNote;

  /// No description provided for @subAdminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement et facturation'**
  String get subAdminTitle;

  /// No description provided for @subAdminBilling.
  ///
  /// In fr, this message translates to:
  /// **'Facturation'**
  String get subAdminBilling;

  /// No description provided for @subAdminNextBilling.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine facturation'**
  String get subAdminNextBilling;

  /// No description provided for @subAdminStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get subAdminStatus;

  /// No description provided for @subAdminStatusActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get subAdminStatusActive;

  /// No description provided for @subAdminStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Résilié'**
  String get subAdminStatusCancelled;

  /// No description provided for @subAdminChangePlan.
  ///
  /// In fr, this message translates to:
  /// **'Changer de formule'**
  String get subAdminChangePlan;

  /// No description provided for @subAdminCancel.
  ///
  /// In fr, this message translates to:
  /// **'Résilier l\'abonnement'**
  String get subAdminCancel;

  /// No description provided for @subAdminCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résilier l\'abonnement ?'**
  String get subAdminCancelTitle;

  /// No description provided for @subAdminCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre accès reste ouvert jusqu\'à la fin de la période déjà payée, sans remboursement. Vos données sont conservées et vous pourrez vous réabonner.'**
  String get subAdminCancelMessage;

  /// No description provided for @subAdminInvoices.
  ///
  /// In fr, this message translates to:
  /// **'Factures'**
  String get subAdminInvoices;

  /// No description provided for @subAdminInvoicePaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get subAdminInvoicePaid;

  /// No description provided for @subAdminInvoiceUnpaid.
  ///
  /// In fr, this message translates to:
  /// **'À régler'**
  String get subAdminInvoiceUnpaid;

  /// No description provided for @subAdminDataKept.
  ///
  /// In fr, this message translates to:
  /// **'Les données de l\'entreprise ne sont jamais supprimées automatiquement.'**
  String get subAdminDataKept;

  /// No description provided for @auditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Journal d\'audit'**
  String get auditTitle;

  /// No description provided for @auditSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Opérations sensibles de l\'entreprise'**
  String get auditSubtitle;

  /// No description provided for @auditEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune entrée'**
  String get auditEmptyTitle;

  /// No description provided for @auditEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les opérations sensibles apparaîtront ici.'**
  String get auditEmptyMessage;

  /// No description provided for @auditNote.
  ///
  /// In fr, this message translates to:
  /// **'Le journal ne contient aucun montant de rémunération.'**
  String get auditNote;

  /// No description provided for @auditCategoryPayroll.
  ///
  /// In fr, this message translates to:
  /// **'Paie'**
  String get auditCategoryPayroll;

  /// No description provided for @auditCategoryRoles.
  ///
  /// In fr, this message translates to:
  /// **'Rôles'**
  String get auditCategoryRoles;

  /// No description provided for @auditCategoryHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get auditCategoryHours;

  /// No description provided for @auditCategoryAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès'**
  String get auditCategoryAccess;

  /// No description provided for @auditCategorySubscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement'**
  String get auditCategorySubscription;

  /// No description provided for @restrictedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement requis'**
  String get restrictedTitle;

  /// No description provided for @restrictedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre accès est maintenu jusqu\'au {date}. Régularisez votre paiement pour retrouver toutes les fonctions.'**
  String restrictedMessage(String date);

  /// No description provided for @restrictedCapViewData.
  ///
  /// In fr, this message translates to:
  /// **'Consulter vos données'**
  String get restrictedCapViewData;

  /// No description provided for @restrictedCapRegularize.
  ///
  /// In fr, this message translates to:
  /// **'Régulariser le paiement'**
  String get restrictedCapRegularize;

  /// No description provided for @restrictedCapExport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter vos données'**
  String get restrictedCapExport;

  /// No description provided for @restrictedCapCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer des collaborateurs'**
  String get restrictedCapCreate;

  /// No description provided for @restrictedUpdatePayment.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour le paiement'**
  String get restrictedUpdatePayment;

  /// No description provided for @restrictedExport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get restrictedExport;

  /// No description provided for @restrictedNote.
  ///
  /// In fr, this message translates to:
  /// **'Vos données ne sont jamais supprimées à cause d\'un défaut de paiement.'**
  String get restrictedNote;

  /// No description provided for @failureSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get failureSessionExpired;

  /// No description provided for @failureEmailUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail ne peut pas être utilisée. Si vous avez déjà un compte, connectez-vous.'**
  String get failureEmailUnavailable;

  /// No description provided for @failureInvalidData.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations ne sont pas valides. Vérifiez votre saisie.'**
  String get failureInvalidData;

  /// No description provided for @failureSubscriptionInactive.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès de votre entreprise est suspendu. Contactez votre administrateur.'**
  String get failureSubscriptionInactive;

  /// No description provided for @failureSignInAgain.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est créé. Connectez-vous pour continuer.'**
  String get failureSignInAgain;

  /// No description provided for @failureAlreadyOnPlan.
  ///
  /// In fr, this message translates to:
  /// **'Cette formule est déjà la vôtre et la période en cours est payée.'**
  String get failureAlreadyOnPlan;

  /// No description provided for @failurePlanUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce changement n\'est pas possible pour le moment.'**
  String get failurePlanUnavailable;

  /// No description provided for @failurePaymentUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service de paiement ne répond pas. Réessayez dans un instant.'**
  String get failurePaymentUnavailable;

  /// No description provided for @failurePaymentUnconfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement n\'est pas encore confirmé. S\'il aboutit, votre abonnement s\'activera automatiquement.'**
  String get failurePaymentUnconfirmed;

  /// No description provided for @failureInvitationInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation n\'est plus valable. Demandez-en une nouvelle à votre administrateur.'**
  String get failureInvitationInvalid;

  /// No description provided for @failureAlreadyMember.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne a déjà un compte dans l\'entreprise.'**
  String get failureAlreadyMember;

  /// No description provided for @failureEmailNotSent.
  ///
  /// In fr, this message translates to:
  /// **'L\'e-mail n\'a pas pu être envoyé. Créez plutôt un lien à partager.'**
  String get failureEmailNotSent;

  /// No description provided for @companyAccountSection.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte propriétaire'**
  String get companyAccountSection;

  /// No description provided for @firstNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastNameLabel;

  /// No description provided for @activateSubtitleExisting.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez été invité(e) à rejoindre {company}. Saisissez le mot de passe de votre compte Jobely existant.'**
  String activateSubtitleExisting(String company);

  /// No description provided for @paymentHostedNotice.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement se fait sur la page sécurisée de notre prestataire. Jobely ne voit et ne conserve jamais vos informations de carte ou de mobile money.'**
  String get paymentHostedNotice;

  /// No description provided for @paymentHostedWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Terminez le paiement sur la page ouverte, puis revenez ici. L\'abonnement s\'active dès que le paiement est confirmé.'**
  String get paymentHostedWaiting;

  /// No description provided for @paymentReopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir la page de paiement'**
  String get paymentReopen;

  /// No description provided for @paymentStopWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Payer plus tard'**
  String get paymentStopWaiting;

  /// No description provided for @paymentNoProvider.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement en ligne n\'est pas encore ouvert.'**
  String get paymentNoProvider;

  /// No description provided for @paymentPeriodUntil.
  ///
  /// In fr, this message translates to:
  /// **'Période payée jusqu\'au {date}'**
  String paymentPeriodUntil(String date);

  /// No description provided for @paymentCreditLine.
  ///
  /// In fr, this message translates to:
  /// **'Temps restant déduit : {amount}'**
  String paymentCreditLine(String amount);

  /// No description provided for @paymentScheduledNotice.
  ///
  /// In fr, this message translates to:
  /// **'Ce changement prendra effet le {date}. Il n\'y a rien à payer aujourd\'hui.'**
  String paymentScheduledNotice(String date);

  /// No description provided for @paymentScheduleButton.
  ///
  /// In fr, this message translates to:
  /// **'Programmer le changement'**
  String get paymentScheduleButton;

  /// No description provided for @paymentKeepNotice.
  ///
  /// In fr, this message translates to:
  /// **'Vous gardez votre formule actuelle ; le changement prévu est annulé.'**
  String get paymentKeepNotice;

  /// No description provided for @paymentKeepButton.
  ///
  /// In fr, this message translates to:
  /// **'Garder ma formule'**
  String get paymentKeepButton;

  /// No description provided for @planChangeSaved.
  ///
  /// In fr, this message translates to:
  /// **'Votre choix est enregistré.'**
  String get planChangeSaved;

  /// No description provided for @subAdminStatusTrial.
  ///
  /// In fr, this message translates to:
  /// **'Essai gratuit'**
  String get subAdminStatusTrial;

  /// No description provided for @subAdminStatusGrace.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en retard'**
  String get subAdminStatusGrace;

  /// No description provided for @subAdminStatusInactive.
  ///
  /// In fr, this message translates to:
  /// **'Inactif'**
  String get subAdminStatusInactive;

  /// No description provided for @subAdminTrialEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin de l\'essai'**
  String get subAdminTrialEnd;

  /// No description provided for @subAdminAccessUntil.
  ///
  /// In fr, this message translates to:
  /// **'Accès jusqu\'au'**
  String get subAdminAccessUntil;

  /// No description provided for @subAdminNextPlan.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine formule'**
  String get subAdminNextPlan;

  /// No description provided for @subAdminNextPlanValue.
  ///
  /// In fr, this message translates to:
  /// **'{plan}, le {date}'**
  String subAdminNextPlanValue(String plan, String date);

  /// No description provided for @subAdminResume.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la résiliation'**
  String get subAdminResume;

  /// No description provided for @restrictedEndedMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'essai ou l\'abonnement de votre entreprise est terminé. Choisissez une formule pour retrouver toutes les fonctions.'**
  String get restrictedEndedMessage;

  /// No description provided for @inviteRoleNote.
  ///
  /// In fr, this message translates to:
  /// **'La personne invitée rejoint l\'entreprise comme collaborateur.'**
  String get inviteRoleNote;

  /// No description provided for @inviteShareLink.
  ///
  /// In fr, this message translates to:
  /// **'Créer un lien à partager'**
  String get inviteShareLink;

  /// No description provided for @inviteLinkTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lien d\'invitation'**
  String get inviteLinkTitle;

  /// No description provided for @inviteLinkMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce lien n\'est affiché qu\'une seule fois. Envoyez-le uniquement à la personne invitée.'**
  String get inviteLinkMessage;

  /// No description provided for @inviteLinkCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get inviteLinkCopy;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get inviteLinkCopied;

  /// No description provided for @contactOpenMail.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ma messagerie'**
  String get contactOpenMail;

  /// No description provided for @contactTopicPlans.
  ///
  /// In fr, this message translates to:
  /// **'Offres'**
  String get contactTopicPlans;

  /// No description provided for @contactTopicSupport.
  ///
  /// In fr, this message translates to:
  /// **'Assistance'**
  String get contactTopicSupport;

  /// No description provided for @contactTopicBilling.
  ///
  /// In fr, this message translates to:
  /// **'Facturation'**
  String get contactTopicBilling;

  /// No description provided for @contactDirect.
  ///
  /// In fr, this message translates to:
  /// **'Ou écrivez directement à :'**
  String get contactDirect;

  /// No description provided for @contactCopyEmail.
  ///
  /// In fr, this message translates to:
  /// **'Copier l\'adresse'**
  String get contactCopyEmail;

  /// No description provided for @contactEmailCopied.
  ///
  /// In fr, this message translates to:
  /// **'Adresse copiée'**
  String get contactEmailCopied;

  /// No description provided for @contactNoMailApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune messagerie n\'a pu être ouverte sur cet appareil. Copiez l\'adresse ci-dessus pour nous écrire.'**
  String get contactNoMailApp;

  /// No description provided for @changePasswordImposed.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes connecté(e) avec un mot de passe provisoire. Remplacez-le par le vôtre pour accéder à votre espace.'**
  String get changePasswordImposed;

  /// No description provided for @changePasswordOtherSessions.
  ///
  /// In fr, this message translates to:
  /// **'Vos autres appareils seront déconnectés.'**
  String get changePasswordOtherSessions;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordButton.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get changePasswordButton;

  /// No description provided for @changePasswordDone.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe enregistré'**
  String get changePasswordDone;

  /// No description provided for @failureCurrentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe actuel est incorrect.'**
  String get failureCurrentPassword;

  /// No description provided for @failurePasswordChange.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez d\'abord votre propre mot de passe dans l\'application.'**
  String get failurePasswordChange;

  /// No description provided for @failureTemporaryExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe provisoire a expiré. Utilisez « Mot de passe oublié », ou rouvrez le lien de votre invitation pour en obtenir un autre.'**
  String get failureTemporaryExpired;

  /// No description provided for @renewalSoon.
  ///
  /// In fr, this message translates to:
  /// **'Votre formule {plan} se termine le {date}. Renouvelez-la maintenant : la nouvelle période commence à la fin de celle-ci, vous ne perdez aucun jour.'**
  String renewalSoon(String plan, String date);

  /// No description provided for @renewalGrace.
  ///
  /// In fr, this message translates to:
  /// **'La période payée de votre formule {plan} est terminée. Renouvelez-la avant le {date} pour éviter le blocage. Vos données sont toujours conservées.'**
  String renewalGrace(String plan, String date);

  /// No description provided for @renewalButton.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler'**
  String get renewalButton;

  /// No description provided for @renewalButtonAmount.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler pour {amount}'**
  String renewalButtonAmount(String amount);

  /// No description provided for @hoursErrorTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Une déclaration couvre 16 heures au plus. Vérifiez le début et la fin.'**
  String get hoursErrorTooLong;

  /// No description provided for @tsStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get tsStatusCancelled;

  /// No description provided for @hoursEndsNextDay.
  ///
  /// In fr, this message translates to:
  /// **'La fin est le lendemain (travail de nuit).'**
  String get hoursEndsNextDay;

  /// No description provided for @hoursRangeNextDay.
  ///
  /// In fr, this message translates to:
  /// **'{range} (lendemain)'**
  String hoursRangeNextDay(String range);

  /// No description provided for @hoursEntryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail des heures'**
  String get hoursEntryTitle;

  /// No description provided for @hoursRange.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get hoursRange;

  /// No description provided for @hoursProject.
  ///
  /// In fr, this message translates to:
  /// **'Projet'**
  String get hoursProject;

  /// No description provided for @hoursComment.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get hoursComment;

  /// No description provided for @declareBreakNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get declareBreakNone;

  /// No description provided for @workCategoriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activités'**
  String get workCategoriesTitle;

  /// No description provided for @workCategoriesIntro.
  ///
  /// In fr, this message translates to:
  /// **'Vos collaborateurs les choisissent dans une liste en déclarant leurs heures, au lieu de les écrire.'**
  String get workCategoriesIntro;

  /// No description provided for @workCategoriesHint.
  ///
  /// In fr, this message translates to:
  /// **'De 1 à 3 activités.'**
  String get workCategoriesHint;

  /// No description provided for @declareCategoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une activité.'**
  String get declareCategoryRequired;

  /// No description provided for @declareActivity.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get declareActivity;

  /// No description provided for @declareActivityChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une activité'**
  String get declareActivityChoose;

  /// No description provided for @declareActivityAnother.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une autre activité'**
  String get declareActivityAnother;

  /// No description provided for @declareActivityRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette activité'**
  String get declareActivityRemove;

  /// No description provided for @failureLastWorkCategory.
  ///
  /// In fr, this message translates to:
  /// **'Gardez au moins une activité proposée : il en faut une pour déclarer des heures.'**
  String get failureLastWorkCategory;

  /// No description provided for @workCategoryAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une activité'**
  String get workCategoryAdd;

  /// No description provided for @workCategoryNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get workCategoryNameLabel;

  /// No description provided for @workCategoryInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get workCategoryInactive;

  /// No description provided for @workCategoryActive.
  ///
  /// In fr, this message translates to:
  /// **'Proposer cette activité'**
  String get workCategoryActive;

  /// No description provided for @workCategoryActiveHint.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée, elle reste dans l\'historique mais n\'est plus proposée.'**
  String get workCategoryActiveHint;

  /// No description provided for @workCategoryRenameHint.
  ///
  /// In fr, this message translates to:
  /// **'Les heures déjà déclarées gardent l\'ancien nom.'**
  String get workCategoryRenameHint;

  /// No description provided for @failureWorkCategoryNotOffered.
  ///
  /// In fr, this message translates to:
  /// **'Une activité choisie n\'est plus proposée. Vérifiez votre choix, puis renvoyez.'**
  String get failureWorkCategoryNotOffered;

  /// No description provided for @failureWorkCategoryNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Une activité porte déjà ce nom.'**
  String get failureWorkCategoryNameTaken;

  /// No description provided for @hoursOnBehalf.
  ///
  /// In fr, this message translates to:
  /// **'Saisie par {name}. Motif : {reason}'**
  String hoursOnBehalf(String name, String reason);

  /// No description provided for @hoursHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get hoursHistory;

  /// No description provided for @hoursQuote.
  ///
  /// In fr, this message translates to:
  /// **'« {text} »'**
  String hoursQuote(String text);

  /// No description provided for @hoursEventSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Déclarée'**
  String get hoursEventSubmitted;

  /// No description provided for @hoursEventCorrected.
  ///
  /// In fr, this message translates to:
  /// **'Corrigée'**
  String get hoursEventCorrected;

  /// No description provided for @hoursEventCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée (0 h)'**
  String get hoursEventCancelled;

  /// No description provided for @hoursEventConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get hoursEventConfirmed;

  /// No description provided for @hoursEventDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contestée'**
  String get hoursEventDisputed;

  /// No description provided for @hoursEventRequested.
  ///
  /// In fr, this message translates to:
  /// **'Correction demandée'**
  String get hoursEventRequested;

  /// No description provided for @hoursEventCommented.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get hoursEventCommented;

  /// No description provided for @hoursEventClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturée'**
  String get hoursEventClosed;

  /// No description provided for @hoursEventReopened.
  ///
  /// In fr, this message translates to:
  /// **'Rouverte'**
  String get hoursEventReopened;

  /// No description provided for @hoursCorrectAction.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get hoursCorrectAction;

  /// No description provided for @hoursCorrectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger mes heures'**
  String get hoursCorrectTitle;

  /// No description provided for @hoursCorrectSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la correction'**
  String get hoursCorrectSubmit;

  /// No description provided for @hoursCorrectReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif de la correction (facultatif)'**
  String get hoursCorrectReason;

  /// No description provided for @hoursCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ces heures'**
  String get hoursCancelTitle;

  /// No description provided for @hoursCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi annuler ces heures ?'**
  String get hoursCancelReason;

  /// No description provided for @hoursCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Ramener à 0 h'**
  String get hoursCancelAction;

  /// No description provided for @failureHoursOverlap.
  ///
  /// In fr, this message translates to:
  /// **'Des heures sont déjà déclarées sur cette plage. Corrigez plutôt la déclaration existante.'**
  String get failureHoursOverlap;

  /// No description provided for @failureHoursChanged.
  ///
  /// In fr, this message translates to:
  /// **'Cette déclaration vient d\'être modifiée. Relisez-la avant de recommencer.'**
  String get failureHoursChanged;

  /// No description provided for @failureHoursNotEditable.
  ///
  /// In fr, this message translates to:
  /// **'Cette déclaration a changé d\'état : cette action n\'est plus possible.'**
  String get failureHoursNotEditable;

  /// No description provided for @failureHoursPeriodClosed.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois est clôturé : les heures ne peuvent plus y être modifiées.'**
  String get failureHoursPeriodClosed;

  /// No description provided for @failureHoursInFuture.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez déclarer que des heures déjà terminées.'**
  String get failureHoursInFuture;

  /// No description provided for @failureHoursTooOld.
  ///
  /// In fr, this message translates to:
  /// **'Les heures se déclarent jusqu\'à 31 jours en arrière. Au-delà, adressez-vous aux RH ou au propriétaire.'**
  String get failureHoursTooOld;

  /// No description provided for @declareForOther.
  ///
  /// In fr, this message translates to:
  /// **'Pour {name}'**
  String declareForOther(String name);

  /// No description provided for @hoursReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Motif (visible par le collaborateur et son chef d\'équipe)'**
  String get hoursReasonRequired;

  /// No description provided for @hoursSentBack.
  ///
  /// In fr, this message translates to:
  /// **'{name} : « {reason} »'**
  String hoursSentBack(String name, String reason);

  /// No description provided for @hoursMaintain.
  ///
  /// In fr, this message translates to:
  /// **'Maintenir mes heures'**
  String get hoursMaintain;

  /// No description provided for @hoursMaintainReason.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez pourquoi ces heures sont justes'**
  String get hoursMaintainReason;

  /// No description provided for @hoursConfirmOwn.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer mes heures'**
  String get hoursConfirmOwn;

  /// No description provided for @hoursReopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir ces heures'**
  String get hoursReopen;

  /// No description provided for @hoursCorrectForOther.
  ///
  /// In fr, this message translates to:
  /// **'Corriger à sa place'**
  String get hoursCorrectForOther;

  /// No description provided for @hoursEventMaintained.
  ///
  /// In fr, this message translates to:
  /// **'Heures maintenues'**
  String get hoursEventMaintained;

  /// No description provided for @sendBackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer au collaborateur'**
  String get sendBackTitle;

  /// No description provided for @sendBackAction.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer'**
  String get sendBackAction;

  /// No description provided for @sendBackReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (le collaborateur le lira)'**
  String get sendBackReason;

  /// No description provided for @sendBackCorrection.
  ///
  /// In fr, this message translates to:
  /// **'Demander une correction'**
  String get sendBackCorrection;

  /// No description provided for @sendBackCorrectionHint.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est à rectifier.'**
  String get sendBackCorrectionHint;

  /// No description provided for @sendBackDispute.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get sendBackDispute;

  /// No description provided for @sendBackDisputeHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes pas d\'accord : il corrige ou maintient ses heures.'**
  String get sendBackDisputeHint;

  /// No description provided for @teamWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'une réponse'**
  String get teamWaiting;

  /// No description provided for @teamNeedsOther.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez saisi ces heures : une autre personne doit les confirmer.'**
  String get teamNeedsOther;

  /// No description provided for @membersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateurs'**
  String get membersTitle;

  /// No description provided for @membersSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get membersSearch;

  /// No description provided for @membersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun collaborateur trouvé'**
  String get membersEmpty;

  /// No description provided for @memberHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Heures du collaborateur'**
  String get memberHoursTitle;

  /// No description provided for @memberHoursEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune déclaration sur cette semaine.'**
  String get memberHoursEmpty;

  /// No description provided for @memberHoursAction.
  ///
  /// In fr, this message translates to:
  /// **'Ses heures'**
  String get memberHoursAction;

  /// No description provided for @homeHoursToAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Heures à revoir'**
  String get homeHoursToAnswer;

  /// No description provided for @failureHoursSelfReview.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez saisi ces heures : une autre personne doit les contrôler.'**
  String get failureHoursSelfReview;

  /// No description provided for @failureEmployeeNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateur introuvable, ou hors de votre périmètre.'**
  String get failureEmployeeNotFound;

  /// No description provided for @failureEmployeeArchived.
  ///
  /// In fr, this message translates to:
  /// **'Ce collaborateur est archivé. Réintégrez-le d\'abord.'**
  String get failureEmployeeArchived;

  /// No description provided for @closingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Clôture du mois'**
  String get closingTitle;

  /// No description provided for @closingPreviousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get closingPreviousMonth;

  /// No description provided for @closingNextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get closingNextMonth;

  /// No description provided for @closingOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get closingOpen;

  /// No description provided for @closingStatusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturé'**
  String get closingStatusClosed;

  /// No description provided for @closingEventReopened.
  ///
  /// In fr, this message translates to:
  /// **'Rouvert'**
  String get closingEventReopened;

  /// No description provided for @closingTotal.
  ///
  /// In fr, this message translates to:
  /// **'Heures confirmées'**
  String get closingTotal;

  /// No description provided for @closingPending.
  ///
  /// In fr, this message translates to:
  /// **'Déclarations à confirmer'**
  String get closingPending;

  /// No description provided for @closingPendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer avant de clôturer'**
  String get closingPendingTitle;

  /// No description provided for @closingMore.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Et une autre déclaration.} other{Et {count} autres déclarations.}}'**
  String closingMore(int count);

  /// No description provided for @closingNoHours.
  ///
  /// In fr, this message translates to:
  /// **'Aucune heure déclarée'**
  String get closingNoHours;

  /// No description provided for @closingNotEnded.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois n\'est pas terminé : il se clôture à partir du mois suivant.'**
  String get closingNotEnded;

  /// No description provided for @closingAction.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer le mois'**
  String get closingAction;

  /// No description provided for @closingConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'{month} : clôturer ce mois ?'**
  String closingConfirmTitle(String month);

  /// No description provided for @closingConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Plus aucune heure de ce mois ne pourra être ajoutée ni modifiée. Seul le propriétaire pourra rouvrir le mois.'**
  String get closingConfirmMessage;

  /// No description provided for @closingConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer'**
  String get closingConfirmAction;

  /// No description provided for @closingWithoutHours.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Un collaborateur n\'a déclaré aucune heure.} other{{count} collaborateurs n\'ont déclaré aucune heure.}}'**
  String closingWithoutHours(int count);

  /// No description provided for @closingReopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir le mois'**
  String get closingReopen;

  /// No description provided for @closingReopenReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (conservé dans l\'historique)'**
  String get closingReopenReason;

  /// No description provided for @closingOwnerOnly.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire peut rouvrir ce mois.'**
  String get closingOwnerOnly;

  /// No description provided for @failureMonthPending.
  ///
  /// In fr, this message translates to:
  /// **'Il reste des heures à confirmer avant de clôturer ce mois.'**
  String get failureMonthPending;

  /// No description provided for @failureMonthNotClosed.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois n\'est plus clôturé.'**
  String get failureMonthNotClosed;

  /// No description provided for @leaveNoBalance.
  ///
  /// In fr, this message translates to:
  /// **'Aucun type d\'absence n\'a de solde dans votre entreprise.'**
  String get leaveNoBalance;

  /// No description provided for @leavePerMonth.
  ///
  /// In fr, this message translates to:
  /// **'{days} par mois'**
  String leavePerMonth(String days);

  /// No description provided for @leaveMovements.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements du solde'**
  String get leaveMovements;

  /// No description provided for @leaveMoveCredit.
  ///
  /// In fr, this message translates to:
  /// **'Jours acquis'**
  String get leaveMoveCredit;

  /// No description provided for @leaveMoveTaken.
  ///
  /// In fr, this message translates to:
  /// **'Congé pris'**
  String get leaveMoveTaken;

  /// No description provided for @leaveMoveAdjustment.
  ///
  /// In fr, this message translates to:
  /// **'Correction'**
  String get leaveMoveAdjustment;

  /// No description provided for @leaveMoveCarryOver.
  ///
  /// In fr, this message translates to:
  /// **'Report'**
  String get leaveMoveCarryOver;

  /// No description provided for @leaveMoveExpiry.
  ///
  /// In fr, this message translates to:
  /// **'Jours perdus'**
  String get leaveMoveExpiry;

  /// No description provided for @leaveMoveReversal.
  ///
  /// In fr, this message translates to:
  /// **'Jours rendus'**
  String get leaveMoveReversal;

  /// No description provided for @leaveAdjust.
  ///
  /// In fr, this message translates to:
  /// **'Corriger le solde'**
  String get leaveAdjust;

  /// No description provided for @leaveAdjustAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get leaveAdjustAdd;

  /// No description provided for @leaveAdjustRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get leaveAdjustRemove;

  /// No description provided for @leaveAdjustDays.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de jours'**
  String get leaveAdjustDays;

  /// No description provided for @leaveAdjustReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (visible par le collaborateur)'**
  String get leaveAdjustReason;

  /// No description provided for @leaveAdjustReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : solde de départ'**
  String get leaveAdjustReasonHint;

  /// No description provided for @leaveSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Organisation des congés'**
  String get leaveSettingsTitle;

  /// No description provided for @leaveSettingsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Un point de départ vous est proposé : adaptez-le à vos règles et vérifiez-le avec votre comptable.'**
  String get leaveSettingsIntro;

  /// No description provided for @leaveTypesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Types d\'absence'**
  String get leaveTypesTitle;

  /// No description provided for @leaveTypeAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un type d\'absence'**
  String get leaveTypeAdd;

  /// No description provided for @leaveTypeInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get leaveTypeInactive;

  /// No description provided for @leaveRuleApproval.
  ///
  /// In fr, this message translates to:
  /// **'Avec accord'**
  String get leaveRuleApproval;

  /// No description provided for @leaveRuleDeclaration.
  ///
  /// In fr, this message translates to:
  /// **'Simple déclaration'**
  String get leaveRuleDeclaration;

  /// No description provided for @leaveRuleUnpaid.
  ///
  /// In fr, this message translates to:
  /// **'Non payé'**
  String get leaveRuleUnpaid;

  /// No description provided for @leaveWorkingDays.
  ///
  /// In fr, this message translates to:
  /// **'Jours décomptés'**
  String get leaveWorkingDays;

  /// No description provided for @leaveWorkingDaysHint.
  ///
  /// In fr, this message translates to:
  /// **'Seuls ces jours comptent dans un congé. Les jours fériés ne sont jamais décomptés.'**
  String get leaveWorkingDaysHint;

  /// No description provided for @leaveTypeName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get leaveTypeName;

  /// No description provided for @leaveTypeApproval.
  ///
  /// In fr, this message translates to:
  /// **'Demander un accord'**
  String get leaveTypeApproval;

  /// No description provided for @leaveTypeApprovalHint.
  ///
  /// In fr, this message translates to:
  /// **'Sinon, l\'absence est enregistrée dès sa déclaration.'**
  String get leaveTypeApprovalHint;

  /// No description provided for @leaveTypePaid.
  ///
  /// In fr, this message translates to:
  /// **'Absence payée'**
  String get leaveTypePaid;

  /// No description provided for @leaveTypeConfidential.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le type au chef d\'équipe'**
  String get leaveTypeConfidential;

  /// No description provided for @leaveTypeConfidentialHint.
  ///
  /// In fr, this message translates to:
  /// **'Le chef d\'équipe voit « absent » et les dates. Les RH et le propriétaire voient tout.'**
  String get leaveTypeConfidentialHint;

  /// No description provided for @leaveTypeBalance.
  ///
  /// In fr, this message translates to:
  /// **'Déduire d\'un solde de jours'**
  String get leaveTypeBalance;

  /// No description provided for @leaveTypeBlock.
  ///
  /// In fr, this message translates to:
  /// **'Refuser si le solde est insuffisant'**
  String get leaveTypeBlock;

  /// No description provided for @leaveTypeBlockHint.
  ///
  /// In fr, this message translates to:
  /// **'Sinon, Jobely avertit et vous décidez.'**
  String get leaveTypeBlockHint;

  /// No description provided for @leaveTypeActive.
  ///
  /// In fr, this message translates to:
  /// **'Proposer ce type'**
  String get leaveTypeActive;

  /// No description provided for @leaveTypeActiveHint.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé, il reste dans l\'historique mais n\'est plus proposé.'**
  String get leaveTypeActiveHint;

  /// No description provided for @leaveTypePerMonth.
  ///
  /// In fr, this message translates to:
  /// **'Jours acquis par mois'**
  String get leaveTypePerMonth;

  /// No description provided for @leaveTypePerMonthHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutés au solde à la fin de chaque mois. Laissez vide pour ne rien ajouter automatiquement.'**
  String get leaveTypePerMonthHint;

  /// No description provided for @leaveTypeBack.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer une absence passée'**
  String get leaveTypeBack;

  /// No description provided for @leaveTypeBackNone.
  ///
  /// In fr, this message translates to:
  /// **'Non, à partir du jour même'**
  String get leaveTypeBackNone;

  /// No description provided for @leaveTypeBackDays.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {count} jours en arrière'**
  String leaveTypeBackDays(int count);

  /// No description provided for @leaveTypeBackUnlimited.
  ///
  /// In fr, this message translates to:
  /// **'Sans limite'**
  String get leaveTypeBackUnlimited;

  /// No description provided for @holidaysTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jours fériés'**
  String get holidaysTitle;

  /// No description provided for @holidaysIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ces jours ne sont pas décomptés des congés.'**
  String get holidaysIntro;

  /// No description provided for @holidaysEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour férié enregistré pour cette année.'**
  String get holidaysEmpty;

  /// No description provided for @holidaysPreviousYear.
  ///
  /// In fr, this message translates to:
  /// **'Année précédente'**
  String get holidaysPreviousYear;

  /// No description provided for @holidaysNextYear.
  ///
  /// In fr, this message translates to:
  /// **'Année suivante'**
  String get holidaysNextYear;

  /// No description provided for @holidayAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un jour férié'**
  String get holidayAdd;

  /// No description provided for @holidayName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get holidayName;

  /// No description provided for @holidayDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get holidayDate;

  /// No description provided for @holidayHalfDay.
  ///
  /// In fr, this message translates to:
  /// **'Demi-journée'**
  String get holidayHalfDay;

  /// No description provided for @holidayRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce jour férié ?'**
  String get holidayRemoveTitle;

  /// No description provided for @validationDaysInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un nombre de jours valide, par exemple 2,5.'**
  String get validationDaysInvalid;

  /// No description provided for @failureLeaveOwnBalance.
  ///
  /// In fr, this message translates to:
  /// **'Votre solde doit être corrigé par quelqu\'un d\'autre.'**
  String get failureLeaveOwnBalance;

  /// No description provided for @failureLeaveTypeNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un type d\'absence porte déjà ce nom.'**
  String get failureLeaveTypeNameTaken;

  /// No description provided for @failureHolidayExists.
  ///
  /// In fr, this message translates to:
  /// **'Un jour férié est déjà enregistré à cette date.'**
  String get failureHolidayExists;

  /// No description provided for @leaveMorning.
  ///
  /// In fr, this message translates to:
  /// **'matin'**
  String get leaveMorning;

  /// No description provided for @leaveAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'après-midi'**
  String get leaveAfternoon;

  /// No description provided for @leaveFullDay.
  ///
  /// In fr, this message translates to:
  /// **'Journée'**
  String get leaveFullDay;

  /// No description provided for @leaveTypeHidden.
  ///
  /// In fr, this message translates to:
  /// **'Absence'**
  String get leaveTypeHidden;

  /// No description provided for @leaveTypeHiddenHint.
  ///
  /// In fr, this message translates to:
  /// **'Le type de cette absence est confidentiel.'**
  String get leaveTypeHiddenHint;

  /// No description provided for @leaveFromAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'à partir de l\'après-midi'**
  String get leaveFromAfternoon;

  /// No description provided for @leaveUntilNoon.
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'à midi'**
  String get leaveUntilNoon;

  /// No description provided for @leaveStartsAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'Commence l\'après-midi'**
  String get leaveStartsAfternoon;

  /// No description provided for @leaveEndsNoon.
  ///
  /// In fr, this message translates to:
  /// **'Finit à midi'**
  String get leaveEndsNoon;

  /// No description provided for @leaveComment.
  ///
  /// In fr, this message translates to:
  /// **'Message (facultatif)'**
  String get leaveComment;

  /// No description provided for @leaveCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Lu par votre chef d\'équipe, les RH et le propriétaire. N\'y mettez pas de détail médical.'**
  String get leaveCommentHint;

  /// No description provided for @leaveCommentForOther.
  ///
  /// In fr, this message translates to:
  /// **'Motif (visible par le collaborateur)'**
  String get leaveCommentForOther;

  /// No description provided for @leaveRecordSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer l\'absence'**
  String get leaveRecordSubmit;

  /// No description provided for @leaveImmediate.
  ///
  /// In fr, this message translates to:
  /// **'Cette absence sera enregistrée aussitôt, sans accord à attendre.'**
  String get leaveImmediate;

  /// No description provided for @leaveWaits.
  ///
  /// In fr, this message translates to:
  /// **'Votre chef d\'équipe, les RH ou le propriétaire décidera.'**
  String get leaveWaits;

  /// No description provided for @leaveIssueNoDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour n\'est décompté à ces dates (jours fériés ou non décomptés).'**
  String get leaveIssueNoDay;

  /// No description provided for @leaveIssueTooOld.
  ///
  /// In fr, this message translates to:
  /// **'Ces dates sont trop anciennes pour ce type d\'absence. Voyez avec les RH ou le propriétaire.'**
  String get leaveIssueTooOld;

  /// No description provided for @leaveIssueOverlap.
  ///
  /// In fr, this message translates to:
  /// **'Une absence existe déjà à ces dates.'**
  String get leaveIssueOverlap;

  /// No description provided for @leaveIssueBalance.
  ///
  /// In fr, this message translates to:
  /// **'Le solde ne couvre pas toute cette absence.'**
  String get leaveIssueBalance;

  /// No description provided for @leaveIssueBalanceBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Le solde est insuffisant pour ce type d\'absence. Un autre type est peut-être possible, par exemple un congé sans solde.'**
  String get leaveIssueBalanceBlocked;

  /// No description provided for @leaveIssueHours.
  ///
  /// In fr, this message translates to:
  /// **'Des heures sont déjà déclarées sur cette période.'**
  String get leaveIssueHours;

  /// No description provided for @leaveAdviceAbsent.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 collègue absent ou en demande à ces dates :} other{{count} collègues absents ou en demande à ces dates :}}'**
  String leaveAdviceAbsent(int count);

  /// No description provided for @leaveAdvicePending.
  ///
  /// In fr, this message translates to:
  /// **'demande en attente'**
  String get leaveAdvicePending;

  /// No description provided for @leaveAdviceMore.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{et 1 autre} other{et {count} autres}}'**
  String leaveAdviceMore(int count);

  /// No description provided for @leaveStatusDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Déclarée'**
  String get leaveStatusDeclared;

  /// No description provided for @leaveStatusWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Retirée'**
  String get leaveStatusWithdrawn;

  /// No description provided for @leaveWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ma demande'**
  String get leaveWithdraw;

  /// No description provided for @leaveCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette absence'**
  String get leaveCancel;

  /// No description provided for @leaveCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (conservé dans l\'historique)'**
  String get leaveCancelReason;

  /// No description provided for @leaveCancelAsk.
  ///
  /// In fr, this message translates to:
  /// **'Pour annuler une absence accordée, adressez-vous à votre chef d\'équipe.'**
  String get leaveCancelAsk;

  /// No description provided for @leaveEventSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get leaveEventSubmitted;

  /// No description provided for @leaveEventDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Absence déclarée'**
  String get leaveEventDeclared;

  /// No description provided for @leaveEventRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Absence enregistrée'**
  String get leaveEventRecorded;

  /// No description provided for @leaveEventApproved.
  ///
  /// In fr, this message translates to:
  /// **'Demande accordée'**
  String get leaveEventApproved;

  /// No description provided for @leaveEventRejected.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get leaveEventRejected;

  /// No description provided for @leaveEventWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Demande retirée'**
  String get leaveEventWithdrawn;

  /// No description provided for @leaveEventCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Absence annulée'**
  String get leaveEventCancelled;

  /// No description provided for @leaveNoAbsence.
  ///
  /// In fr, this message translates to:
  /// **'Aucune absence dans les 30 prochains jours.'**
  String get leaveNoAbsence;

  /// No description provided for @leavePendingDays.
  ///
  /// In fr, this message translates to:
  /// **'{days} en attente d\'accord'**
  String leavePendingDays(String days);

  /// No description provided for @memberLeaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Congés et absences'**
  String get memberLeaveTitle;

  /// No description provided for @memberLeaveRecord.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer une absence'**
  String get memberLeaveRecord;

  /// No description provided for @memberLeaveEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune absence enregistrée.'**
  String get memberLeaveEmpty;

  /// No description provided for @homeLeaveToDecide.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 demande d\'absence à traiter} other{{count} demandes d\'absence à traiter}}'**
  String homeLeaveToDecide(int count);

  /// No description provided for @failureLeaveNotActionable.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande vient d\'être traitée ou ne peut plus être annulée.'**
  String get failureLeaveNotActionable;

  /// No description provided for @failureLeaveOwnRequest.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande doit être traitée par quelqu\'un d\'autre.'**
  String get failureLeaveOwnRequest;

  /// No description provided for @leaveMoveDeparture.
  ///
  /// In fr, this message translates to:
  /// **'Solde au départ'**
  String get leaveMoveDeparture;

  /// No description provided for @leaveIssueMonthClosed.
  ///
  /// In fr, this message translates to:
  /// **'Les heures de ce mois sont déjà clôturées : prévenez la personne qui prépare la paie.'**
  String get leaveIssueMonthClosed;

  /// No description provided for @yearEndTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fin d\'année'**
  String get yearEndTitle;

  /// No description provided for @yearEndIntro.
  ///
  /// In fr, this message translates to:
  /// **'Les jours non pris sont tous reportés sur l\'année suivante. Vous pouvez décider d\'un maximum.'**
  String get yearEndIntro;

  /// No description provided for @yearEndBalances.
  ///
  /// In fr, this message translates to:
  /// **'Soldes au 31 décembre {year}'**
  String yearEndBalances(int year);

  /// No description provided for @yearEndNotEnded.
  ///
  /// In fr, this message translates to:
  /// **'Cette année n\'est pas terminée, ou son dernier mois n\'est pas encore crédité.'**
  String get yearEndNotEnded;

  /// No description provided for @yearEndLimitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Limiter le report (facultatif)'**
  String get yearEndLimitTitle;

  /// No description provided for @yearEndKeep.
  ///
  /// In fr, this message translates to:
  /// **'Jours gardés au plus'**
  String get yearEndKeep;

  /// No description provided for @yearEndLegalHint.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez la loi et vos contrats avant de retirer des jours acquis.'**
  String get yearEndLegalHint;

  /// No description provided for @yearEndCompute.
  ///
  /// In fr, this message translates to:
  /// **'Voir qui dépasse'**
  String get yearEndCompute;

  /// No description provided for @yearEndNobody.
  ///
  /// In fr, this message translates to:
  /// **'Personne ne dépasse ce maximum.'**
  String get yearEndNobody;

  /// No description provided for @yearEndRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Jours à retirer'**
  String get yearEndRemoved;

  /// No description provided for @yearEndLine.
  ///
  /// In fr, this message translates to:
  /// **'{days} au 31 décembre · {removed}'**
  String yearEndLine(String days, String removed);

  /// No description provided for @yearEndSpareHint.
  ///
  /// In fr, this message translates to:
  /// **'Désactivez une ligne pour garder tous les jours de cette personne.'**
  String get yearEndSpareHint;

  /// No description provided for @yearEndConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {days} ?'**
  String yearEndConfirmTitle(String days);

  /// No description provided for @yearEndConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Un collaborateur est concerné. Il verra ce retrait et son motif.} other{{count} collaborateurs sont concernés. Ils verront ce retrait et son motif.}}'**
  String yearEndConfirmMessage(int count);

  /// No description provided for @yearEndConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ces jours'**
  String get yearEndConfirmAction;

  /// No description provided for @formerMembersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Anciens collaborateurs'**
  String get formerMembersTitle;

  /// No description provided for @formerMembersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun départ enregistré.'**
  String get formerMembersEmpty;

  /// No description provided for @departureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un départ'**
  String get departureTitle;

  /// No description provided for @departureDate.
  ///
  /// In fr, this message translates to:
  /// **'Dernier jour de travail'**
  String get departureDate;

  /// No description provided for @departurePending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une demande d\'absence en attente sera annulée. Traitez-la d\'abord si besoin.} other{{count} demandes d\'absence en attente seront annulées. Traitez-les d\'abord si besoin.}}'**
  String departurePending(int count);

  /// No description provided for @departureFuture.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une absence prévue après cette date sera annulée et ses jours rendus.} other{{count} absences prévues après cette date seront annulées et leurs jours rendus.}}'**
  String departureFuture(int count);

  /// No description provided for @departureBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde de congés au départ'**
  String get departureBalance;

  /// No description provided for @departureBalanceHint.
  ///
  /// In fr, this message translates to:
  /// **'Dernier mois compté au prorata. Jobely ne paie pas ce solde : à régler avec votre comptable.'**
  String get departureBalanceHint;

  /// No description provided for @departureHint.
  ///
  /// In fr, this message translates to:
  /// **'Son accès sera coupé aussitôt. Sa fiche, ses heures et ses congés sont conservés, et vous pourrez le réintégrer.'**
  String get departureHint;

  /// No description provided for @departureAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le départ'**
  String get departureAction;

  /// No description provided for @departureConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Départ de {name} ?'**
  String departureConfirmTitle(String name);

  /// No description provided for @departureConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Son accès sera coupé et ses congés soldés.'**
  String get departureConfirmMessage;

  /// No description provided for @departedOn.
  ///
  /// In fr, this message translates to:
  /// **'Parti le {date}. Fiche conservée.'**
  String departedOn(String date);

  /// No description provided for @departedNoDate.
  ///
  /// In fr, this message translates to:
  /// **'Fiche archivée avant l\'arrivée.'**
  String get departedNoDate;

  /// No description provided for @restoreAction.
  ///
  /// In fr, this message translates to:
  /// **'Réintégrer'**
  String get restoreAction;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réintégrer {name} ?'**
  String restoreConfirmTitle(String name);

  /// No description provided for @restoreConfirmMessage.
  ///
  /// In fr, this message translates to:
  /// **'Son compte retrouve un accès de simple collaborateur. Les absences annulées au départ ne reviennent pas.'**
  String get restoreConfirmMessage;

  /// No description provided for @closingPendingAbsences.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une demande d\'absence est encore en attente sur ce mois.} other{{count} demandes d\'absence sont encore en attente sur ce mois.}}'**
  String closingPendingAbsences(int count);

  /// No description provided for @closingAbsencesChanged.
  ///
  /// In fr, this message translates to:
  /// **'Des absences de ce mois ont changé depuis la clôture : vérifiez-les avant la paie.'**
  String get closingAbsencesChanged;

  /// No description provided for @failureDepartureSelf.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas enregistrer votre propre départ.'**
  String get failureDepartureSelf;

  /// No description provided for @failureDepartureOwner.
  ///
  /// In fr, this message translates to:
  /// **'Le départ d\'un propriétaire ne peut pas être enregistré ainsi.'**
  String get failureDepartureOwner;

  /// No description provided for @rolesNobody.
  ///
  /// In fr, this message translates to:
  /// **'Personne pour le moment'**
  String get rolesNobody;

  /// No description provided for @rolesChoosePerson.
  ///
  /// In fr, this message translates to:
  /// **'Confier une responsabilité'**
  String get rolesChoosePerson;

  /// No description provided for @groupsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Groupes'**
  String get groupsTitle;

  /// No description provided for @groupsManage.
  ///
  /// In fr, this message translates to:
  /// **'Groupes et chefs d\'équipe'**
  String get groupsManage;

  /// No description provided for @groupsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Un chef d\'équipe voit et valide les heures et les absences des personnes de ses groupes. Le premier qui valide suffit.'**
  String get groupsIntro;

  /// No description provided for @groupsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun groupe'**
  String get groupsEmpty;

  /// No description provided for @groupsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Réunissez une ou plusieurs personnes et donnez-leur un ou plusieurs chefs d\'équipe.'**
  String get groupsEmptyMessage;

  /// No description provided for @groupsLeadersDisabled.
  ///
  /// In fr, this message translates to:
  /// **'La responsabilité « Chef d\'équipe » est désactivée : les chefs d\'équipe n\'ont plus aucun droit.'**
  String get groupsLeadersDisabled;

  /// No description provided for @groupAdd.
  ///
  /// In fr, this message translates to:
  /// **'Créer un groupe'**
  String get groupAdd;

  /// No description provided for @groupNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du groupe'**
  String get groupNameLabel;

  /// No description provided for @groupMembersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune personne} =1{1 personne} other{{count} personnes}}'**
  String groupMembersCount(int count);

  /// No description provided for @groupLeaders.
  ///
  /// In fr, this message translates to:
  /// **'Chefs d\'équipe'**
  String get groupLeaders;

  /// No description provided for @groupLeadersHint.
  ///
  /// In fr, this message translates to:
  /// **'Une ou plusieurs personnes ayant un compte. Sans chef d\'équipe, les RH et le propriétaire valident.'**
  String get groupLeadersHint;

  /// No description provided for @groupLeadersChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les chefs d\'équipe'**
  String get groupLeadersChoose;

  /// No description provided for @groupNoLeader.
  ///
  /// In fr, this message translates to:
  /// **'Aucun chef d\'équipe'**
  String get groupNoLeader;

  /// No description provided for @groupMembers.
  ///
  /// In fr, this message translates to:
  /// **'Personnes du groupe'**
  String get groupMembers;

  /// No description provided for @groupMembersHint.
  ///
  /// In fr, this message translates to:
  /// **'Une personne peut être dans plusieurs groupes.'**
  String get groupMembersHint;

  /// No description provided for @groupMembersChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les personnes'**
  String get groupMembersChoose;

  /// No description provided for @groupMembersRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une personne.'**
  String get groupMembersRequired;

  /// No description provided for @groupClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer ce groupe'**
  String get groupClose;

  /// No description provided for @groupCloseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fermer « {name} » ?'**
  String groupCloseTitle(String name);

  /// No description provided for @groupCloseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les droits donnés sur ce groupe s\'arrêtent aussitôt. Les heures et les absences déjà validées ne changent pas.'**
  String get groupCloseMessage;

  /// No description provided for @roleTeamLeaderHint.
  ///
  /// In fr, this message translates to:
  /// **'Voit et valide les heures et les absences des personnes de ses groupes.'**
  String get roleTeamLeaderHint;

  /// No description provided for @roleTypeAdd.
  ///
  /// In fr, this message translates to:
  /// **'Créer une responsabilité'**
  String get roleTypeAdd;

  /// No description provided for @roleTypeNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la responsabilité'**
  String get roleTypeNameLabel;

  /// No description provided for @roleTypeRights.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu\'elle permet'**
  String get roleTypeRights;

  /// No description provided for @roleTypeRightsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Cochez au moins un droit.'**
  String get roleTypeRightsRequired;

  /// No description provided for @roleTypeNoPay.
  ///
  /// In fr, this message translates to:
  /// **'Les salaires et la paie restent réservés aux responsables paie et finance.'**
  String get roleTypeNoPay;

  /// No description provided for @roleRightHours.
  ///
  /// In fr, this message translates to:
  /// **'Contrôler les heures'**
  String get roleRightHours;

  /// No description provided for @roleRightHoursHint.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer, contester, demander une correction, saisir pour un autre'**
  String get roleRightHoursHint;

  /// No description provided for @roleRightLeave.
  ///
  /// In fr, this message translates to:
  /// **'Traiter les absences'**
  String get roleRightLeave;

  /// No description provided for @roleRightLeaveHint.
  ///
  /// In fr, this message translates to:
  /// **'Accorder, refuser, annuler, saisir pour un autre'**
  String get roleRightLeaveHint;

  /// No description provided for @roleRightEmployees.
  ///
  /// In fr, this message translates to:
  /// **'Voir les fiches'**
  String get roleRightEmployees;

  /// No description provided for @roleRightEmployeesHint.
  ///
  /// In fr, this message translates to:
  /// **'Sans les salaires'**
  String get roleRightEmployeesHint;

  /// No description provided for @roleRightActivities.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les activités'**
  String get roleRightActivities;

  /// No description provided for @roleRightActivitiesHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour toute l\'entreprise seulement'**
  String get roleRightActivitiesHint;

  /// No description provided for @roleRightInvite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter des collaborateurs'**
  String get roleRightInvite;

  /// No description provided for @roleRightInviteHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour toute l\'entreprise seulement ; permet aussi de voir les fiches'**
  String get roleRightInviteHint;

  /// No description provided for @roleHolders.
  ///
  /// In fr, this message translates to:
  /// **'Confiée à'**
  String get roleHolders;

  /// No description provided for @rolesMoreHolders.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Voir 1 autre personne} other{Voir {count} autres personnes}}'**
  String rolesMoreHolders(int count);

  /// No description provided for @roleNamesMore.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{names} et 1 autre} other{{names} et {count} autres}}'**
  String roleNamesMore(int count, String names);

  /// No description provided for @roleWholeCompany.
  ///
  /// In fr, this message translates to:
  /// **'Toute l\'entreprise'**
  String get roleWholeCompany;

  /// No description provided for @roleExtent.
  ///
  /// In fr, this message translates to:
  /// **'S\'applique à'**
  String get roleExtent;

  /// No description provided for @roleDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get roleDisabled;

  /// No description provided for @roleDisabledHint.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée : ses droits sont suspendus. Ils reviennent si elle est réactivée.'**
  String get roleDisabledHint;

  /// No description provided for @roleDisable.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get roleDisable;

  /// No description provided for @roleEnable.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get roleEnable;

  /// No description provided for @roleDisableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver « {name} » ?'**
  String roleDisableTitle(String name);

  /// No description provided for @roleDisableNobody.
  ///
  /// In fr, this message translates to:
  /// **'Personne ne la porte. Elle ne sera plus proposée.'**
  String get roleDisableNobody;

  /// No description provided for @roleDisableHolders.
  ///
  /// In fr, this message translates to:
  /// **'{names} : ces droits s\'arrêtent aussitôt. Ils reviennent si vous réactivez cette responsabilité.'**
  String roleDisableHolders(String names);

  /// No description provided for @failureLeaderNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne n\'a pas encore de compte. Envoyez-lui d\'abord une invitation.'**
  String get failureLeaderNoAccount;

  /// No description provided for @failureGroupNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un groupe porte déjà ce nom.'**
  String get failureGroupNameTaken;

  /// No description provided for @failureRoleNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Une responsabilité porte déjà ce nom.'**
  String get failureRoleNameTaken;

  /// No description provided for @failureRoleDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Cette responsabilité est désactivée. Réactivez-la d\'abord.'**
  String get failureRoleDisabled;

  /// No description provided for @failureRoleWholeCompany.
  ///
  /// In fr, this message translates to:
  /// **'Un de ces droits vaut pour toute l\'entreprise : il ne se donne pas sur un groupe.'**
  String get failureRoleWholeCompany;

  /// No description provided for @auditActRoleTypeCreated.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilité créée'**
  String get auditActRoleTypeCreated;

  /// No description provided for @auditActRoleTypeChanged.
  ///
  /// In fr, this message translates to:
  /// **'Droits d\'une responsabilité modifiés'**
  String get auditActRoleTypeChanged;

  /// No description provided for @auditActRoleTypeDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilité désactivée'**
  String get auditActRoleTypeDisabled;

  /// No description provided for @auditActRoleTypeEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilité réactivée'**
  String get auditActRoleTypeEnabled;

  /// No description provided for @auditActGroupCreated.
  ///
  /// In fr, this message translates to:
  /// **'Groupe créé'**
  String get auditActGroupCreated;

  /// No description provided for @auditActGroupChanged.
  ///
  /// In fr, this message translates to:
  /// **'Groupe modifié'**
  String get auditActGroupChanged;

  /// No description provided for @auditActGroupArchived.
  ///
  /// In fr, this message translates to:
  /// **'Groupe fermé'**
  String get auditActGroupArchived;

  /// No description provided for @auditActGroupLeaderAdded.
  ///
  /// In fr, this message translates to:
  /// **'Chef d\'équipe nommé'**
  String get auditActGroupLeaderAdded;

  /// No description provided for @auditActGroupLeaderRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Chef d\'équipe retiré'**
  String get auditActGroupLeaderRemoved;

  /// No description provided for @roleHrHint.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateurs, heures, congés et clôture du mois. Ne voit pas les salaires.'**
  String get roleHrHint;

  /// No description provided for @rolePayrollHint.
  ///
  /// In fr, this message translates to:
  /// **'Voit et fixe les rémunérations, prépare la paie. Ne valide pas les montants définitifs.'**
  String get rolePayrollHint;

  /// No description provided for @roleFinanceHint.
  ///
  /// In fr, this message translates to:
  /// **'Voit et fixe les rémunérations, valide les montants définitifs, gère l\'abonnement Jobely.'**
  String get roleFinanceHint;

  /// No description provided for @employeeRolesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilités'**
  String get employeeRolesTitle;

  /// No description provided for @employeeRolesNote.
  ///
  /// In fr, this message translates to:
  /// **'L\'effet est immédiat. Cette personne garde ses droits de collaborateur.'**
  String get employeeRolesNote;

  /// No description provided for @failureOwnerHasAllRights.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire a déjà tous les droits.'**
  String get failureOwnerHasAllRights;

  /// No description provided for @confirmPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre mot de passe'**
  String get confirmPasswordTitle;

  /// No description provided for @confirmPasswordMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est protégée. Il ne vous sera plus demandé pendant 10 minutes.'**
  String get confirmPasswordMessage;

  /// No description provided for @compensationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rémunérations'**
  String get compensationsTitle;

  /// No description provided for @compensationsUndefined.
  ///
  /// In fr, this message translates to:
  /// **'À définir, si besoin'**
  String get compensationsUndefined;

  /// No description provided for @compensationsUndefinedHint.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est obligatoire : sans rémunération, une personne n\'apparaît pas dans la paie.'**
  String get compensationsUndefinedHint;

  /// No description provided for @compensationsNote.
  ///
  /// In fr, this message translates to:
  /// **'Les montants ne s\'affichent qu\'en ouvrant une fiche, et chaque consultation est journalisée.'**
  String get compensationsNote;

  /// No description provided for @compensationNote.
  ///
  /// In fr, this message translates to:
  /// **'Chaque consultation est journalisée. Jobely ne verse aucun argent : votre entreprise paie elle-même.'**
  String get compensationNote;

  /// No description provided for @compensationOwn.
  ///
  /// In fr, this message translates to:
  /// **'Votre propre rémunération doit être fixée par quelqu\'un d\'autre.'**
  String get compensationOwn;

  /// No description provided for @compensationEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rémunération'**
  String get compensationEmpty;

  /// No description provided for @compensationEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Salaire, heures, journées, missions ou bénévolat : choisissez ce qui correspond à cette personne.'**
  String get compensationEmptyHint;

  /// No description provided for @compensationAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une rémunération'**
  String get compensationAdd;

  /// No description provided for @compensationChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer le montant'**
  String get compensationChange;

  /// No description provided for @compensationEnd.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get compensationEnd;

  /// No description provided for @compensationEnded.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get compensationEnded;

  /// No description provided for @compensationCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Saisie par erreur, jamais appliquée'**
  String get compensationCancelled;

  /// No description provided for @compensationEndTitle.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter cette rémunération'**
  String get compensationEndTitle;

  /// No description provided for @compensationLastDay.
  ///
  /// In fr, this message translates to:
  /// **'Dernier jour compris'**
  String get compensationLastDay;

  /// No description provided for @compensationMistake.
  ///
  /// In fr, this message translates to:
  /// **'Saisie par erreur'**
  String get compensationMistake;

  /// No description provided for @compensationMistakeHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle ne comptera pour aucun jour.'**
  String get compensationMistakeHint;

  /// No description provided for @compensationCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette saisie'**
  String get compensationCancelAction;

  /// No description provided for @compensationEndNote.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est supprimé : elle reste visible dans l\'historique.'**
  String get compensationEndNote;

  /// No description provided for @compensationHideHistory.
  ///
  /// In fr, this message translates to:
  /// **'Masquer l\'historique'**
  String get compensationHideHistory;

  /// No description provided for @compensationType.
  ///
  /// In fr, this message translates to:
  /// **'Façon d\'être payé'**
  String get compensationType;

  /// No description provided for @compensationEffective.
  ///
  /// In fr, this message translates to:
  /// **'À partir du'**
  String get compensationEffective;

  /// No description provided for @compensationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Précision (facultatif)'**
  String get compensationLabel;

  /// No description provided for @compensationLabelHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : chantier de Kara'**
  String get compensationLabelHint;

  /// No description provided for @compensationReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (facultatif)'**
  String get compensationReason;

  /// No description provided for @failureCompensationEnded.
  ///
  /// In fr, this message translates to:
  /// **'Cette rémunération est arrêtée : ajoutez-en une nouvelle.'**
  String get failureCompensationEnded;

  /// No description provided for @failureBeforeStart.
  ///
  /// In fr, this message translates to:
  /// **'Cette date précède le début de la rémunération.'**
  String get failureBeforeStart;

  /// No description provided for @payTypeMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Salaire mensuel'**
  String get payTypeMonthly;

  /// No description provided for @payTypeMonthlyHint.
  ///
  /// In fr, this message translates to:
  /// **'Le même montant chaque mois, sans compter les heures.'**
  String get payTypeMonthlyHint;

  /// No description provided for @payTypeHourly.
  ///
  /// In fr, this message translates to:
  /// **'À l\'heure'**
  String get payTypeHourly;

  /// No description provided for @payTypeHourlyHint.
  ///
  /// In fr, this message translates to:
  /// **'Calculé à partir des heures validées du mois.'**
  String get payTypeHourlyHint;

  /// No description provided for @payTypeDaily.
  ///
  /// In fr, this message translates to:
  /// **'À la journée'**
  String get payTypeDaily;

  /// No description provided for @payTypeDailyHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous indiquerez le nombre de jours chaque mois.'**
  String get payTypeDailyHint;

  /// No description provided for @payTypeMission.
  ///
  /// In fr, this message translates to:
  /// **'À la mission'**
  String get payTypeMission;

  /// No description provided for @payTypeMissionHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous indiquerez le nombre de missions chaque mois.'**
  String get payTypeMissionHint;

  /// No description provided for @payTypeFixed.
  ///
  /// In fr, this message translates to:
  /// **'Forfait'**
  String get payTypeFixed;

  /// No description provided for @payTypeFixedHint.
  ///
  /// In fr, this message translates to:
  /// **'Un montant total convenu, versé quand vous le décidez.'**
  String get payTypeFixedHint;

  /// No description provided for @payTypeStipend.
  ///
  /// In fr, this message translates to:
  /// **'Indemnité'**
  String get payTypeStipend;

  /// No description provided for @payTypeStipendHint.
  ///
  /// In fr, this message translates to:
  /// **'Un montant mensuel, par exemple pour un stagiaire ou un bénévole.'**
  String get payTypeStipendHint;

  /// No description provided for @payTypeVolunteer.
  ///
  /// In fr, this message translates to:
  /// **'Bénévole'**
  String get payTypeVolunteer;

  /// No description provided for @payTypeVolunteerHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucun montant. Ses heures et absences peuvent quand même être suivies.'**
  String get payTypeVolunteerHint;

  /// No description provided for @payPerMonth.
  ///
  /// In fr, this message translates to:
  /// **'{amount} par mois'**
  String payPerMonth(String amount);

  /// No description provided for @payPerHour.
  ///
  /// In fr, this message translates to:
  /// **'{amount} par heure'**
  String payPerHour(String amount);

  /// No description provided for @payPerDay.
  ///
  /// In fr, this message translates to:
  /// **'{amount} par jour'**
  String payPerDay(String amount);

  /// No description provided for @payPerMission.
  ///
  /// In fr, this message translates to:
  /// **'{amount} par mission'**
  String payPerMission(String amount);

  /// No description provided for @payInTotal.
  ///
  /// In fr, this message translates to:
  /// **'{amount} au total'**
  String payInTotal(String amount);

  /// No description provided for @compensationSince.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le {date}'**
  String compensationSince(String date);

  /// No description provided for @compensationFrom.
  ///
  /// In fr, this message translates to:
  /// **'À partir du {date}'**
  String compensationFrom(String date);

  /// No description provided for @compensationEndedOn.
  ///
  /// In fr, this message translates to:
  /// **'Terminée le {date}'**
  String compensationEndedOn(String date);

  /// No description provided for @compensationNext.
  ///
  /// In fr, this message translates to:
  /// **'{amount} à partir du {date}'**
  String compensationNext(String amount, String date);

  /// No description provided for @compensationAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant ({currency})'**
  String compensationAmount(String currency);

  /// No description provided for @compensationHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique ({count})'**
  String compensationHistory(int count);

  /// No description provided for @payTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total à payer'**
  String get payTotal;

  /// No description provided for @payEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Estimation'**
  String get payEstimate;

  /// No description provided for @payRecap.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif de paie'**
  String get payRecap;

  /// No description provided for @payOwnEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune paie validée'**
  String get payOwnEmpty;

  /// No description provided for @payOwnEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre paie apparaîtra ici une fois validée par votre entreprise.'**
  String get payOwnEmptyHint;

  /// No description provided for @payOwnValidatedOn.
  ///
  /// In fr, this message translates to:
  /// **'Validée le {date}'**
  String payOwnValidatedOn(String date);

  /// No description provided for @payMonthTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paie du mois'**
  String get payMonthTitle;

  /// No description provided for @payMonthNotEnded.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois n\'est pas terminé : les montants peuvent encore changer.'**
  String get payMonthNotEnded;

  /// No description provided for @payHoursNotClosed.
  ///
  /// In fr, this message translates to:
  /// **'Les heures de ce mois ne sont pas clôturées. Vous pouvez valider quand même : un écart sera proposé le mois suivant.'**
  String get payHoursNotClosed;

  /// No description provided for @payMonthEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à payer ce mois-ci'**
  String get payMonthEmpty;

  /// No description provided for @payMonthEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Les personnes ayant une rémunération apparaissent ici.'**
  String get payMonthEmptyHint;

  /// No description provided for @payMonthTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total du mois'**
  String get payMonthTotal;

  /// No description provided for @payMonthValidated.
  ///
  /// In fr, this message translates to:
  /// **'Paies validées'**
  String get payMonthValidated;

  /// No description provided for @payMonthProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total}'**
  String payMonthProgress(int done, int total);

  /// No description provided for @payMonthOthers.
  ///
  /// In fr, this message translates to:
  /// **'Rien à payer'**
  String get payMonthOthers;

  /// No description provided for @payMonthOthersHint.
  ///
  /// In fr, this message translates to:
  /// **'Bénévoles, forfaits sans versement ce mois-ci, personnes sans rémunération. Ouvrez une fiche pour ajouter une prime ou des frais.'**
  String get payMonthOthersHint;

  /// No description provided for @payStatusOpen.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get payStatusOpen;

  /// No description provided for @payStatusReady.
  ///
  /// In fr, this message translates to:
  /// **'Prête'**
  String get payStatusReady;

  /// No description provided for @payStatusOutdated.
  ///
  /// In fr, this message translates to:
  /// **'À revoir'**
  String get payStatusOutdated;

  /// No description provided for @payStatusIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'À compléter'**
  String get payStatusIncomplete;

  /// No description provided for @payStatusValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get payStatusValidated;

  /// No description provided for @payValidate.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Valider 1 paie} other{Valider {count} paies}}'**
  String payValidate(int count);

  /// No description provided for @payPrepare.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Signaler 1 paie comme prête} other{Signaler {count} paies comme prêtes}}'**
  String payPrepare(int count);

  /// No description provided for @payValidateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider {count} paies ?'**
  String payValidateTitle(int count);

  /// No description provided for @payValidateOneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider la paie de {name} ?'**
  String payValidateOneTitle(String name);

  /// No description provided for @payValidateMessage.
  ///
  /// In fr, this message translates to:
  /// **'{month}, total : {amount}.\n\nUne paie validée ne change plus et la personne peut la consulter. Une erreur se corrige le mois suivant. Aucun argent n\'est versé par Jobely.'**
  String payValidateMessage(String amount, String month);

  /// No description provided for @payValidateConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get payValidateConfirm;

  /// No description provided for @payAlertQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Une quantité ou des heures restent à saisir.'**
  String get payAlertQuantity;

  /// No description provided for @payAlertSeveralHourly.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs rémunérations à l\'heure : répartissez les heures.'**
  String get payAlertSeveralHourly;

  /// No description provided for @payAlertNoHours.
  ///
  /// In fr, this message translates to:
  /// **'Aucune heure validée ce mois-ci.'**
  String get payAlertNoHours;

  /// No description provided for @payAlertHoursPending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une déclaration d\'heures n\'est pas validée.} other{{count} déclarations d\'heures ne sont pas validées.}}'**
  String payAlertHoursPending(int count);

  /// No description provided for @payAlertLeavePending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une demande d\'absence est en attente.} other{{count} demandes d\'absence sont en attente.}}'**
  String payAlertLeavePending(int count);

  /// No description provided for @payAlertOvertime.
  ///
  /// In fr, this message translates to:
  /// **'{duration} au-delà de la semaine habituelle, sans majoration calculée.'**
  String payAlertOvertime(String duration);

  /// No description provided for @payAlertFixedExceeded.
  ///
  /// In fr, this message translates to:
  /// **'Le forfait convenu est dépassé.'**
  String get payAlertFixedExceeded;

  /// No description provided for @payAlertNegative.
  ///
  /// In fr, this message translates to:
  /// **'Les retenues dépassent ce qui est dû.'**
  String get payAlertNegative;

  /// No description provided for @payAlertChangedSince.
  ///
  /// In fr, this message translates to:
  /// **'Des données ont changé depuis la validation.'**
  String get payAlertChangedSince;

  /// No description provided for @payGap.
  ///
  /// In fr, this message translates to:
  /// **'Des données ont changé depuis la validation : un écart de {amount} sera proposé sur un mois suivant.'**
  String payGap(String amount);

  /// No description provided for @payOutdated.
  ///
  /// In fr, this message translates to:
  /// **'Des données ont changé depuis la préparation : relisez cette paie, puis signalez-la de nouveau.'**
  String get payOutdated;

  /// No description provided for @payReadOnly.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez consulter cette paie, pas la modifier.'**
  String get payReadOnly;

  /// No description provided for @paySheetEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à payer ce mois-ci'**
  String get paySheetEmpty;

  /// No description provided for @paySheetEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez ajouter une prime ou un remboursement de frais.'**
  String get paySheetEmptyHint;

  /// No description provided for @paySheetCompensation.
  ///
  /// In fr, this message translates to:
  /// **'Voir la rémunération'**
  String get paySheetCompensation;

  /// No description provided for @payPreparedBy.
  ///
  /// In fr, this message translates to:
  /// **'Signalée prête par {name} le {date}.'**
  String payPreparedBy(String name, String date);

  /// No description provided for @payValidatedBy.
  ///
  /// In fr, this message translates to:
  /// **'Validée par {name} le {date}.'**
  String payValidatedBy(String name, String date);

  /// No description provided for @payValidatedNote.
  ///
  /// In fr, this message translates to:
  /// **'Une paie validée ne change plus. Une erreur se corrige le mois suivant.'**
  String get payValidatedNote;

  /// No description provided for @payLineAbsence.
  ///
  /// In fr, this message translates to:
  /// **'Absence non payée'**
  String get payLineAbsence;

  /// No description provided for @payLineOvertime.
  ///
  /// In fr, this message translates to:
  /// **'Heures supplémentaires'**
  String get payLineOvertime;

  /// No description provided for @payLineAdjustment.
  ///
  /// In fr, this message translates to:
  /// **'Régularisation'**
  String get payLineAdjustment;

  /// No description provided for @payLineAdjustmentOf.
  ///
  /// In fr, this message translates to:
  /// **'Régularisation : {month}'**
  String payLineAdjustmentOf(String month);

  /// No description provided for @payLineToFill.
  ///
  /// In fr, this message translates to:
  /// **'À saisir'**
  String get payLineToFill;

  /// No description provided for @payLineChanged.
  ///
  /// In fr, this message translates to:
  /// **'Modifié · calculé : {amount}'**
  String payLineChanged(String amount);

  /// No description provided for @payLineDismissed.
  ///
  /// In fr, this message translates to:
  /// **'Écart de {amount} écarté'**
  String payLineDismissed(String amount);

  /// No description provided for @payPercentMore.
  ///
  /// In fr, this message translates to:
  /// **'majoration de {percent} %'**
  String payPercentMore(String percent);

  /// No description provided for @payMissions.
  ///
  /// In fr, this message translates to:
  /// **'Missions : {count}'**
  String payMissions(String count);

  /// No description provided for @payAbsenceDays.
  ///
  /// In fr, this message translates to:
  /// **'{days} sur {total} jours travaillés'**
  String payAbsenceDays(String days, String total);

  /// No description provided for @payProrata.
  ///
  /// In fr, this message translates to:
  /// **'{days} sur {total} jours travaillés · {amount} pour un mois complet'**
  String payProrata(String days, String total, String amount);

  /// No description provided for @payFixedProgress.
  ///
  /// In fr, this message translates to:
  /// **'Convenu : {agreed} · déjà validé : {paid}'**
  String payFixedProgress(String agreed, String paid);

  /// No description provided for @payLineDays.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de jours'**
  String get payLineDays;

  /// No description provided for @payLineMissions.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de missions'**
  String get payLineMissions;

  /// No description provided for @payLineHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get payLineHours;

  /// No description provided for @payLineMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes'**
  String get payLineMinutes;

  /// No description provided for @payLineZeroHint.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez 0 pour ne rien payer sur cette ligne.'**
  String get payLineZeroHint;

  /// No description provided for @payLineFixedHint.
  ///
  /// In fr, this message translates to:
  /// **'Montant à verser ce mois-ci, 0 pour rien.'**
  String get payLineFixedHint;

  /// No description provided for @payLineAbsenceHint.
  ///
  /// In fr, this message translates to:
  /// **'Montant à retirer, sans signe. Saisissez 0 pour ne rien retirer.'**
  String get payLineAbsenceHint;

  /// No description provided for @payReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Le motif reste interne : la personne ne le voit pas.'**
  String get payReasonHint;

  /// No description provided for @payLineReset.
  ///
  /// In fr, this message translates to:
  /// **'Revenir au calcul : {amount}'**
  String payLineReset(String amount);

  /// No description provided for @payLineErase.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la saisie'**
  String get payLineErase;

  /// No description provided for @payLineRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette ligne'**
  String get payLineRemove;

  /// No description provided for @payAdjustmentHint.
  ///
  /// In fr, this message translates to:
  /// **'Des données de ce mois ont changé après sa validation. L\'écart est réglé ici, sauf si vous l\'écartez.'**
  String get payAdjustmentHint;

  /// No description provided for @payAdjustmentDismissed.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez écarté cet écart : il ne sera plus proposé.'**
  String get payAdjustmentDismissed;

  /// No description provided for @payAdjustmentDismiss.
  ///
  /// In fr, this message translates to:
  /// **'Écarter cet écart'**
  String get payAdjustmentDismiss;

  /// No description provided for @payAdjustmentRestore.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre cet écart'**
  String get payAdjustmentRestore;

  /// No description provided for @payExtraAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ligne'**
  String get payExtraAdd;

  /// No description provided for @payExtraKind.
  ///
  /// In fr, this message translates to:
  /// **'Type de ligne'**
  String get payExtraKind;

  /// No description provided for @payExtraBonus.
  ///
  /// In fr, this message translates to:
  /// **'Prime'**
  String get payExtraBonus;

  /// No description provided for @payExtraReimbursement.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement de frais'**
  String get payExtraReimbursement;

  /// No description provided for @payExtraAdvance.
  ///
  /// In fr, this message translates to:
  /// **'Avance déjà versée'**
  String get payExtraAdvance;

  /// No description provided for @payExtraDeduction.
  ///
  /// In fr, this message translates to:
  /// **'Retenue'**
  String get payExtraDeduction;

  /// No description provided for @payExtraBonusHint.
  ///
  /// In fr, this message translates to:
  /// **'S\'ajoute au total.'**
  String get payExtraBonusHint;

  /// No description provided for @payExtraReimbursementHint.
  ///
  /// In fr, this message translates to:
  /// **'S\'ajoute au total : de l\'argent avancé par la personne.'**
  String get payExtraReimbursementHint;

  /// No description provided for @payExtraAdvanceHint.
  ///
  /// In fr, this message translates to:
  /// **'Se retire du total : la personne l\'a déjà reçue.'**
  String get payExtraAdvanceHint;

  /// No description provided for @payExtraDeductionHint.
  ///
  /// In fr, this message translates to:
  /// **'Se retire du total. Vérifiez qu\'elle est permise par la loi et le contrat.'**
  String get payExtraDeductionHint;

  /// No description provided for @payExtraLabel.
  ///
  /// In fr, this message translates to:
  /// **'Intitulé'**
  String get payExtraLabel;

  /// No description provided for @payExtraLabelHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : prime de fin d\'année'**
  String get payExtraLabelHint;

  /// No description provided for @payExtraVisible.
  ///
  /// In fr, this message translates to:
  /// **'La personne verra cet intitulé.'**
  String get payExtraVisible;

  /// No description provided for @payExtraConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get payExtraConfirm;

  /// No description provided for @paySettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages de la paie'**
  String get paySettingsTitle;

  /// No description provided for @paySettingsEstimate.
  ///
  /// In fr, this message translates to:
  /// **'Montrer une estimation'**
  String get paySettingsEstimate;

  /// No description provided for @paySettingsEstimateHint.
  ///
  /// In fr, this message translates to:
  /// **'Chacun voit une estimation de sa paie du mois en cours, avant validation.'**
  String get paySettingsEstimateHint;

  /// No description provided for @paySettingsFourEyes.
  ///
  /// In fr, this message translates to:
  /// **'Double validation'**
  String get paySettingsFourEyes;

  /// No description provided for @paySettingsFourEyesHint.
  ///
  /// In fr, this message translates to:
  /// **'Une personne prépare, une autre valide.'**
  String get paySettingsFourEyesHint;

  /// No description provided for @paySettingsFourEyesOwner.
  ///
  /// In fr, this message translates to:
  /// **'Une personne prépare, une autre valide. Seul le propriétaire peut changer ce choix.'**
  String get paySettingsFourEyesOwner;

  /// No description provided for @paySettingsWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Heures habituelles par semaine'**
  String get paySettingsWeekly;

  /// No description provided for @paySettingsWeeklyHint.
  ///
  /// In fr, this message translates to:
  /// **'Au-delà, les heures sont signalées comme supplémentaires.'**
  String get paySettingsWeeklyHint;

  /// No description provided for @paySettingsPercent.
  ///
  /// In fr, this message translates to:
  /// **'Majoration des heures supplémentaires, en % (facultatif)'**
  String get paySettingsPercent;

  /// No description provided for @paySettingsPercentHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour qu\'elles soient seulement signalées. Elle s\'applique aux personnes payées à l\'heure.'**
  String get paySettingsPercentHint;

  /// No description provided for @paySettingsInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les nombres saisis : 1 à 168 heures, 0 à 500 %.'**
  String get paySettingsInvalid;

  /// No description provided for @paySettingsNote.
  ///
  /// In fr, this message translates to:
  /// **'Ces réglages ne changent pas les paies déjà validées.'**
  String get paySettingsNote;

  /// No description provided for @failurePayValidated.
  ///
  /// In fr, this message translates to:
  /// **'Cette paie est déjà validée : elle ne change plus.'**
  String get failurePayValidated;

  /// No description provided for @failurePayChanged.
  ///
  /// In fr, this message translates to:
  /// **'Des données viennent de changer. Relisez la paie, puis validez de nouveau.'**
  String get failurePayChanged;

  /// No description provided for @failurePayIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Il reste des éléments à compléter avant de valider.'**
  String get failurePayIncomplete;

  /// No description provided for @failurePayNotPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Cette paie doit d\'abord être signalée comme prête.'**
  String get failurePayNotPrepared;

  /// No description provided for @failurePaySecondPerson.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez préparé cette paie : une autre personne doit la valider.'**
  String get failurePaySecondPerson;

  /// No description provided for @failurePayTooManyLines.
  ///
  /// In fr, this message translates to:
  /// **'Trop de lignes ajoutées ce mois-ci.'**
  String get failurePayTooManyLines;

  /// No description provided for @payValidateThis.
  ///
  /// In fr, this message translates to:
  /// **'Valider cette paie'**
  String get payValidateThis;

  /// No description provided for @payPrepareThis.
  ///
  /// In fr, this message translates to:
  /// **'Signaler comme prête'**
  String get payPrepareThis;

  /// No description provided for @payWaitingOther.
  ///
  /// In fr, this message translates to:
  /// **'Une autre personne autorisée doit maintenant valider les paies prêtes.'**
  String get payWaitingOther;

  /// No description provided for @payLineCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Montant actuel : {amount}'**
  String payLineCurrent(String amount);

  /// No description provided for @payOwnTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get payOwnTotal;

  /// No description provided for @contributionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations'**
  String get contributionsTitle;

  /// No description provided for @contributionsNote.
  ///
  /// In fr, this message translates to:
  /// **'Jobely ne fournit aucun taux : saisissez ceux de votre pays, vérifiés auprès de votre caisse ou de votre comptable.'**
  String get contributionsNote;

  /// No description provided for @contributionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune cotisation'**
  String get contributionsEmpty;

  /// No description provided for @contributionsEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est obligatoire. Créez celles que votre entreprise retient ou paie.'**
  String get contributionsEmptyHint;

  /// No description provided for @contributionsStopped.
  ///
  /// In fr, this message translates to:
  /// **'Arrêtées'**
  String get contributionsStopped;

  /// No description provided for @contributionAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une cotisation'**
  String get contributionAdd;

  /// No description provided for @contributionChange.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get contributionChange;

  /// No description provided for @contributionEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateur : {value}'**
  String contributionEmployee(String value);

  /// No description provided for @contributionEmployer.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise : {value}'**
  String contributionEmployer(String value);

  /// No description provided for @contributionPercent.
  ///
  /// In fr, this message translates to:
  /// **'{value} %'**
  String contributionPercent(String value);

  /// No description provided for @contributionOn.
  ///
  /// In fr, this message translates to:
  /// **'Sur : {types}'**
  String contributionOn(String types);

  /// No description provided for @contributionBonuses.
  ///
  /// In fr, this message translates to:
  /// **'primes'**
  String get contributionBonuses;

  /// No description provided for @contributionCeilingOf.
  ///
  /// In fr, this message translates to:
  /// **'Plafond : {amount} par mois'**
  String contributionCeilingOf(String amount);

  /// No description provided for @contributionExcept.
  ///
  /// In fr, this message translates to:
  /// **'Sauf : {names}'**
  String contributionExcept(String names);

  /// No description provided for @contributionSince.
  ///
  /// In fr, this message translates to:
  /// **'Appliquée depuis : {month}'**
  String contributionSince(String month);

  /// No description provided for @contributionFrom.
  ///
  /// In fr, this message translates to:
  /// **'À partir de : {month}'**
  String contributionFrom(String month);

  /// No description provided for @contributionStoppedFrom.
  ///
  /// In fr, this message translates to:
  /// **'Ne s\'applique plus à partir de : {month}'**
  String contributionStoppedFrom(String month);

  /// No description provided for @contributionEndTitle.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter cette cotisation'**
  String get contributionEndTitle;

  /// No description provided for @contributionEndMonth.
  ///
  /// In fr, this message translates to:
  /// **'Premier mois où elle ne s\'applique plus'**
  String get contributionEndMonth;

  /// No description provided for @contributionMistakeHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle ne comptera pour aucun mois.'**
  String get contributionMistakeHint;

  /// No description provided for @contributionEndNote.
  ///
  /// In fr, this message translates to:
  /// **'L\'arrêt est définitif, mais rien n\'est supprimé. Les paies déjà validées ne changent pas.'**
  String get contributionEndNote;

  /// No description provided for @contributionName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la cotisation'**
  String get contributionName;

  /// No description provided for @contributionNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : caisse de retraite'**
  String get contributionNameHint;

  /// No description provided for @contributionModePercent.
  ///
  /// In fr, this message translates to:
  /// **'Pourcentage'**
  String get contributionModePercent;

  /// No description provided for @contributionModeFixed.
  ///
  /// In fr, this message translates to:
  /// **'Montant fixe'**
  String get contributionModeFixed;

  /// No description provided for @contributionModePercentHint.
  ///
  /// In fr, this message translates to:
  /// **'Calculée sur la rémunération du mois.'**
  String get contributionModePercentHint;

  /// No description provided for @contributionModeFixedHint.
  ///
  /// In fr, this message translates to:
  /// **'Le même montant chaque mois, pour chaque personne concernée.'**
  String get contributionModeFixedHint;

  /// No description provided for @contributionShareEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Part retenue au collaborateur'**
  String get contributionShareEmployee;

  /// No description provided for @contributionShareEmployer.
  ///
  /// In fr, this message translates to:
  /// **'Part payée par l\'entreprise'**
  String get contributionShareEmployer;

  /// No description provided for @contributionShareHint.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez au moins une des deux parts.'**
  String get contributionShareHint;

  /// No description provided for @contributionCeiling.
  ///
  /// In fr, this message translates to:
  /// **'Plafond mensuel, facultatif'**
  String get contributionCeiling;

  /// No description provided for @contributionCeilingHint.
  ///
  /// In fr, this message translates to:
  /// **'Au-delà de ce montant de rémunération, rien de plus n\'est dû.'**
  String get contributionCeilingHint;

  /// No description provided for @contributionAppliesTo.
  ///
  /// In fr, this message translates to:
  /// **'Rémunérations concernées'**
  String get contributionAppliesTo;

  /// No description provided for @contributionIncludeBonuses.
  ///
  /// In fr, this message translates to:
  /// **'Compter aussi les primes'**
  String get contributionIncludeBonuses;

  /// No description provided for @contributionIncludeBonusesHint.
  ///
  /// In fr, this message translates to:
  /// **'Seulement pour une personne qui a déjà une rémunération concernée.'**
  String get contributionIncludeBonusesHint;

  /// No description provided for @contributionBaseHint.
  ///
  /// In fr, this message translates to:
  /// **'Le calcul tient compte des heures supplémentaires et des absences non payées, jamais des remboursements, avances ou retenues.'**
  String get contributionBaseHint;

  /// No description provided for @contributionTypesRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un type de rémunération.'**
  String get contributionTypesRequired;

  /// No description provided for @contributionExcluded.
  ///
  /// In fr, this message translates to:
  /// **'Personnes non concernées'**
  String get contributionExcluded;

  /// No description provided for @contributionExcludedHint.
  ///
  /// In fr, this message translates to:
  /// **'Cochez les personnes à qui cette cotisation ne s\'applique pas.'**
  String get contributionExcludedHint;

  /// No description provided for @contributionExcludedNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune : elle s\'applique à tous ceux qui ont une rémunération concernée.'**
  String get contributionExcludedNone;

  /// No description provided for @contributionOwnExclusion.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire peut vous retirer d\'une cotisation.'**
  String get contributionOwnExclusion;

  /// No description provided for @contributionFirstMonth.
  ///
  /// In fr, this message translates to:
  /// **'À partir de la paie de'**
  String get contributionFirstMonth;

  /// No description provided for @contributionFirstMonthHint.
  ///
  /// In fr, this message translates to:
  /// **'Les paies déjà validées gardent leurs cotisations. Pour en corriger une, modifiez la ligne de cotisation d\'un mois suivant.'**
  String get contributionFirstMonthHint;

  /// No description provided for @failureContributionEnded.
  ///
  /// In fr, this message translates to:
  /// **'Cette cotisation est arrêtée.'**
  String get failureContributionEnded;

  /// No description provided for @failureContributionNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Une cotisation en cours porte déjà ce nom.'**
  String get failureContributionNameTaken;

  /// No description provided for @validationPercentInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entre 0 et 100, 3 décimales au plus.'**
  String get validationPercentInvalid;

  /// No description provided for @validationNameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Lettres, chiffres et ponctuation simple.'**
  String get validationNameInvalid;

  /// No description provided for @payLineContribution.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation'**
  String get payLineContribution;

  /// No description provided for @payPercentOf.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % de {amount}'**
  String payPercentOf(String percent, String amount);

  /// No description provided for @payAdjustmentEmployee.
  ///
  /// In fr, this message translates to:
  /// **'Dont cotisations retenues : {amount}'**
  String payAdjustmentEmployee(String amount);

  /// No description provided for @payAdjustmentEmployer.
  ///
  /// In fr, this message translates to:
  /// **'Part de l\'entreprise, en plus : {amount}'**
  String payAdjustmentEmployer(String amount);

  /// No description provided for @payLineEmployerHint.
  ///
  /// In fr, this message translates to:
  /// **'Montant à la charge de l\'entreprise, 0 pour rien.'**
  String get payLineEmployerHint;

  /// No description provided for @payEmployerTitle.
  ///
  /// In fr, this message translates to:
  /// **'À la charge de l\'entreprise'**
  String get payEmployerTitle;

  /// No description provided for @payEmployerHint.
  ///
  /// In fr, this message translates to:
  /// **'{amount} en plus du total à payer. La personne ne voit pas cette partie.'**
  String payEmployerHint(String amount);

  /// No description provided for @payContributionsDue.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations à reverser'**
  String get payContributionsDue;

  /// No description provided for @payContributionsDueHint.
  ///
  /// In fr, this message translates to:
  /// **'Calculées sur les paies affichées, validées ou non. Jobely ne déclare et ne verse rien aux caisses.'**
  String get payContributionsDueHint;

  /// No description provided for @payContributionsAdjusted.
  ///
  /// In fr, this message translates to:
  /// **'Régularisations'**
  String get payContributionsAdjusted;

  /// No description provided for @payContributionsWithheld.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateurs : {amount}'**
  String payContributionsWithheld(String amount);

  /// No description provided for @payStatusToPay.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get payStatusToPay;

  /// No description provided for @payStatusPartial.
  ///
  /// In fr, this message translates to:
  /// **'Payée en partie'**
  String get payStatusPartial;

  /// No description provided for @payStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get payStatusPaid;

  /// No description provided for @payMonthPaid.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get payMonthPaid;

  /// No description provided for @payMonthRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste à verser'**
  String get payMonthRemaining;

  /// No description provided for @payoutsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Versements'**
  String get payoutsTitle;

  /// No description provided for @payoutsNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun versement noté à ce jour.'**
  String get payoutsNone;

  /// No description provided for @payoutAllPaid.
  ///
  /// In fr, this message translates to:
  /// **'Tout a été versé.'**
  String get payoutAllPaid;

  /// No description provided for @payoutRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste à verser : {amount}'**
  String payoutRemaining(String amount);

  /// No description provided for @payoutAdd.
  ///
  /// In fr, this message translates to:
  /// **'Noter un versement'**
  String get payoutAdd;

  /// No description provided for @payoutAddSeveral.
  ///
  /// In fr, this message translates to:
  /// **'Noter les versements'**
  String get payoutAddSeveral;

  /// No description provided for @payoutHint.
  ///
  /// In fr, this message translates to:
  /// **'Jobely n\'envoie pas d\'argent : notez ici ce que votre entreprise a déjà versé.'**
  String get payoutHint;

  /// No description provided for @payoutTooMuch.
  ///
  /// In fr, this message translates to:
  /// **'Au plus {amount}. Un surplus se note comme avance sur la paie du mois suivant.'**
  String payoutTooMuch(String amount);

  /// No description provided for @payoutTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {amount}'**
  String payoutTotal(String amount);

  /// No description provided for @payoutDate.
  ///
  /// In fr, this message translates to:
  /// **'Date du versement'**
  String get payoutDate;

  /// No description provided for @payoutMethod.
  ///
  /// In fr, this message translates to:
  /// **'Moyen de paiement'**
  String get payoutMethod;

  /// No description provided for @payoutMethodHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get payoutMethodHint;

  /// No description provided for @payoutCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get payoutCash;

  /// No description provided for @payoutBankTransfer.
  ///
  /// In fr, this message translates to:
  /// **'Virement'**
  String get payoutBankTransfer;

  /// No description provided for @payoutMobileMoney.
  ///
  /// In fr, this message translates to:
  /// **'Mobile money'**
  String get payoutMobileMoney;

  /// No description provided for @payoutCheque.
  ///
  /// In fr, this message translates to:
  /// **'Chèque'**
  String get payoutCheque;

  /// No description provided for @payoutOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get payoutOther;

  /// No description provided for @payoutReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence (facultatif)'**
  String get payoutReference;

  /// No description provided for @payoutVisible.
  ///
  /// In fr, this message translates to:
  /// **'La personne verra la date, le montant, le moyen et la référence.'**
  String get payoutVisible;

  /// No description provided for @payoutConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Noter comme versé'**
  String get payoutConfirm;

  /// No description provided for @payoutBy.
  ///
  /// In fr, this message translates to:
  /// **'Noté par {name} le {date}'**
  String payoutBy(String name, String date);

  /// No description provided for @payoutCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ce versement'**
  String get payoutCancel;

  /// No description provided for @payoutCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ce versement ?'**
  String get payoutCancelTitle;

  /// No description provided for @payoutCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pour corriger une erreur de saisie. Le versement reste visible ici mais ne compte plus, et la personne ne le voit plus. Aucun argent n\'est récupéré.'**
  String get payoutCancelMessage;

  /// No description provided for @payoutCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (reste interne)'**
  String get payoutCancelReason;

  /// No description provided for @payoutCancelledBy.
  ///
  /// In fr, this message translates to:
  /// **'Annulé par {name} le {date}'**
  String payoutCancelledBy(String name, String date);

  /// No description provided for @payRecapShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager le PDF'**
  String get payRecapShare;

  /// No description provided for @payExport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter pour le comptable'**
  String get payExport;

  /// No description provided for @payExportHint.
  ///
  /// In fr, this message translates to:
  /// **'Fichier CSV à ouvrir dans un tableur, avec les paies validées seulement. Il contient des salaires : choisissez bien à qui vous l\'envoyez.'**
  String get payExportHint;

  /// No description provided for @payExportPays.
  ///
  /// In fr, this message translates to:
  /// **'Détail des paies'**
  String get payExportPays;

  /// No description provided for @payExportPaysHint.
  ///
  /// In fr, this message translates to:
  /// **'Une ligne par élément : salaire, prime, cotisation…'**
  String get payExportPaysHint;

  /// No description provided for @payExportPayoutsHint.
  ///
  /// In fr, this message translates to:
  /// **'Une ligne par versement : date, moyen, référence.'**
  String get payExportPayoutsHint;

  /// No description provided for @failurePayNotValidated.
  ///
  /// In fr, this message translates to:
  /// **'Cette paie n\'est pas encore validée.'**
  String get failurePayNotValidated;

  /// No description provided for @failurePaymentChanged.
  ///
  /// In fr, this message translates to:
  /// **'Un versement vient d\'être noté ou annulé. Vérifiez le reste à verser, puis recommencez.'**
  String get failurePaymentChanged;

  /// No description provided for @failurePayoutCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Ce versement est déjà annulé.'**
  String get failurePayoutCancelled;

  /// No description provided for @failurePayoutDate.
  ///
  /// In fr, this message translates to:
  /// **'La date doit être comprise entre le début du mois de paie et aujourd\'hui.'**
  String get failurePayoutDate;

  /// No description provided for @failureNothingToExport.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée à exporter pour ce mois.'**
  String get failureNothingToExport;

  /// No description provided for @notifHoursToReview.
  ///
  /// In fr, this message translates to:
  /// **'Heures à valider'**
  String get notifHoursToReview;

  /// No description provided for @notifHoursDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Vos heures sont contestées'**
  String get notifHoursDisputed;

  /// No description provided for @notifHoursCorrection.
  ///
  /// In fr, this message translates to:
  /// **'Correction demandée sur vos heures'**
  String get notifHoursCorrection;

  /// No description provided for @notifHoursEntered.
  ///
  /// In fr, this message translates to:
  /// **'Heures saisies pour vous'**
  String get notifHoursEntered;

  /// No description provided for @notifHoursChanged.
  ///
  /// In fr, this message translates to:
  /// **'Vos heures ont été modifiées'**
  String get notifHoursChanged;

  /// No description provided for @notifLeaveRequested.
  ///
  /// In fr, this message translates to:
  /// **'Demande d\'absence à traiter'**
  String get notifLeaveRequested;

  /// No description provided for @notifLeaveDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Absence déclarée'**
  String get notifLeaveDeclared;

  /// No description provided for @notifLeaveWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Demande d\'absence retirée'**
  String get notifLeaveWithdrawn;

  /// No description provided for @notifLeaveApproved.
  ///
  /// In fr, this message translates to:
  /// **'Votre absence est acceptée'**
  String get notifLeaveApproved;

  /// No description provided for @notifLeaveRejected.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande d\'absence est refusée'**
  String get notifLeaveRejected;

  /// No description provided for @notifLeaveCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Votre absence est annulée'**
  String get notifLeaveCancelled;

  /// No description provided for @notifLeaveEntered.
  ///
  /// In fr, this message translates to:
  /// **'Absence saisie pour vous'**
  String get notifLeaveEntered;

  /// No description provided for @notifPayPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Paie à valider'**
  String get notifPayPrepared;

  /// No description provided for @notifPayValidated.
  ///
  /// In fr, this message translates to:
  /// **'Votre paie est disponible'**
  String get notifPayValidated;

  /// No description provided for @notifPayPayout.
  ///
  /// In fr, this message translates to:
  /// **'Un versement a été noté'**
  String get notifPayPayout;

  /// No description provided for @notifManagerChanged.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau chef d\'équipe'**
  String get notifManagerChanged;

  /// No description provided for @notifMemberAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Votre équipe s\'agrandit'**
  String get notifMemberAssigned;

  /// No description provided for @notifRoleGranted.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle responsabilité'**
  String get notifRoleGranted;

  /// No description provided for @notifInvitationAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Invitation acceptée'**
  String get notifInvitationAccepted;

  /// No description provided for @notifUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Nouveauté dans Jobely'**
  String get notifUnknown;

  /// No description provided for @notifUnknownBody.
  ///
  /// In fr, this message translates to:
  /// **'Mettez l\'application à jour pour voir le détail.'**
  String get notifUnknownBody;

  /// No description provided for @notifUnread.
  ///
  /// In fr, this message translates to:
  /// **'Non lue'**
  String get notifUnread;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notifMarkAllRead;

  /// No description provided for @notifShowMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus'**
  String get notifShowMore;

  /// No description provided for @notifBellUnread.
  ///
  /// In fr, this message translates to:
  /// **'Notifications, {count, plural, =1{1 non lue} other{{count} non lues}}'**
  String notifBellUnread(int count);

  /// No description provided for @notifHoursCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 déclaration} other{{count} déclarations}}'**
  String notifHoursCount(int count);

  /// No description provided for @notifPhoneOff.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications ne s\'affichent pas sur ce téléphone.'**
  String get notifPhoneOff;

  /// No description provided for @notifPhoneEnable.
  ///
  /// In fr, this message translates to:
  /// **'Les activer'**
  String get notifPhoneEnable;

  /// No description provided for @notifPhoneSettings.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez les notifications de Jobely dans les réglages du téléphone.'**
  String get notifPhoneSettings;

  /// No description provided for @notifCategoryReminder.
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get notifCategoryReminder;

  /// No description provided for @notifCategoryHoursHint.
  ///
  /// In fr, this message translates to:
  /// **'Heures à valider, à corriger ou saisies pour vous'**
  String get notifCategoryHoursHint;

  /// No description provided for @notifCategoryLeaveHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandes à traiter et réponses'**
  String get notifCategoryLeaveHint;

  /// No description provided for @notifCategoryPayrollHint.
  ///
  /// In fr, this message translates to:
  /// **'Paie disponible, versements, paies à valider'**
  String get notifCategoryPayrollHint;

  /// No description provided for @notifCategoryTeamHint.
  ///
  /// In fr, this message translates to:
  /// **'Chef d\'équipe, groupes, responsabilités'**
  String get notifCategoryTeamHint;

  /// No description provided for @notifCategoryReminderHint.
  ///
  /// In fr, this message translates to:
  /// **'Seulement si votre entreprise en envoie'**
  String get notifCategoryReminderHint;

  /// No description provided for @notifSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages des notifications'**
  String get notifSettingsTitle;

  /// No description provided for @notifSettingsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ce qui fait sonner vos téléphones. Tout reste visible dans la liste des notifications.'**
  String get notifSettingsIntro;

  /// No description provided for @notifSettingsQuiet.
  ///
  /// In fr, this message translates to:
  /// **'Rien ne sonne entre 20 h et 7 h.'**
  String get notifSettingsQuiet;

  /// No description provided for @notifRemindHours.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à déclarer vos heures'**
  String get notifRemindHours;

  /// No description provided for @notifRemindHoursReview.
  ///
  /// In fr, this message translates to:
  /// **'Des heures attendent votre validation'**
  String get notifRemindHoursReview;

  /// No description provided for @notifRemindLeaveReview.
  ///
  /// In fr, this message translates to:
  /// **'Des demandes d\'absence attendent votre réponse'**
  String get notifRemindLeaveReview;

  /// No description provided for @notifRemindMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois à clôturer'**
  String get notifRemindMonth;

  /// No description provided for @notifLeaveCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 demande} other{{count} demandes}}'**
  String notifLeaveCount(int count);

  /// No description provided for @notifDaysCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour} other{{count} jours}}'**
  String notifDaysCount(int count);

  /// No description provided for @remindersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de l\'entreprise'**
  String get remindersTitle;

  /// No description provided for @remindersRowHint.
  ///
  /// In fr, this message translates to:
  /// **'Heures, demandes en attente, clôture du mois'**
  String get remindersRowHint;

  /// No description provided for @remindersIntro.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rappel n\'est envoyé tant que vous ne l\'avez pas choisi. Un rappel ne bloque rien.'**
  String get remindersIntro;

  /// No description provided for @remindersNever.
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get remindersNever;

  /// No description provided for @remindersHours.
  ///
  /// In fr, this message translates to:
  /// **'Heures non déclarées'**
  String get remindersHours;

  /// No description provided for @remindersHoursHint.
  ///
  /// In fr, this message translates to:
  /// **'Rappeler aux collaborateurs de déclarer leurs heures.'**
  String get remindersHoursHint;

  /// No description provided for @remindersDaily.
  ///
  /// In fr, this message translates to:
  /// **'Chaque jour'**
  String get remindersDaily;

  /// No description provided for @remindersWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Chaque semaine'**
  String get remindersWeekly;

  /// No description provided for @remindersDailyHint.
  ///
  /// In fr, this message translates to:
  /// **'Aux personnes sans heures ni absence le jour ouvré précédent.'**
  String get remindersDailyHint;

  /// No description provided for @remindersWeeklyHint.
  ///
  /// In fr, this message translates to:
  /// **'En début de semaine, aux personnes à qui il manque des jours la semaine passée.'**
  String get remindersWeeklyHint;

  /// No description provided for @remindersExcluded.
  ///
  /// In fr, this message translates to:
  /// **'Personnes sans rappel d\'heures'**
  String get remindersExcluded;

  /// No description provided for @remindersExcludedHint.
  ///
  /// In fr, this message translates to:
  /// **'Cochez les personnes qui ne comptent pas leurs heures : bénévoles, temps partiel, forfait…'**
  String get remindersExcludedHint;

  /// No description provided for @remindersExcludedNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune : tous ceux qui déclarent leurs heures sont concernés.'**
  String get remindersExcludedNone;

  /// No description provided for @remindersReview.
  ///
  /// In fr, this message translates to:
  /// **'Demandes en attente'**
  String get remindersReview;

  /// No description provided for @remindersAfterDays.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{Après 1 jour} other{Après {days} jours}}'**
  String remindersAfterDays(int days);

  /// No description provided for @remindersReviewHint.
  ///
  /// In fr, this message translates to:
  /// **'À ceux qui doivent valider des heures ou répondre à une absence, puis au même rythme tant que rien n\'est fait.'**
  String get remindersReviewHint;

  /// No description provided for @remindersClose.
  ///
  /// In fr, this message translates to:
  /// **'Mois à clôturer'**
  String get remindersClose;

  /// No description provided for @remindersFromDay.
  ///
  /// In fr, this message translates to:
  /// **'{day, plural, =1{À partir du 1er} other{À partir du {day}}}'**
  String remindersFromDay(int day);

  /// No description provided for @remindersCloseHint.
  ///
  /// In fr, this message translates to:
  /// **'Une fois par mois, aux RH et au propriétaire, si le mois précédent a des heures et n\'est pas clôturé.'**
  String get remindersCloseHint;

  /// No description provided for @remindersHour.
  ///
  /// In fr, this message translates to:
  /// **'Heure d\'envoi'**
  String get remindersHour;

  /// No description provided for @remindersHourHint.
  ///
  /// In fr, this message translates to:
  /// **'À l\'heure de l\'entreprise, les jours ouvrés seulement. Un changement fait après cette heure compte dès le lendemain.'**
  String get remindersHourHint;

  /// No description provided for @remindersNote.
  ///
  /// In fr, this message translates to:
  /// **'Les jours ouvrés et les jours fériés se règlent dans l\'organisation des congés. Chacun peut couper la sonnerie des rappels sur ses téléphones.'**
  String get remindersNote;

  /// No description provided for @mfaCodesLeft.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Il ne vous reste aucun code de secours. Demandez-en de nouveaux.} =1{Il vous reste 1 code de secours.} other{Il vous reste {count} codes de secours.}}'**
  String mfaCodesLeft(int count);

  /// No description provided for @failureMfaCodeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est protégé : saisissez aussi le code de votre application d\'authentification.'**
  String get failureMfaCodeRequired;

  /// No description provided for @failureMfaSetupRequired.
  ///
  /// In fr, this message translates to:
  /// **'Votre entreprise exige la double authentification. Activez-la pour continuer.'**
  String get failureMfaSetupRequired;

  /// No description provided for @failureMfaAlreadyEnabled.
  ///
  /// In fr, this message translates to:
  /// **'La double authentification est déjà active sur ce compte.'**
  String get failureMfaAlreadyEnabled;

  /// No description provided for @failureMfaNotEnabled.
  ///
  /// In fr, this message translates to:
  /// **'La double authentification n\'est pas active sur ce compte.'**
  String get failureMfaNotEnabled;

  /// No description provided for @failureMfaEnableFirst.
  ///
  /// In fr, this message translates to:
  /// **'Activez d\'abord la double authentification sur votre propre compte, depuis votre profil.'**
  String get failureMfaEnableFirst;

  /// No description provided for @failureMfaResetBySupport.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne travaille aussi dans une autre entreprise : elle doit écrire à l\'équipe Jobely, depuis « Nous contacter ».'**
  String get failureMfaResetBySupport;

  /// No description provided for @failureCurrentDevice.
  ///
  /// In fr, this message translates to:
  /// **'C\'est l\'appareil que vous utilisez : passez par « Se déconnecter ».'**
  String get failureCurrentDevice;

  /// No description provided for @validationSecondFactor.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez les 6 chiffres du code, ou un code de secours.'**
  String get validationSecondFactor;

  /// No description provided for @mfaCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres ou code de secours'**
  String get mfaCodeLabel;

  /// No description provided for @mfaRecoveryCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code de secours'**
  String get mfaRecoveryCodeLabel;

  /// No description provided for @mfaLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification'**
  String get mfaLoginTitle;

  /// No description provided for @mfaLoginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez votre application d\'authentification et saisissez le code affiché pour Jobely.'**
  String get mfaLoginSubtitle;

  /// No description provided for @mfaLoginRecovery.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un des codes de secours notés à l\'activation. Chacun ne sert qu\'une fois.'**
  String get mfaLoginRecovery;

  /// No description provided for @mfaUseRecovery.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser un code de secours'**
  String get mfaUseRecovery;

  /// No description provided for @mfaUseApp.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser mon application'**
  String get mfaUseApp;

  /// No description provided for @mfaLoginLost.
  ///
  /// In fr, this message translates to:
  /// **'Ni téléphone ni codes de secours ? Le propriétaire de l\'entreprise peut réinitialiser votre protection. Si c\'est vous, écrivez à l\'équipe Jobely.'**
  String get mfaLoginLost;

  /// No description provided for @companyChoiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l\'entreprise'**
  String get companyChoiceTitle;

  /// No description provided for @companyChoiceSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est rattaché à plusieurs entreprises. Pour en changer, déconnectez-vous puis reconnectez-vous.'**
  String get companyChoiceSubtitle;

  /// No description provided for @mfaOn.
  ///
  /// In fr, this message translates to:
  /// **'Activée'**
  String get mfaOn;

  /// No description provided for @mfaOff.
  ///
  /// In fr, this message translates to:
  /// **'Non activée'**
  String get mfaOff;

  /// No description provided for @mfaAdvised.
  ///
  /// In fr, this message translates to:
  /// **'Conseillée : vous avez accès à des informations sensibles'**
  String get mfaAdvised;

  /// No description provided for @mfaEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get mfaEnable;

  /// No description provided for @mfaOffSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'En plus de votre mot de passe, un code affiché par votre téléphone est demandé à chaque nouvelle connexion.'**
  String get mfaOffSubtitle;

  /// No description provided for @mfaOnSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est protégé : un code est demandé à chaque nouvelle connexion.'**
  String get mfaOnSubtitle;

  /// No description provided for @mfaStepApp.
  ///
  /// In fr, this message translates to:
  /// **'Fonctionne avec Google Authenticator, Microsoft Authenticator ou une application équivalente, même sans Internet'**
  String get mfaStepApp;

  /// No description provided for @mfaStepLogin.
  ///
  /// In fr, this message translates to:
  /// **'Le code n\'est pas redemandé tant que vous restez connecté'**
  String get mfaStepLogin;

  /// No description provided for @mfaStepCodes.
  ///
  /// In fr, this message translates to:
  /// **'Des codes de secours vous sont donnés, au cas où vous perdriez votre téléphone'**
  String get mfaStepCodes;

  /// No description provided for @mfaDeadlineNotice.
  ///
  /// In fr, this message translates to:
  /// **'Votre entreprise demande d\'activer la double authentification avant le {date}.'**
  String mfaDeadlineNotice(String date);

  /// No description provided for @mfaRequiredNow.
  ///
  /// In fr, this message translates to:
  /// **'Votre entreprise exige la double authentification. Activez-la pour retrouver l\'accès à Jobely.'**
  String get mfaRequiredNow;

  /// No description provided for @mfaRenew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux codes de secours'**
  String get mfaRenew;

  /// No description provided for @mfaRenewHint.
  ///
  /// In fr, this message translates to:
  /// **'Les codes actuels ne fonctionneront plus'**
  String get mfaRenewHint;

  /// No description provided for @mfaRenewMessage.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un code pour recevoir 10 nouveaux codes de secours. Les anciens ne fonctionneront plus.'**
  String get mfaRenewMessage;

  /// No description provided for @mfaDisable.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get mfaDisable;

  /// No description provided for @mfaDisableHint.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe suffira de nouveau'**
  String get mfaDisableHint;

  /// No description provided for @mfaDisableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte ne sera plus protégé que par votre mot de passe. Saisissez un code pour confirmer.'**
  String get mfaDisableMessage;

  /// No description provided for @mfaDisabledDone.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification désactivée'**
  String get mfaDisabledDone;

  /// No description provided for @mfaLost.
  ///
  /// In fr, this message translates to:
  /// **'Vous changez de téléphone ? Désactivez puis réactivez la protection, ou transférez-la depuis votre application d\'authentification.'**
  String get mfaLost;

  /// No description provided for @mfaSetupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activer la double authentification'**
  String get mfaSetupTitle;

  /// No description provided for @mfaSetupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'La protection commence quand le premier code est accepté.'**
  String get mfaSetupSubtitle;

  /// No description provided for @mfaSetupAdd.
  ///
  /// In fr, this message translates to:
  /// **'1. Ajoutez Jobely à votre application'**
  String get mfaSetupAdd;

  /// No description provided for @mfaOpenApp.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir mon application'**
  String get mfaOpenApp;

  /// No description provided for @mfaNoApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune application d\'authentification n\'a été trouvée. Installez-en une (Google Authenticator, Microsoft Authenticator…), puis réessayez.'**
  String get mfaNoApp;

  /// No description provided for @mfaSetupOther.
  ///
  /// In fr, this message translates to:
  /// **'Ou ajoutez cette clé à la main. Ne la partagez avec personne.'**
  String get mfaSetupOther;

  /// No description provided for @mfaCopyKey.
  ///
  /// In fr, this message translates to:
  /// **'Copier la clé'**
  String get mfaCopyKey;

  /// No description provided for @mfaKeyCopied.
  ///
  /// In fr, this message translates to:
  /// **'Clé copiée'**
  String get mfaKeyCopied;

  /// No description provided for @mfaShowQr.
  ///
  /// In fr, this message translates to:
  /// **'QR code pour un autre appareil'**
  String get mfaShowQr;

  /// No description provided for @mfaHideQr.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le QR code'**
  String get mfaHideQr;

  /// No description provided for @mfaQrLabel.
  ///
  /// In fr, this message translates to:
  /// **'QR code à scanner avec votre application d\'authentification'**
  String get mfaQrLabel;

  /// No description provided for @mfaSetupCode.
  ///
  /// In fr, this message translates to:
  /// **'2. Saisissez le code affiché'**
  String get mfaSetupCode;

  /// No description provided for @mfaCodesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos codes de secours'**
  String get mfaCodesTitle;

  /// No description provided for @mfaCodesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ils remplacent votre téléphone si vous le perdez. Chacun ne sert qu\'une fois, et ils ne seront plus jamais affichés.'**
  String get mfaCodesSubtitle;

  /// No description provided for @mfaCodesCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier les codes'**
  String get mfaCodesCopy;

  /// No description provided for @mfaCodesCopied.
  ///
  /// In fr, this message translates to:
  /// **'Codes copiés. Gardez-les ailleurs que sur ce téléphone.'**
  String get mfaCodesCopied;

  /// No description provided for @mfaCodesSaved.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai gardé ces codes en lieu sûr'**
  String get mfaCodesSaved;

  /// No description provided for @mfaCodesDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get mfaCodesDone;

  /// No description provided for @deviceUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Appareil inconnu'**
  String get deviceUnknown;

  /// No description provided for @deviceCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil'**
  String get deviceCurrent;

  /// No description provided for @deviceSince.
  ///
  /// In fr, this message translates to:
  /// **'Connecté depuis le {date}'**
  String deviceSince(String date);

  /// No description provided for @deviceLastSeen.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé pour la dernière fois vers le {date}'**
  String deviceLastSeen(String date);

  /// No description provided for @deviceDisconnect.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecter'**
  String get deviceDisconnect;

  /// No description provided for @deviceDisconnectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecter « {name} » ?'**
  String deviceDisconnectTitle(String name);

  /// No description provided for @deviceDisconnectMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il faudra s\'y reconnecter avec le mot de passe. L\'effet est immédiat.'**
  String get deviceDisconnectMessage;

  /// No description provided for @devicesDisconnectOthers.
  ///
  /// In fr, this message translates to:
  /// **'Déconnecter tous les autres'**
  String get devicesDisconnectOthers;

  /// No description provided for @devicesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les téléphones où votre compte est ouvert en ce moment.'**
  String get devicesSubtitle;

  /// No description provided for @devicesNote.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne reconnaissez pas une connexion ? Changez votre mot de passe : tous les autres appareils seront déconnectés.'**
  String get devicesNote;

  /// No description provided for @loginsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dernières connexions'**
  String get loginsTitle;

  /// No description provided for @loginsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune connexion enregistrée pour l\'instant.'**
  String get loginsEmpty;

  /// No description provided for @loginSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginSuccess;

  /// No description provided for @loginPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect'**
  String get loginPassword;

  /// No description provided for @loginCode.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect'**
  String get loginCode;

  /// No description provided for @loginRefused.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get loginRefused;

  /// No description provided for @loginAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse Internet : {ip}'**
  String loginAddress(String ip);

  /// No description provided for @securityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité de l\'entreprise'**
  String get securityTitle;

  /// No description provided for @securitySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui doit protéger son compte par un code, en plus du mot de passe.'**
  String get securitySubtitle;

  /// No description provided for @securityOff.
  ///
  /// In fr, this message translates to:
  /// **'Conseillée seulement'**
  String get securityOff;

  /// No description provided for @securityOffHint.
  ///
  /// In fr, this message translates to:
  /// **'Chacun choisit'**
  String get securityOffHint;

  /// No description provided for @securitySensitive.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire pour les accès sensibles'**
  String get securitySensitive;

  /// No description provided for @securitySensitiveHint.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire, responsables paie et finance'**
  String get securitySensitiveHint;

  /// No description provided for @securityAll.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire pour tout le monde'**
  String get securityAll;

  /// No description provided for @securityAllHint.
  ///
  /// In fr, this message translates to:
  /// **'Tous les comptes de l\'entreprise'**
  String get securityAllHint;

  /// No description provided for @securityDelay.
  ///
  /// In fr, this message translates to:
  /// **'Les personnes concernées sont prévenues et ont 7 jours pour l\'activer. Passé ce délai, Jobely ne s\'ouvre plus sans.'**
  String get securityDelay;

  /// No description provided for @securityMembers.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateurs'**
  String get securityMembers;

  /// No description provided for @securityBefore.
  ///
  /// In fr, this message translates to:
  /// **'À activer avant le {date}'**
  String securityBefore(String date);

  /// No description provided for @securityMembersNote.
  ///
  /// In fr, this message translates to:
  /// **'Un collaborateur a perdu son téléphone et ses codes de secours ? Touchez son nom pour réinitialiser sa protection, après avoir vérifié que la demande vient bien de lui.'**
  String get securityMembersNote;

  /// No description provided for @securityReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get securityReset;

  /// No description provided for @securityResetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la protection de {name} ?'**
  String securityResetTitle(String name);

  /// No description provided for @securityResetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Son mot de passe suffira pour se connecter, jusqu\'à une nouvelle activation. La personne est prévenue, et l\'opération est inscrite au journal.'**
  String get securityResetMessage;

  /// No description provided for @securityResetDone.
  ///
  /// In fr, this message translates to:
  /// **'Protection de {name} réinitialisée'**
  String securityResetDone(String name);

  /// No description provided for @notifNewLogin.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle connexion à votre compte'**
  String get notifNewLogin;

  /// No description provided for @notifNewLoginBody.
  ///
  /// In fr, this message translates to:
  /// **'Si ce n\'est pas vous, déconnectez cet appareil et changez votre mot de passe.'**
  String get notifNewLoginBody;

  /// No description provided for @notifMfaRequired.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification demandée'**
  String get notifMfaRequired;

  /// No description provided for @notifMfaRequiredBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre entreprise vous demande de l\'activer sous 7 jours.'**
  String get notifMfaRequiredBody;

  /// No description provided for @notifMfaReset.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification réinitialisée'**
  String get notifMfaReset;

  /// No description provided for @notifMfaResetBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe suffit de nouveau. Réactivez la protection dès que possible.'**
  String get notifMfaResetBody;

  /// No description provided for @auditCategoryAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get auditCategoryAll;

  /// No description provided for @auditCategoryLeave.
  ///
  /// In fr, this message translates to:
  /// **'Congés'**
  String get auditCategoryLeave;

  /// No description provided for @auditCategoryTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get auditCategoryTeam;

  /// No description provided for @auditSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique ou équipe Jobely'**
  String get auditSystem;

  /// No description provided for @auditAbout.
  ///
  /// In fr, this message translates to:
  /// **'Concerne {name}'**
  String auditAbout(String name);

  /// No description provided for @auditDenied.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get auditDenied;

  /// No description provided for @auditActOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre opération'**
  String get auditActOther;

  /// No description provided for @auditActAccessDenied.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé'**
  String get auditActAccessDenied;

  /// No description provided for @auditActAccountCredentialsChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé'**
  String get auditActAccountCredentialsChanged;

  /// No description provided for @auditActAccountCredentialsReset.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe réinitialisé par e-mail'**
  String get auditActAccountCredentialsReset;

  /// No description provided for @auditActAccountEmailVerified.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail vérifiée'**
  String get auditActAccountEmailVerified;

  /// No description provided for @auditActAccountMfaEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification activée'**
  String get auditActAccountMfaEnabled;

  /// No description provided for @auditActAccountMfaDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification désactivée'**
  String get auditActAccountMfaDisabled;

  /// No description provided for @auditActAccountMfaReset.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification réinitialisée'**
  String get auditActAccountMfaReset;

  /// No description provided for @auditActAccountRecoveryCodesRenewed.
  ///
  /// In fr, this message translates to:
  /// **'Codes de secours renouvelés'**
  String get auditActAccountRecoveryCodesRenewed;

  /// No description provided for @auditActAccountDeviceDisconnected.
  ///
  /// In fr, this message translates to:
  /// **'Appareil déconnecté'**
  String get auditActAccountDeviceDisconnected;

  /// No description provided for @auditActSecurityMfaPolicyChanged.
  ///
  /// In fr, this message translates to:
  /// **'Règle de double authentification modifiée'**
  String get auditActSecurityMfaPolicyChanged;

  /// No description provided for @auditActRolesChanged.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilités modifiées'**
  String get auditActRolesChanged;

  /// No description provided for @auditActCompensationView.
  ///
  /// In fr, this message translates to:
  /// **'Rémunération consultée'**
  String get auditActCompensationView;

  /// No description provided for @auditActCompensationCreated.
  ///
  /// In fr, this message translates to:
  /// **'Rémunération ajoutée'**
  String get auditActCompensationCreated;

  /// No description provided for @auditActCompensationChanged.
  ///
  /// In fr, this message translates to:
  /// **'Rémunération modifiée'**
  String get auditActCompensationChanged;

  /// No description provided for @auditActCompensationEnded.
  ///
  /// In fr, this message translates to:
  /// **'Rémunération terminée'**
  String get auditActCompensationEnded;

  /// No description provided for @auditActPayrollContributionCreated.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation créée'**
  String get auditActPayrollContributionCreated;

  /// No description provided for @auditActPayrollContributionChanged.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation modifiée'**
  String get auditActPayrollContributionChanged;

  /// No description provided for @auditActPayrollContributionEnded.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation terminée'**
  String get auditActPayrollContributionEnded;

  /// No description provided for @auditActPayrollSettingsChanged.
  ///
  /// In fr, this message translates to:
  /// **'Réglages de la paie modifiés'**
  String get auditActPayrollSettingsChanged;

  /// No description provided for @auditActPayrollMonthView.
  ///
  /// In fr, this message translates to:
  /// **'Paie du mois consultée'**
  String get auditActPayrollMonthView;

  /// No description provided for @auditActPayrollMonthPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Paie du mois préparée'**
  String get auditActPayrollMonthPrepared;

  /// No description provided for @auditActPayrollSheetView.
  ///
  /// In fr, this message translates to:
  /// **'Détail d\'une paie consulté'**
  String get auditActPayrollSheetView;

  /// No description provided for @auditActPayrollLineChanged.
  ///
  /// In fr, this message translates to:
  /// **'Ligne de paie modifiée'**
  String get auditActPayrollLineChanged;

  /// No description provided for @auditActPayrollValidated.
  ///
  /// In fr, this message translates to:
  /// **'Paie validée'**
  String get auditActPayrollValidated;

  /// No description provided for @auditActPayrollPayoutRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Versement noté'**
  String get auditActPayrollPayoutRecorded;

  /// No description provided for @auditActPayrollPayoutCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Versement annulé'**
  String get auditActPayrollPayoutCancelled;

  /// No description provided for @auditActPayrollRecapDownloaded.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif de paie téléchargé'**
  String get auditActPayrollRecapDownloaded;

  /// No description provided for @auditActPayrollExported.
  ///
  /// In fr, this message translates to:
  /// **'Export de la paie'**
  String get auditActPayrollExported;

  /// No description provided for @auditActTimeEntryDeclare.
  ///
  /// In fr, this message translates to:
  /// **'Heures saisies pour un collaborateur'**
  String get auditActTimeEntryDeclare;

  /// No description provided for @auditActTimeEntryCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Heures corrigées pour un collaborateur'**
  String get auditActTimeEntryCorrect;

  /// No description provided for @auditActTimeEntryCancel.
  ///
  /// In fr, this message translates to:
  /// **'Heures annulées pour un collaborateur'**
  String get auditActTimeEntryCancel;

  /// No description provided for @auditActTimeEntryMaintain.
  ///
  /// In fr, this message translates to:
  /// **'Heures maintenues après contestation'**
  String get auditActTimeEntryMaintain;

  /// No description provided for @auditActTimeEntrySelfConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Heures validées par leur auteur'**
  String get auditActTimeEntrySelfConfirm;

  /// No description provided for @auditActTimePeriodClose.
  ///
  /// In fr, this message translates to:
  /// **'Mois clôturé'**
  String get auditActTimePeriodClose;

  /// No description provided for @auditActTimePeriodReopen.
  ///
  /// In fr, this message translates to:
  /// **'Mois rouvert'**
  String get auditActTimePeriodReopen;

  /// No description provided for @auditActReportsExported.
  ///
  /// In fr, this message translates to:
  /// **'Export des heures et des absences'**
  String get auditActReportsExported;

  /// No description provided for @auditActWorkCategoryCreate.
  ///
  /// In fr, this message translates to:
  /// **'Activité créée'**
  String get auditActWorkCategoryCreate;

  /// No description provided for @auditActWorkCategoryUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Activité modifiée'**
  String get auditActWorkCategoryUpdate;

  /// No description provided for @auditActLeaveRecord.
  ///
  /// In fr, this message translates to:
  /// **'Absence enregistrée'**
  String get auditActLeaveRecord;

  /// No description provided for @auditActLeaveSelfDecide.
  ///
  /// In fr, this message translates to:
  /// **'Demande décidée par son auteur'**
  String get auditActLeaveSelfDecide;

  /// No description provided for @auditActLeaveCancel.
  ///
  /// In fr, this message translates to:
  /// **'Absence annulée'**
  String get auditActLeaveCancel;

  /// No description provided for @auditActLeaveBalanceAdjust.
  ///
  /// In fr, this message translates to:
  /// **'Solde de congés ajusté'**
  String get auditActLeaveBalanceAdjust;

  /// No description provided for @auditActLeaveCarryOverLimit.
  ///
  /// In fr, this message translates to:
  /// **'Report de fin d\'année limité'**
  String get auditActLeaveCarryOverLimit;

  /// No description provided for @auditActLeaveHolidayAdd.
  ///
  /// In fr, this message translates to:
  /// **'Jour férié ajouté'**
  String get auditActLeaveHolidayAdd;

  /// No description provided for @auditActLeaveHolidayRemove.
  ///
  /// In fr, this message translates to:
  /// **'Jour férié retiré'**
  String get auditActLeaveHolidayRemove;

  /// No description provided for @auditActLeavePolicyUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Règles de congés modifiées'**
  String get auditActLeavePolicyUpdate;

  /// No description provided for @auditActLeaveTypeCreate.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'absence créé'**
  String get auditActLeaveTypeCreate;

  /// No description provided for @auditActLeaveTypeUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'absence modifié'**
  String get auditActLeaveTypeUpdate;

  /// No description provided for @auditActEmployeeCreated.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateur ajouté'**
  String get auditActEmployeeCreated;

  /// No description provided for @auditActEmployeeUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Fiche modifiée'**
  String get auditActEmployeeUpdated;

  /// No description provided for @auditActEmployeeArchived.
  ///
  /// In fr, this message translates to:
  /// **'Départ enregistré'**
  String get auditActEmployeeArchived;

  /// No description provided for @auditActEmployeeRestored.
  ///
  /// In fr, this message translates to:
  /// **'Collaborateur réintégré'**
  String get auditActEmployeeRestored;

  /// No description provided for @auditActEmployeeManagerChanged.
  ///
  /// In fr, this message translates to:
  /// **'Responsable modifié'**
  String get auditActEmployeeManagerChanged;

  /// No description provided for @auditActInvitationCreated.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée'**
  String get auditActInvitationCreated;

  /// No description provided for @auditActInvitationEmailFailed.
  ///
  /// In fr, this message translates to:
  /// **'E-mail d\'invitation non envoyé'**
  String get auditActInvitationEmailFailed;

  /// No description provided for @auditActInvitationRevoked.
  ///
  /// In fr, this message translates to:
  /// **'Invitation annulée'**
  String get auditActInvitationRevoked;

  /// No description provided for @auditActInvitationAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Invitation acceptée'**
  String get auditActInvitationAccepted;

  /// No description provided for @auditActInvitationTemporaryAccessRenewed.
  ///
  /// In fr, this message translates to:
  /// **'Accès provisoire renouvelé'**
  String get auditActInvitationTemporaryAccessRenewed;

  /// No description provided for @auditActRemindersUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Rappels modifiés'**
  String get auditActRemindersUpdate;

  /// No description provided for @auditActPaymentStarted.
  ///
  /// In fr, this message translates to:
  /// **'Paiement commencé'**
  String get auditActPaymentStarted;

  /// No description provided for @auditActSubscriptionStart.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement choisi'**
  String get auditActSubscriptionStart;

  /// No description provided for @auditActSubscriptionKeep.
  ///
  /// In fr, this message translates to:
  /// **'Formule conservée'**
  String get auditActSubscriptionKeep;

  /// No description provided for @auditActSubscriptionUpgrade.
  ///
  /// In fr, this message translates to:
  /// **'Passage à une formule supérieure'**
  String get auditActSubscriptionUpgrade;

  /// No description provided for @auditActSubscriptionSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Changement de formule programmé'**
  String get auditActSubscriptionSchedule;

  /// No description provided for @auditActSubscriptionRenewal.
  ///
  /// In fr, this message translates to:
  /// **'Renouvellement demandé'**
  String get auditActSubscriptionRenewal;

  /// No description provided for @auditActSubscriptionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Fin de l\'abonnement demandée'**
  String get auditActSubscriptionCancel;

  /// No description provided for @auditActSubscriptionResume.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement repris'**
  String get auditActSubscriptionResume;

  /// No description provided for @auditActCompanyProvisioned.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise créée'**
  String get auditActCompanyProvisioned;

  /// No description provided for @profileExportHint.
  ///
  /// In fr, this message translates to:
  /// **'Un PDF de vos données, paies comprises'**
  String get profileExportHint;

  /// No description provided for @profileRectificationHint.
  ///
  /// In fr, this message translates to:
  /// **'Faire corriger une information inexacte'**
  String get profileRectificationHint;

  /// No description provided for @validationUnchanged.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez une valeur différente de l\'actuelle.'**
  String get validationUnchanged;

  /// No description provided for @dataOwnIntro.
  ///
  /// In fr, this message translates to:
  /// **'Touchez l\'information à corriger et indiquez la bonne valeur. Votre fiche change dès que la demande est acceptée.'**
  String get dataOwnIntro;

  /// No description provided for @dataFileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma fiche'**
  String get dataFileTitle;

  /// No description provided for @dataFieldJobTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fonction'**
  String get dataFieldJobTitle;

  /// No description provided for @dataFieldWorkEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail professionnel'**
  String get dataFieldWorkEmail;

  /// No description provided for @dataFieldWorkPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone professionnel'**
  String get dataFieldWorkPhone;

  /// No description provided for @dataFieldEmployeeNumber.
  ///
  /// In fr, this message translates to:
  /// **'Matricule'**
  String get dataFieldEmployeeNumber;

  /// No description provided for @dataFieldHiredOn.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'embauche'**
  String get dataFieldHiredOn;

  /// No description provided for @dataFieldOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre information'**
  String get dataFieldOther;

  /// No description provided for @dataFieldOtherHint.
  ///
  /// In fr, this message translates to:
  /// **'Heures, absences, paie…'**
  String get dataFieldOtherHint;

  /// No description provided for @dataNotSet.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get dataNotSet;

  /// No description provided for @dataMyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get dataMyRequests;

  /// No description provided for @dataMyRequestsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande pour le moment.'**
  String get dataMyRequestsEmpty;

  /// No description provided for @dataStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get dataStatusPending;

  /// No description provided for @dataStatusAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get dataStatusAccepted;

  /// No description provided for @dataStatusHandled.
  ///
  /// In fr, this message translates to:
  /// **'Traitée'**
  String get dataStatusHandled;

  /// No description provided for @dataStatusRefused.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get dataStatusRefused;

  /// No description provided for @dataStatusWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Retirée'**
  String get dataStatusWithdrawn;

  /// No description provided for @dataCurrentValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur actuelle'**
  String get dataCurrentValue;

  /// No description provided for @dataNewValue.
  ///
  /// In fr, this message translates to:
  /// **'Bonne valeur'**
  String get dataNewValue;

  /// No description provided for @dataRequestedValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur demandée'**
  String get dataRequestedValue;

  /// No description provided for @dataToClear.
  ///
  /// In fr, this message translates to:
  /// **'À effacer'**
  String get dataToClear;

  /// No description provided for @dataClearHint.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour faire effacer cette information.'**
  String get dataClearHint;

  /// No description provided for @dataClearDate.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la date'**
  String get dataClearDate;

  /// No description provided for @dataMessageOptional.
  ///
  /// In fr, this message translates to:
  /// **'Précision (facultatif)'**
  String get dataMessageOptional;

  /// No description provided for @dataMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Que faut-il corriger ?'**
  String get dataMessageLabel;

  /// No description provided for @dataOtherIntro.
  ///
  /// In fr, this message translates to:
  /// **'Dites ce qui est inexact et ce qu\'il faudrait lire à la place, avec la date, l\'absence ou la paie concernée.'**
  String get dataOtherIntro;

  /// No description provided for @dataSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get dataSend;

  /// No description provided for @dataSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée.'**
  String get dataSent;

  /// No description provided for @dataAnswerBefore.
  ///
  /// In fr, this message translates to:
  /// **'Réponse attendue avant le {date}'**
  String dataAnswerBefore(String date);

  /// No description provided for @dataAnswerLate.
  ///
  /// In fr, this message translates to:
  /// **'En retard : réponse attendue avant le {date}'**
  String dataAnswerLate(String date);

  /// No description provided for @dataHandledBy.
  ///
  /// In fr, this message translates to:
  /// **'Par {name}, le {date}'**
  String dataHandledBy(String name, String date);

  /// No description provided for @dataTeamTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes de rectification'**
  String get dataTeamTitle;

  /// No description provided for @dataToHandle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get dataToHandle;

  /// No description provided for @dataHandled.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get dataHandled;

  /// No description provided for @dataToHandleEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande à traiter.'**
  String get dataToHandleEmpty;

  /// No description provided for @dataHandledEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande terminée.'**
  String get dataHandledEmpty;

  /// No description provided for @dataAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get dataAccept;

  /// No description provided for @dataAcceptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger la fiche ?'**
  String get dataAcceptTitle;

  /// No description provided for @dataAcceptMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} · {field} : « {current} » devient « {value} ».'**
  String dataAcceptMessage(
    String name,
    String field,
    String current,
    String value,
  );

  /// No description provided for @dataAcceptClear.
  ///
  /// In fr, this message translates to:
  /// **'{name} · {field} : « {current} » sera effacé.'**
  String dataAcceptClear(String name, String field, String current);

  /// No description provided for @dataMarkHandled.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme traitée'**
  String get dataMarkHandled;

  /// No description provided for @dataMarkHandledHint.
  ///
  /// In fr, this message translates to:
  /// **'Corrigez d\'abord les heures, l\'absence ou la paie concernée dans son écran.'**
  String get dataMarkHandledHint;

  /// No description provided for @dataMarkHandledLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous avez fait (lu par la personne)'**
  String get dataMarkHandledLabel;

  /// No description provided for @dataRefuseReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (lu par la personne)'**
  String get dataRefuseReason;

  /// No description provided for @dataOwnNote.
  ///
  /// In fr, this message translates to:
  /// **'C\'est votre demande : quelqu\'un d\'autre doit la traiter.'**
  String get dataOwnNote;

  /// No description provided for @dataArchivedNote.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne est partie : sa fiche ne change plus, la demande peut seulement être refusée.'**
  String get dataArchivedNote;

  /// No description provided for @homeDataRequests.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 rectification à traiter} other{{count} rectifications à traiter}}'**
  String homeDataRequests(int count);

  /// No description provided for @failureEmployeeNumberTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce matricule est déjà celui d\'une autre personne.'**
  String get failureEmployeeNumberTaken;

  /// No description provided for @failureDataRequestClosed.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande est déjà terminée.'**
  String get failureDataRequestClosed;

  /// No description provided for @failureDataRequestPending.
  ///
  /// In fr, this message translates to:
  /// **'Une demande est déjà en attente pour cette information.'**
  String get failureDataRequestPending;

  /// No description provided for @notifDataRequested.
  ///
  /// In fr, this message translates to:
  /// **'Rectification demandée'**
  String get notifDataRequested;

  /// No description provided for @notifDataAnswered.
  ///
  /// In fr, this message translates to:
  /// **'Réponse à votre demande de rectification'**
  String get notifDataAnswered;

  /// No description provided for @auditActAccountDataExported.
  ///
  /// In fr, this message translates to:
  /// **'Données personnelles exportées'**
  String get auditActAccountDataExported;

  /// No description provided for @auditActDataRequestCreated.
  ///
  /// In fr, this message translates to:
  /// **'Rectification demandée'**
  String get auditActDataRequestCreated;

  /// No description provided for @auditActDataRequestWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Demande de rectification retirée'**
  String get auditActDataRequestWithdrawn;

  /// No description provided for @auditActDataRequestAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Rectification acceptée'**
  String get auditActDataRequestAccepted;

  /// No description provided for @auditActDataRequestRefused.
  ///
  /// In fr, this message translates to:
  /// **'Rectification refusée'**
  String get auditActDataRequestRefused;

  /// No description provided for @termsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsTitle;

  /// No description provided for @activateAcceptTexts.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les conditions d\'utilisation et j\'ai lu la politique de confidentialité de Jobely.'**
  String get activateAcceptTexts;

  /// No description provided for @companyLegalAgreement.
  ///
  /// In fr, this message translates to:
  /// **'En créant votre entreprise, vous acceptez les conditions d\'utilisation et vous avez pris connaissance de la politique de confidentialité.'**
  String get companyLegalAgreement;

  /// No description provided for @failureLegalTextChanged.
  ///
  /// In fr, this message translates to:
  /// **'Les conditions d\'utilisation ou la politique de confidentialité viennent de changer. Relisez-les, puis validez de nouveau.'**
  String get failureLegalTextChanged;

  /// No description provided for @failureCompanyDeletionPlanned.
  ///
  /// In fr, this message translates to:
  /// **'L\'entreprise va être supprimée : annulez la suppression avant de payer.'**
  String get failureCompanyDeletionPlanned;

  /// No description provided for @failureDeletionChanged.
  ///
  /// In fr, this message translates to:
  /// **'Les effets de la suppression viennent de changer. Relisez-les avant de confirmer.'**
  String get failureDeletionChanged;

  /// No description provided for @deletionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deletionTitle;

  /// No description provided for @deletionDone.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est supprimé.'**
  String get deletionDone;

  /// No description provided for @deletionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la suppression'**
  String get deletionCancel;

  /// No description provided for @deletionSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Programmer la suppression'**
  String get deletionSchedule;

  /// No description provided for @deletionAccountErased.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse e-mail, votre mot de passe, vos appareils, vos notifications et vos échanges avec Jobe sont effacés tout de suite.'**
  String get deletionAccountErased;

  /// No description provided for @deletionAccountKept.
  ///
  /// In fr, this message translates to:
  /// **'Votre fiche, vos heures, vos absences et votre paie restent chez {company}, qui en a besoin pour ses registres.'**
  String deletionAccountKept(String company);

  /// No description provided for @deletionAccountNotified.
  ///
  /// In fr, this message translates to:
  /// **'Les RH et le propriétaire sont prévenus.'**
  String get deletionAccountNotified;

  /// No description provided for @deletionAccountFinal.
  ///
  /// In fr, this message translates to:
  /// **'C\'est définitif. Pour revenir, il faudra une nouvelle invitation.'**
  String get deletionAccountFinal;

  /// No description provided for @deletionCompanyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte et {company}'**
  String deletionCompanyTitle(String company);

  /// No description provided for @deletionCompanyText.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Vous êtes le seul propriétaire : l\'entreprise est supprimée avec votre compte.} other{Vous êtes le seul propriétaire : l\'entreprise est supprimée avec votre compte. Cela concerne {count} personnes.}}'**
  String deletionCompanyText(int count);

  /// No description provided for @deletionCompanyDelay.
  ///
  /// In fr, this message translates to:
  /// **'Pendant {days} jours, tout continue de fonctionner et vous pouvez annuler.'**
  String deletionCompanyDelay(int days);

  /// No description provided for @deletionCompanyNotified.
  ///
  /// In fr, this message translates to:
  /// **'Chacun est prévenu aujourd\'hui, pour garder une copie de ses données.'**
  String get deletionCompanyNotified;

  /// No description provided for @deletionCompanyErased.
  ///
  /// In fr, this message translates to:
  /// **'Ensuite, tout est effacé : fiches, heures, absences, paie et comptes.'**
  String get deletionCompanyErased;

  /// No description provided for @deletionCompanyInvoices.
  ///
  /// In fr, this message translates to:
  /// **'Seuls le nom de l\'entreprise et ses factures sont gardés, pour la comptabilité.'**
  String get deletionCompanyInvoices;

  /// No description provided for @deletionCompanyPayments.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement n\'est possible d\'ici là. Une période déjà payée n\'est pas remboursée.'**
  String get deletionCompanyPayments;

  /// No description provided for @deletionPlannedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suppression prévue'**
  String get deletionPlannedTitle;

  /// No description provided for @deletionPlannedText.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte et toutes les données de {company} seront effacés le {date}. D\'ici là, tout fonctionne et vous pouvez annuler.'**
  String deletionPlannedText(String company, String date);

  /// No description provided for @deletionNotice.
  ///
  /// In fr, this message translates to:
  /// **'L\'entreprise {company} sera supprimée de Jobely le {date}, avec les données de toute l\'équipe.'**
  String deletionNotice(String company, String date);

  /// No description provided for @notifAccountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Compte supprimé par son titulaire'**
  String get notifAccountDeleted;

  /// No description provided for @notifCompanyDeletion.
  ///
  /// In fr, this message translates to:
  /// **'L\'entreprise va être supprimée'**
  String get notifCompanyDeletion;

  /// No description provided for @notifCompanyDeletionBody.
  ///
  /// In fr, this message translates to:
  /// **'Prévue le {date}. Exportez vos données avant cette date.'**
  String notifCompanyDeletionBody(String date);

  /// No description provided for @notifCompanyDeletionCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Suppression de l\'entreprise annulée'**
  String get notifCompanyDeletionCancelled;

  /// No description provided for @notifCompanyDeletionCancelledBody.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est effacé.'**
  String get notifCompanyDeletionCancelledBody;

  /// No description provided for @auditActCompanyDeletionPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Suppression de l\'entreprise demandée'**
  String get auditActCompanyDeletionPlanned;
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
