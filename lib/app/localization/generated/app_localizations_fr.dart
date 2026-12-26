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
  String get failureInvalidCode =>
      'Code incorrect. Vérifiez les chiffres saisis.';

  @override
  String get failureCodeExpired =>
      'Ce code n\'est plus valable. Demandez-en un nouveau.';

  @override
  String get failurePasswordUnchanged =>
      'Choisissez un mot de passe différent de l\'actuel.';

  @override
  String get failureEmailNotVerified =>
      'Confirmez d\'abord votre adresse e-mail, ou partagez un lien.';

  @override
  String get failureEmailAlreadyVerified =>
      'Votre adresse e-mail est déjà confirmée.';

  @override
  String get failureCodeNotSent =>
      'L\'e-mail n\'a pas pu être envoyé. Réessayez dans un instant.';

  @override
  String get emailVerifyTitle => 'Confirmez votre adresse e-mail';

  @override
  String emailVerifySent(String email) {
    return 'Un code à 6 chiffres a été envoyé à $email. Il est valable 15 minutes. Pensez à regarder les courriers indésirables.';
  }

  @override
  String emailVerifyIntro(String email) {
    return 'Un code va être envoyé à $email.';
  }

  @override
  String get emailVerifyWrong => 'Cette adresse n\'est pas la bonne ?';

  @override
  String get emailVerifiedDone => 'Adresse e-mail confirmée.';

  @override
  String get emailChangeTitle => 'Corriger l\'adresse';

  @override
  String get emailChangeMessage =>
      'Un code sera envoyé à la nouvelle adresse. Elle remplacera l\'ancienne une fois le code saisi.';

  @override
  String get emailChangePageTitle => 'Changer d\'adresse e-mail';

  @override
  String emailChangePageMessage(String email) {
    return 'Votre adresse actuelle est $email. Un code sera envoyé à la nouvelle, qui la remplacera une fois le code saisi. Vous vous connecterez alors avec la nouvelle adresse.';
  }

  @override
  String get emailNewLabel => 'Nouvelle adresse e-mail';

  @override
  String emailUnverifiedNotice(String email) {
    return 'Confirmez votre adresse $email : c\'est elle qui vous permet de retrouver votre compte si vous oubliez votre mot de passe.';
  }

  @override
  String emailUnverifiedInvite(String email) {
    return 'Confirmez votre adresse $email pour pouvoir envoyer des invitations par e-mail.';
  }

  @override
  String get emailUnverifiedAction => 'Confirmer mon adresse';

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
    return 'Si un compte existe pour $email, un code à 6 chiffres vient d\'y être envoyé. Il est valable 15 minutes. Pensez à regarder les courriers indésirables.';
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
      'Pour votre sécurité, tous vos appareils ont été déconnectés.';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonLater => 'Plus tard';

  @override
  String stepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get failurePlanLimitReached =>
      'La limite de collaborateurs de votre formule est atteinte.';

  @override
  String get failurePaymentDeclined => 'Le paiement a été refusé.';

  @override
  String get validationCardNumberInvalid => 'Numéro de carte invalide.';

  @override
  String get validationCardExpiryInvalid =>
      'Date d\'expiration invalide ou dépassée.';

  @override
  String get validationSecurityCodeInvalid => 'Code de sécurité invalide.';

  @override
  String get companyCreateTitle => 'Créons l\'espace de votre entreprise';

  @override
  String get companyCreateSubtitle =>
      'Le pays sert à préparer les règles de congés et de paie, et fixe la devise.';

  @override
  String get companyNameLabel => 'Nom de l\'entreprise';

  @override
  String get companyCountryLabel => 'Pays';

  @override
  String get companyCountryHint => 'Choisissez un pays';

  @override
  String companyCurrencyNote(String currency) {
    return 'Devise : $currency. Elle servira pour les salaires et ne pourra plus être changée.';
  }

  @override
  String get companyTimeZoneLabel => 'Fuseau horaire';

  @override
  String get companyHeadcountLabel => 'Nombre de collaborateurs';

  @override
  String companyHeadcountRange(int min, int max) {
    return '$min à $max';
  }

  @override
  String companyHeadcountOpen(int min) {
    return '$min et plus';
  }

  @override
  String get plansTitle => 'Choisissez votre formule';

  @override
  String plansSubtitleMonthly(int days) {
    return 'Essai gratuit de $days jours, sans engagement.';
  }

  @override
  String plansSubtitleAnnual(int percent) {
    return 'Facturation annuelle : $percent % d\'économie.';
  }

  @override
  String get plansCycleMonthly => 'Mensuel';

  @override
  String get plansCycleAnnual => 'Annuel';

  @override
  String get plansPerMonth => '/ mois';

  @override
  String get plansPerYear => '/ an';

  @override
  String get plansRecommended => 'Recommandée';

  @override
  String plansCollaboratorLimit(int limit) {
    return 'Jusqu\'à $limit collaborateurs';
  }

  @override
  String get plansEnterprisePrompt => 'Grande entreprise ?';

  @override
  String get plansLaterTitle => 'Choisir votre formule plus tard ?';

  @override
  String plansLaterMessage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Votre espace entreprise est créé et votre essai gratuit est ouvert ($_temp0). Vous pourrez choisir une formule à tout moment dans les réglages.';
  }

  @override
  String get plansLaterConfirm => 'Continuer avec l\'essai';

  @override
  String get plansLaterStay => 'Rester ici';

  @override
  String get plansContactTeam => 'contacter l\'équipe';

  @override
  String plansTrialLink(int days) {
    return 'Essayer gratuitement $days jours · payer plus tard';
  }

  @override
  String trialActivatedTitle(int days) {
    return 'Essai de $days jours activé';
  }

  @override
  String trialActivatedMessage(String date) {
    return 'Profitez de Jobely jusqu\'au $date. Aucun paiement n\'est demandé maintenant. Nous vous prévenons avant la fin de l\'essai.';
  }

  @override
  String get trialChoosePlan => 'Choisir une formule payante';

  @override
  String get paymentMethodTitle => 'Moyen de paiement';

  @override
  String paymentSummaryPlan(String plan, String cycle) {
    return '$plan · $cycle';
  }

  @override
  String paymentRenewsOn(String date) {
    return 'Renouvellement le $date';
  }

  @override
  String get paymentMethodCard => 'Carte bancaire';

  @override
  String get paymentMethodCardHint => 'Visa, Mastercard';

  @override
  String get paymentMethodPaypal => 'PayPal';

  @override
  String get paymentMethodPaypalHint => 'Compte PayPal';

  @override
  String get paymentMethodSepa => 'Prélèvement SEPA';

  @override
  String get paymentMethodSepaHint => 'Mandat bancaire';

  @override
  String get paymentMethodMobileMoney => 'Mobile Money';

  @override
  String get paymentMethodMobileMoneyHint => 'Paiement depuis votre téléphone';

  @override
  String get paymentCardTitle => 'Paiement par carte';

  @override
  String get cardNumberLabel => 'Numéro de carte';

  @override
  String get cardNumberHint => '1234 1234 1234 1234';

  @override
  String get cardHolderLabel => 'Nom sur la carte';

  @override
  String get cardHolderHint => 'Prénom Nom';

  @override
  String get cardExpiryLabel => 'Expiration';

  @override
  String get cardExpiryHint => 'MM/AA';

  @override
  String get cardSecurityLabel => 'Code de sécurité';

  @override
  String get cardSecurityHint => 'CVC';

  @override
  String get cardSecureNotice =>
      'Vos données de carte sont traitées par un prestataire de paiement sécurisé.';

  @override
  String paymentPayButton(String amount) {
    return 'Payer $amount';
  }

  @override
  String get paymentProcessingTitle => 'Paiement en cours…';

  @override
  String get paymentProcessingMessage =>
      'Ne fermez pas l\'application. La confirmation de votre banque peut être demandée.';

  @override
  String get subscriptionActivatedTitle => 'Abonnement activé';

  @override
  String get subscriptionActivatedMessage => 'Votre paiement a été confirmé.';

  @override
  String get summaryPlan => 'Formule';

  @override
  String get summaryAmount => 'Montant';

  @override
  String get summaryNextRenewal => 'Prochain renouvellement';

  @override
  String get subscriptionInviteTeam => 'Inviter mes collaborateurs';

  @override
  String get paymentFailedTitle => 'Le paiement a échoué';

  @override
  String get paymentFailedMessage =>
      'Votre moyen de paiement a été refusé. Vérifiez les informations ou essayez un autre moyen.';

  @override
  String get paymentChooseOther => 'Choisir un autre moyen';

  @override
  String get inviteTitle => 'Invitez votre équipe';

  @override
  String get inviteCapacityLabel => 'Collaborateurs inclus dans la formule';

  @override
  String inviteCapacityValue(int used, int limit) {
    return '$used / $limit';
  }

  @override
  String get inviteEmailLabel => 'Adresse e-mail';

  @override
  String get inviteRoleLabel => 'Rôle initial';

  @override
  String get inviteSend => 'Envoyer l\'invitation';

  @override
  String get inviteSkip => 'Passer cette étape · inviter plus tard';

  @override
  String get inviteStatusAccepted => 'Acceptée';

  @override
  String get inviteStatusPending => 'Invitation envoyée';

  @override
  String get inviteStatusExpired => 'Expirée';

  @override
  String get navHome => 'Accueil';

  @override
  String get navHours => 'Heures';

  @override
  String get navLeave => 'Congés';

  @override
  String get navPay => 'Paie';

  @override
  String get navProfile => 'Profil';

  @override
  String get navTeam => 'Équipe';

  @override
  String get navRoles => 'Rôles';

  @override
  String get navSettings => 'Réglages';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String daysCount(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jours',
      one: '$countString jour',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get timeNow => 'À l\'instant';

  @override
  String get timeYesterday => 'Hier';

  @override
  String timeHoursAgo(int hours) {
    return '$hours h';
  }

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min';
  }

  @override
  String get failureForbidden =>
      'Vous n\'avez pas l\'autorisation d\'effectuer cette action.';

  @override
  String get failureStepUpRequired =>
      'Confirmez votre mot de passe pour continuer.';

  @override
  String get failureNetworkTitle => 'Connexion impossible';

  @override
  String get failureNetworkMessage =>
      'Vérifiez votre connexion puis réessayez. Aucune action n\'a été enregistrée.';

  @override
  String get forbiddenTitle => 'Accès non autorisé';

  @override
  String get forbiddenMessage =>
      'Votre rôle ne permet pas de consulter cet écran. Contactez un administrateur si vous pensez que c\'est une erreur.';

  @override
  String forbiddenPermission(String permission) {
    return 'Permission requise : $permission';
  }

  @override
  String get forbiddenBackHome => 'Retour à l\'accueil';

  @override
  String get activateTitle => 'Activez votre compte';

  @override
  String activateSubtitle(String company) {
    return 'Vous avez été invité(e) à rejoindre $company. Choisissez votre mot de passe.';
  }

  @override
  String get activateChoosePassword => 'Choisissez un mot de passe';

  @override
  String get activateButton => 'Activer mon compte';

  @override
  String get privacyTitle => 'Politique de confidentialité';

  @override
  String privacyUpdated(String date) {
    return 'Dernière mise à jour : $date';
  }

  @override
  String get privacyUnderstood => 'J\'ai compris';

  @override
  String get contactTitle => 'Contacter l\'équipe Jobely';

  @override
  String get contactSubtitle =>
      'Votre messagerie s\'ouvre avec le message prêt à envoyer.';

  @override
  String get contactMessageLabel => 'Message';

  @override
  String homeGreeting(String name) {
    return 'Bonjour, $name 👋';
  }

  @override
  String get homeTodoTitle => 'À traiter';

  @override
  String get homeToday => 'Aujourd\'hui';

  @override
  String get homeThisWeek => 'Cette semaine';

  @override
  String homeWeekOf(String total) {
    return 'sur $total';
  }

  @override
  String get homeLeaveBalance => 'Solde de congés';

  @override
  String get homeLeaveRequestAction => 'Demander';

  @override
  String get homeDeclareHours => 'Déclarer mes heures';

  @override
  String get calendarToday => 'Revenir à aujourd\'hui';

  @override
  String get calendarShowWeek => 'Réduire à une semaine';

  @override
  String get calendarShowMonth => 'Afficher tout le mois';

  @override
  String get calendarAddHours => 'Déclarer des heures pour ce jour';

  @override
  String get calendarWork => 'Temps de travail';

  @override
  String get calendarHoliday => 'Jour férié';

  @override
  String get calendarAllDay => 'Toute la journée';

  @override
  String get calendarNothing => 'Rien d\'enregistré pour ce jour.';

  @override
  String get calendarHoursFailed => 'Vos heures n\'ont pas pu être chargées.';

  @override
  String get calendarAbsencesFailed =>
      'Vos absences et les jours fériés n\'ont pas pu être chargés : le calendrier est incomplet.';

  @override
  String get calendarChartTitle => 'Heures travaillées par semaine';

  @override
  String calendarChartTotal(String month, String total) {
    return '$month · $total au total';
  }

  @override
  String get calendarChartNote =>
      'Toutes vos heures déclarées, confirmées ou non.';

  @override
  String get calendarLegendTitle => 'Couleurs et signes du calendrier';

  @override
  String get calendarLegendDays => 'Jours';

  @override
  String get calendarLegendHours => 'Heures';

  @override
  String get calendarLegendAbsences => 'Absences';

  @override
  String get calendarMarkFilled => 'Heures remplies, à confirmer';

  @override
  String get calendarMarkConfirmed => 'Heures confirmées';

  @override
  String get calendarMarkCorrection => 'Correction demandée';

  @override
  String get calendarMarkDisputed => 'Heures contestées';

  @override
  String get calendarLegendSelected => 'Jour choisi';

  @override
  String get calendarLegendOther => 'Autre absence';

  @override
  String get calendarLegendPending =>
      'Cercle en pointillé : demande en attente';

  @override
  String get assistantTitle => 'Jobe';

  @override
  String get assistantNotice =>
      'Les réponses de Jobe sont des suggestions à vérifier. Il lit et conseille, mais ne valide et ne modifie rien.';

  @override
  String get assistantEmpty =>
      'Posez une question sur les heures, les absences ou ce qui vous attend.';

  @override
  String get assistantHint => 'Votre question';

  @override
  String get assistantSend => 'Envoyer';

  @override
  String get assistantThinking => 'Jobe prépare sa réponse…';

  @override
  String get assistantPrivacy =>
      'N\'écrivez pas de détail privé : santé, salaire, adresse.';

  @override
  String assistantRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages restants aujourd\'hui',
      one: '1 message restant aujourd\'hui',
      zero: 'Vous avez utilisé tous vos messages du jour. Jobe revient demain.',
    );
    return '$_temp0';
  }

  @override
  String get assistantIdeaPriorities => 'Que dois-je faire en priorité ?';

  @override
  String get assistantIdeaMissingHours =>
      'Qui a des jours sans déclaration ce mois-ci ?';

  @override
  String get assistantIdeaAbsences => 'Qui sera absent prochainement ?';

  @override
  String assistantHoursToAnswer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de vos déclarations à revoir',
      one: '1 de vos déclarations à revoir',
    );
    return '$_temp0';
  }

  @override
  String assistantMonthToClose(String month) {
    return '$month : mois à clôturer';
  }

  @override
  String get assistantUnavailable => 'Jobe n\'est pas encore disponible.';

  @override
  String get assistantAskOwner =>
      'Jobe n\'est pas activé dans votre entreprise. Seul le propriétaire peut l\'activer.';

  @override
  String get assistantEnableTitle => 'Activer Jobe pour votre entreprise ?';

  @override
  String get assistantEnableMessage =>
      'Jobe aide les responsables à suivre leur équipe. Pour répondre, il envoie des chiffres à un service d\'IA (Cloudflare) : heures, activités et dates d\'absence. Les noms sont remplacés par des codes. Les salaires et les motifs d\'absence ne sont jamais envoyés.\n\nChacun n\'obtient que ce que ses droits permettent, et sa conversation n\'est visible que de lui. Vous pouvez désactiver Jobe à tout moment.';

  @override
  String get assistantEnable => 'Activer Jobe';

  @override
  String get assistantDisable => 'Désactiver Jobe';

  @override
  String get assistantDisableTitle => 'Désactiver Jobe ?';

  @override
  String get assistantDisableMessage =>
      'Plus personne dans l\'entreprise ne pourra lui poser de question. Les conversations s\'effacent d\'elles-mêmes après 30 jours.';

  @override
  String get assistantClear => 'Effacer la conversation';

  @override
  String get assistantClearTitle => 'Effacer la conversation ?';

  @override
  String get assistantClearMessage =>
      'Vos questions et les réponses de Jobe seront supprimées. Les messages déjà utilisés aujourd\'hui restent décomptés.';

  @override
  String get failureAssistantLimit =>
      'Vous avez utilisé tous vos messages du jour. Jobe revient demain.';

  @override
  String get failureAssistantExhausted =>
      'Jobe a atteint sa limite du jour et revient demain. Ce message n\'est pas décompté.';

  @override
  String get failureAssistantUnavailable =>
      'Jobe ne répond pas pour le moment. Ce message n\'est pas décompté.';

  @override
  String get auditActAssistantEnabled => 'Jobe activé';

  @override
  String get auditActAssistantDisabled => 'Jobe désactivé';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notifFilterAll => 'Toutes';

  @override
  String notifFilterUnread(int count) {
    return 'Non lues · $count';
  }

  @override
  String get notifEmptyTitle => 'Aucune notification';

  @override
  String get notifEmptyMessage =>
      'Vous êtes à jour. Les nouveautés apparaîtront ici.';

  @override
  String get notifFootnote =>
      'Aucun montant de salaire n\'apparaît dans les notifications.';

  @override
  String get notifCategoryHours => 'Heures';

  @override
  String get notifCategoryLeave => 'Congés';

  @override
  String get notifCategoryPayroll => 'Paie';

  @override
  String get notifCategoryTeam => 'Équipe';

  @override
  String get tsStatusSubmitted => 'Soumise';

  @override
  String get tsStatusConfirmed => 'Confirmée';

  @override
  String get tsStatusDisputed => 'Contestée';

  @override
  String get tsStatusCorrectionRequested => 'Correction demandée';

  @override
  String get tsStatusCorrected => 'Corrigée';

  @override
  String get tsStatusClosed => 'Clôturée';

  @override
  String get hoursTitle => 'Mes heures';

  @override
  String get hoursPreviousWeek => 'Semaine précédente';

  @override
  String get hoursNextWeek => 'Semaine suivante';

  @override
  String hoursTotalDeclared(String total) {
    return 'Total déclaré : $total';
  }

  @override
  String get hoursEmptyTitle => 'Aucune heure cette semaine';

  @override
  String get hoursEmptyMessage =>
      'Déclarez vos heures pour qu\'elles soient contrôlées par votre chef d\'équipe.';

  @override
  String get hoursErrorBreakTooLong =>
      'La pause doit être plus courte que la plage déclarée.';

  @override
  String get declareTitle => 'Déclarer des heures';

  @override
  String get declareDate => 'Date';

  @override
  String get declareStart => 'Début';

  @override
  String get declareEnd => 'Fin';

  @override
  String get declareBreak => 'Pause';

  @override
  String get declareComment => 'Note de description (facultatif)';

  @override
  String get declareEstimatedDuration => 'Durée estimée';

  @override
  String get declareServerNote =>
      'La durée officielle est confirmée par le serveur à l\'envoi.';

  @override
  String get declareSubmit => 'Envoyer la déclaration';

  @override
  String get declareFixErrors =>
      'Certaines informations sont à corriger. Rien n\'a été envoyé.';

  @override
  String get summaryAmountDuration => 'Durée';

  @override
  String get disputeManagerDefault => 'votre chef d\'équipe';

  @override
  String get leaveTitle => 'Mes congés';

  @override
  String get leaveMyRequests => 'Mes absences';

  @override
  String get leaveNoRequests => 'Aucune absence pour le moment.';

  @override
  String get leaveTeamAbsences => 'Absences de l\'équipe';

  @override
  String get leaveStatusPending => 'En attente';

  @override
  String get leaveStatusApproved => 'Accordée';

  @override
  String get leaveStatusRejected => 'Refusée';

  @override
  String get leaveStatusCancelled => 'Annulée';

  @override
  String get leaveRequestTitle => 'Nouvelle absence';

  @override
  String get leaveType => 'Type d\'absence';

  @override
  String get leaveFrom => 'Du';

  @override
  String get leaveTo => 'Au';

  @override
  String get leavePreviewDays => 'Jours décomptés';

  @override
  String get leavePreviewBalanceAfter => 'Solde après demande';

  @override
  String get leaveRequestSubmit => 'Envoyer la demande';

  @override
  String get teamLeaveTitle => 'Congés de l\'équipe';

  @override
  String teamLeavePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes en attente',
      one: '1 demande en attente',
      zero: 'Aucune demande en attente',
    );
    return '$_temp0';
  }

  @override
  String get leaveApprove => 'Accorder';

  @override
  String get leaveRefuse => 'Refuser';

  @override
  String get leaveRefuseTitle => 'Refuser la demande';

  @override
  String get leaveRefuseReason => 'Motif du refus (obligatoire)';

  @override
  String get payTitle => 'Ma paie';

  @override
  String get payEstimateCaption =>
      'Estimation indicative : elle peut changer jusqu\'à la validation.';

  @override
  String get payHistory => 'Historique';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSecurity => 'Sécurité';

  @override
  String get profileTwoFactor => 'Double authentification';

  @override
  String get profileBiometric => 'Déverrouillage biométrique';

  @override
  String get profileDevices => 'Appareils connectés';

  @override
  String get profileEmail => 'Adresse e-mail';

  @override
  String get profileEmailToConfirm => 'À confirmer';

  @override
  String get profileChangePassword => 'Changer le mot de passe';

  @override
  String get profileMyData => 'Mes données';

  @override
  String get profileExportData => 'Exporter mes données';

  @override
  String get profileExportRequested => 'Demande d\'export enregistrée.';

  @override
  String get profileRectification => 'Demander une rectification';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get signOutConfirmMessage =>
      'Votre session sera fermée sur cet appareil.';

  @override
  String get teamTitle => 'Mon équipe';

  @override
  String teamPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations à contrôler',
      one: '1 déclaration à contrôler',
      zero: 'Aucune déclaration à contrôler',
    );
    return '$_temp0';
  }

  @override
  String get teamHoursToReview => 'Déclarations à contrôler';

  @override
  String get teamLeavesToDecide => 'Absences à traiter';

  @override
  String get teamAbsentToday => 'Absents aujourd\'hui';

  @override
  String teamMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String teamMemberAbsent(String name) {
    return '$name, absent aujourd\'hui';
  }

  @override
  String get teamInvite => 'Inviter';

  @override
  String get teamToReview => 'À contrôler';

  @override
  String get teamAwaiting => 'En attente';

  @override
  String teamDeclarationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations',
      one: '1 déclaration',
    );
    return '$_temp0';
  }

  @override
  String teamShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count autres personnes',
      one: 'Afficher 1 autre personne',
    );
    return '$_temp0';
  }

  @override
  String teamBreak(String duration) {
    return 'Pause $duration';
  }

  @override
  String get teamManageTitle => 'Gérer';

  @override
  String get teamEmptyTitle => 'Tout est à jour';

  @override
  String get teamEmptyMessage =>
      'Aucune déclaration à contrôler pour le moment.';

  @override
  String get teamConfirm => 'Confirmer';

  @override
  String get employeeTeam => 'Équipe';

  @override
  String get employeeContract => 'Contrat';

  @override
  String get employeeArrival => 'Arrivée';

  @override
  String get employeeMonthHours => 'Heures du mois';

  @override
  String get employeeDisputed => 'Déclarations contestées';

  @override
  String get employeeCompensation => 'Rémunération';

  @override
  String get employeeRestricted => 'Accès restreint';

  @override
  String get employeePrivacyNote =>
      'Les données personnelles sont affichées selon vos permissions.';

  @override
  String get scheduleTitle => 'Planning';

  @override
  String get scheduleLeave => 'Congé';

  @override
  String get rolesTitle => 'Responsabilités';

  @override
  String get rolesNote =>
      'Le propriétaire a tous les droits. Chaque changement est immédiat et journalisé.';

  @override
  String get subAdminTitle => 'Abonnement et facturation';

  @override
  String get subAdminBilling => 'Facturation';

  @override
  String get subAdminNextBilling => 'Prochaine facturation';

  @override
  String get subAdminStatus => 'Statut';

  @override
  String get subAdminStatusActive => 'Actif';

  @override
  String get subAdminStatusCancelled => 'Résilié';

  @override
  String get subAdminChangePlan => 'Changer de formule';

  @override
  String get subAdminCancel => 'Résilier l\'abonnement';

  @override
  String get subAdminCancelTitle => 'Résilier l\'abonnement ?';

  @override
  String get subAdminCancelMessage =>
      'Votre accès reste ouvert jusqu\'à la fin de la période déjà payée, sans remboursement. Vos données sont conservées et vous pourrez vous réabonner.';

  @override
  String get subAdminInvoices => 'Factures';

  @override
  String get subAdminInvoicePaid => 'Payée';

  @override
  String get subAdminInvoiceUnpaid => 'À régler';

  @override
  String get subAdminDataKept =>
      'Les données de l\'entreprise ne sont jamais supprimées automatiquement.';

  @override
  String get auditTitle => 'Journal d\'audit';

  @override
  String get auditSubtitle => 'Opérations sensibles de l\'entreprise';

  @override
  String get auditEmptyTitle => 'Aucune entrée';

  @override
  String get auditEmptyMessage => 'Les opérations sensibles apparaîtront ici.';

  @override
  String get auditNote =>
      'Le journal ne contient aucun montant de rémunération.';

  @override
  String get auditCategoryPayroll => 'Paie';

  @override
  String get auditCategoryRoles => 'Rôles';

  @override
  String get auditCategoryHours => 'Heures';

  @override
  String get auditCategoryAccess => 'Accès';

  @override
  String get auditCategorySubscription => 'Abonnement';

  @override
  String get restrictedTitle => 'Paiement requis';

  @override
  String restrictedMessage(String date) {
    return 'Votre accès est maintenu jusqu\'au $date. Régularisez votre paiement pour retrouver toutes les fonctions.';
  }

  @override
  String get restrictedCapViewData => 'Consulter vos données';

  @override
  String get restrictedCapRegularize => 'Régulariser le paiement';

  @override
  String get restrictedCapExport => 'Exporter vos données';

  @override
  String get restrictedCapCreate => 'Créer des collaborateurs';

  @override
  String get restrictedUpdatePayment => 'Mettre à jour le paiement';

  @override
  String get restrictedExport => 'Exporter mes données';

  @override
  String get restrictedNote =>
      'Vos données ne sont jamais supprimées à cause d\'un défaut de paiement.';

  @override
  String get failureSessionExpired =>
      'Votre session a expiré. Reconnectez-vous.';

  @override
  String get failureEmailUnavailable =>
      'Cette adresse e-mail ne peut pas être utilisée. Si vous avez déjà un compte, connectez-vous.';

  @override
  String get failureInvalidData =>
      'Certaines informations ne sont pas valides. Vérifiez votre saisie.';

  @override
  String get failureSubscriptionInactive =>
      'L\'accès de votre entreprise est suspendu. Contactez votre administrateur.';

  @override
  String get failureSignInAgain =>
      'Votre compte est créé. Connectez-vous pour continuer.';

  @override
  String get failureAlreadyOnPlan =>
      'Cette formule est déjà la vôtre et la période en cours est payée.';

  @override
  String get failurePlanUnavailable =>
      'Ce changement n\'est pas possible pour le moment.';

  @override
  String get failurePaymentUnavailable =>
      'Le service de paiement ne répond pas. Réessayez dans un instant.';

  @override
  String get failurePaymentUnconfirmed =>
      'Votre paiement n\'est pas encore confirmé. S\'il aboutit, votre abonnement s\'activera automatiquement.';

  @override
  String get failureInvitationInvalid =>
      'Cette invitation n\'est plus valable. Demandez-en une nouvelle à votre administrateur.';

  @override
  String get failureAlreadyMember =>
      'Cette personne a déjà un compte dans l\'entreprise.';

  @override
  String get failureEmailNotSent =>
      'L\'e-mail n\'a pas pu être envoyé. Créez plutôt un lien à partager.';

  @override
  String get companyAccountSection => 'Votre compte propriétaire';

  @override
  String get firstNameLabel => 'Prénom';

  @override
  String get lastNameLabel => 'Nom';

  @override
  String activateSubtitleExisting(String company) {
    return 'Vous avez été invité(e) à rejoindre $company. Saisissez le mot de passe de votre compte Jobely existant.';
  }

  @override
  String get paymentHostedNotice =>
      'Le paiement se fait sur la page sécurisée de notre prestataire. Jobely ne voit et ne conserve jamais vos informations de carte ou de mobile money.';

  @override
  String get paymentHostedWaiting =>
      'Terminez le paiement sur la page ouverte, puis revenez ici. L\'abonnement s\'active dès que le paiement est confirmé.';

  @override
  String get paymentReopen => 'Rouvrir la page de paiement';

  @override
  String get paymentStopWaiting => 'Payer plus tard';

  @override
  String get paymentNoProvider =>
      'Le paiement en ligne n\'est pas encore ouvert.';

  @override
  String paymentPeriodUntil(String date) {
    return 'Période payée jusqu\'au $date';
  }

  @override
  String paymentCreditLine(String amount) {
    return 'Temps restant déduit : $amount';
  }

  @override
  String paymentScheduledNotice(String date) {
    return 'Ce changement prendra effet le $date. Il n\'y a rien à payer aujourd\'hui.';
  }

  @override
  String get paymentScheduleButton => 'Programmer le changement';

  @override
  String get paymentKeepNotice =>
      'Vous gardez votre formule actuelle ; le changement prévu est annulé.';

  @override
  String get paymentKeepButton => 'Garder ma formule';

  @override
  String get planChangeSaved => 'Votre choix est enregistré.';

  @override
  String get subAdminStatusTrial => 'Essai gratuit';

  @override
  String get subAdminStatusGrace => 'Paiement en retard';

  @override
  String get subAdminStatusInactive => 'Inactif';

  @override
  String get subAdminTrialEnd => 'Fin de l\'essai';

  @override
  String get subAdminAccessUntil => 'Accès jusqu\'au';

  @override
  String get subAdminNextPlan => 'Prochaine formule';

  @override
  String subAdminNextPlanValue(String plan, String date) {
    return '$plan, le $date';
  }

  @override
  String get subAdminResume => 'Annuler la résiliation';

  @override
  String get restrictedEndedMessage =>
      'L\'essai ou l\'abonnement de votre entreprise est terminé. Choisissez une formule pour retrouver toutes les fonctions.';

  @override
  String get inviteRoleNote =>
      'La personne invitée rejoint l\'entreprise comme collaborateur.';

  @override
  String get inviteShareLink => 'Créer un lien à partager';

  @override
  String get inviteLinkTitle => 'Lien d\'invitation';

  @override
  String get inviteLinkMessage =>
      'Ce lien n\'est affiché qu\'une seule fois. Envoyez-le uniquement à la personne invitée.';

  @override
  String get inviteLinkCopy => 'Copier le lien';

  @override
  String get inviteLinkCopied => 'Lien copié';

  @override
  String get contactOpenMail => 'Ouvrir ma messagerie';

  @override
  String get contactTopicPlans => 'Offres';

  @override
  String get contactTopicSupport => 'Assistance';

  @override
  String get contactTopicBilling => 'Facturation';

  @override
  String get contactDirect => 'Ou écrivez directement à :';

  @override
  String get contactCopyEmail => 'Copier l\'adresse';

  @override
  String get contactEmailCopied => 'Adresse copiée';

  @override
  String get contactNoMailApp =>
      'Aucune messagerie n\'a pu être ouverte sur cet appareil. Copiez l\'adresse ci-dessus pour nous écrire.';

  @override
  String get changePasswordImposed =>
      'Vous êtes connecté(e) avec un mot de passe provisoire. Remplacez-le par le vôtre pour accéder à votre espace.';

  @override
  String get changePasswordOtherSessions =>
      'Vos autres appareils seront déconnectés.';

  @override
  String get changePasswordCurrent => 'Mot de passe actuel';

  @override
  String get changePasswordButton => 'Enregistrer';

  @override
  String get changePasswordDone => 'Mot de passe enregistré';

  @override
  String get failureCurrentPassword => 'Le mot de passe actuel est incorrect.';

  @override
  String get failurePasswordChange =>
      'Choisissez d\'abord votre propre mot de passe dans l\'application.';

  @override
  String get failureTemporaryExpired =>
      'Votre mot de passe provisoire a expiré. Utilisez « Mot de passe oublié », ou rouvrez le lien de votre invitation pour en obtenir un autre.';

  @override
  String renewalSoon(String plan, String date) {
    return 'Votre formule $plan se termine le $date. Renouvelez-la maintenant : la nouvelle période commence à la fin de celle-ci, vous ne perdez aucun jour.';
  }

  @override
  String renewalGrace(String plan, String date) {
    return 'La période payée de votre formule $plan est terminée. Renouvelez-la avant le $date pour éviter le blocage. Vos données sont toujours conservées.';
  }

  @override
  String get renewalButton => 'Renouveler';

  @override
  String renewalButtonAmount(String amount) {
    return 'Renouveler pour $amount';
  }

  @override
  String get hoursErrorTooLong =>
      'Une déclaration couvre 16 heures au plus. Vérifiez le début et la fin.';

  @override
  String get tsStatusCancelled => 'Annulée';

  @override
  String get hoursEndsNextDay => 'La fin est le lendemain (travail de nuit).';

  @override
  String hoursRangeNextDay(String range) {
    return '$range (lendemain)';
  }

  @override
  String get hoursEntryTitle => 'Détail des heures';

  @override
  String get hoursRange => 'Horaires';

  @override
  String get hoursProject => 'Projet';

  @override
  String get hoursComment => 'Note';

  @override
  String get declareBreakNone => 'Aucune';

  @override
  String get workCategoriesTitle => 'Activités';

  @override
  String get workCategoriesIntro =>
      'Vos collaborateurs les choisissent dans une liste en déclarant leurs heures, au lieu de les écrire.';

  @override
  String get workCategoriesHint => 'De 1 à 3 activités.';

  @override
  String get declareCategoryRequired => 'Choisissez au moins une activité.';

  @override
  String get declareActivity => 'Activité';

  @override
  String get declareActivityChoose => 'Choisir une activité';

  @override
  String get declareActivityAnother => 'Ajouter une autre activité';

  @override
  String get declareActivityRemove => 'Retirer cette activité';

  @override
  String get failureLastWorkCategory =>
      'Gardez au moins une activité proposée : il en faut une pour déclarer des heures.';

  @override
  String get workCategoryAdd => 'Ajouter une activité';

  @override
  String get workCategoryNameLabel => 'Nom';

  @override
  String get workCategoryInactive => 'Désactivée';

  @override
  String get workCategoryActive => 'Proposer cette activité';

  @override
  String get workCategoryActiveHint =>
      'Désactivée, elle reste dans l\'historique mais n\'est plus proposée.';

  @override
  String get workCategoryRenameHint =>
      'Les heures déjà déclarées gardent l\'ancien nom.';

  @override
  String get failureWorkCategoryNotOffered =>
      'Une activité choisie n\'est plus proposée. Vérifiez votre choix, puis renvoyez.';

  @override
  String get failureWorkCategoryNameTaken => 'Une activité porte déjà ce nom.';

  @override
  String hoursOnBehalf(String name, String reason) {
    return 'Saisie par $name. Motif : $reason';
  }

  @override
  String get hoursHistory => 'Historique';

  @override
  String hoursQuote(String text) {
    return '« $text »';
  }

  @override
  String get hoursEventSubmitted => 'Déclarée';

  @override
  String get hoursEventCorrected => 'Corrigée';

  @override
  String get hoursEventCancelled => 'Annulée (0 h)';

  @override
  String get hoursEventConfirmed => 'Confirmée';

  @override
  String get hoursEventDisputed => 'Contestée';

  @override
  String get hoursEventRequested => 'Correction demandée';

  @override
  String get hoursEventCommented => 'Commentaire';

  @override
  String get hoursEventClosed => 'Clôturée';

  @override
  String get hoursEventReopened => 'Rouverte';

  @override
  String get hoursCorrectAction => 'Corriger';

  @override
  String get hoursCorrectTitle => 'Corriger mes heures';

  @override
  String get hoursCorrectSubmit => 'Enregistrer la correction';

  @override
  String get hoursCorrectReason => 'Motif de la correction (facultatif)';

  @override
  String get hoursCancelTitle => 'Annuler ces heures';

  @override
  String get hoursCancelReason => 'Pourquoi annuler ces heures ?';

  @override
  String get hoursCancelAction => 'Ramener à 0 h';

  @override
  String get failureHoursOverlap =>
      'Des heures sont déjà déclarées sur cette plage. Corrigez plutôt la déclaration existante.';

  @override
  String get failureHoursChanged =>
      'Cette déclaration vient d\'être modifiée. Relisez-la avant de recommencer.';

  @override
  String get failureHoursNotEditable =>
      'Cette déclaration a changé d\'état : cette action n\'est plus possible.';

  @override
  String get failureHoursPeriodClosed =>
      'Ce mois est clôturé : les heures ne peuvent plus y être modifiées.';

  @override
  String get failureHoursInFuture =>
      'Vous ne pouvez déclarer que des heures déjà terminées.';

  @override
  String get failureHoursTooOld =>
      'Les heures se déclarent jusqu\'à 31 jours en arrière. Au-delà, adressez-vous aux RH ou au propriétaire.';

  @override
  String declareForOther(String name) {
    return 'Pour $name';
  }

  @override
  String get hoursReasonRequired =>
      'Motif (visible par le collaborateur et son chef d\'équipe)';

  @override
  String hoursSentBack(String name, String reason) {
    return '$name : « $reason »';
  }

  @override
  String get hoursMaintain => 'Maintenir mes heures';

  @override
  String get hoursMaintainReason => 'Expliquez pourquoi ces heures sont justes';

  @override
  String get hoursConfirmOwn => 'Confirmer mes heures';

  @override
  String get hoursReopen => 'Rouvrir ces heures';

  @override
  String get hoursCorrectForOther => 'Corriger à sa place';

  @override
  String get hoursEventMaintained => 'Heures maintenues';

  @override
  String get sendBackTitle => 'Renvoyer au collaborateur';

  @override
  String get sendBackAction => 'Renvoyer';

  @override
  String get sendBackReason => 'Motif (le collaborateur le lira)';

  @override
  String get sendBackCorrection => 'Demander une correction';

  @override
  String get sendBackCorrectionHint => 'Une erreur est à rectifier.';

  @override
  String get sendBackDispute => 'Contester';

  @override
  String get sendBackDisputeHint =>
      'Vous n\'êtes pas d\'accord : il corrige ou maintient ses heures.';

  @override
  String get teamWaiting => 'En attente d\'une réponse';

  @override
  String get teamNeedsOther =>
      'Vous avez saisi ces heures : une autre personne doit les confirmer.';

  @override
  String get membersTitle => 'Collaborateurs';

  @override
  String get membersSearch => 'Rechercher';

  @override
  String get membersEmpty => 'Aucun collaborateur trouvé';

  @override
  String get memberHoursTitle => 'Heures du collaborateur';

  @override
  String get memberHoursEmpty => 'Aucune déclaration sur cette semaine.';

  @override
  String get memberHoursAction => 'Ses heures';

  @override
  String get homeHoursToAnswer => 'Heures à revoir';

  @override
  String get failureHoursSelfReview =>
      'Vous avez saisi ces heures : une autre personne doit les contrôler.';

  @override
  String get failureEmployeeNotFound =>
      'Collaborateur introuvable, ou hors de votre périmètre.';

  @override
  String get failureEmployeeArchived =>
      'Ce collaborateur est archivé. Réintégrez-le d\'abord.';

  @override
  String get closingTitle => 'Clôture du mois';

  @override
  String get closingPreviousMonth => 'Mois précédent';

  @override
  String get closingNextMonth => 'Mois suivant';

  @override
  String get closingOpen => 'Ouvert';

  @override
  String get closingStatusClosed => 'Clôturé';

  @override
  String get closingEventReopened => 'Rouvert';

  @override
  String get closingTotal => 'Heures confirmées';

  @override
  String get closingPending => 'Déclarations à confirmer';

  @override
  String get closingPendingTitle => 'À confirmer avant de clôturer';

  @override
  String closingMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Et $count autres déclarations.',
      one: 'Et une autre déclaration.',
    );
    return '$_temp0';
  }

  @override
  String get closingNoHours => 'Aucune heure déclarée';

  @override
  String get closingNotEnded =>
      'Ce mois n\'est pas terminé : il se clôture à partir du mois suivant.';

  @override
  String get closingAction => 'Clôturer le mois';

  @override
  String closingConfirmTitle(String month) {
    return '$month : clôturer ce mois ?';
  }

  @override
  String get closingConfirmMessage =>
      'Plus aucune heure de ce mois ne pourra être ajoutée ni modifiée. Seul le propriétaire pourra rouvrir le mois.';

  @override
  String get closingConfirmAction => 'Clôturer';

  @override
  String closingWithoutHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collaborateurs n\'ont déclaré aucune heure.',
      one: 'Un collaborateur n\'a déclaré aucune heure.',
    );
    return '$_temp0';
  }

  @override
  String get closingReopen => 'Rouvrir le mois';

  @override
  String get closingReopenReason => 'Motif (conservé dans l\'historique)';

  @override
  String get closingOwnerOnly => 'Seul le propriétaire peut rouvrir ce mois.';

  @override
  String get failureMonthPending =>
      'Il reste des heures à confirmer avant de clôturer ce mois.';

  @override
  String get failureMonthNotClosed => 'Ce mois n\'est plus clôturé.';

  @override
  String get leaveNoBalance =>
      'Aucun type d\'absence n\'a de solde dans votre entreprise.';

  @override
  String leavePerMonth(String days) {
    return '$days par mois';
  }

  @override
  String get leaveMovements => 'Mouvements du solde';

  @override
  String get leaveMoveCredit => 'Jours acquis';

  @override
  String get leaveMoveTaken => 'Congé pris';

  @override
  String get leaveMoveAdjustment => 'Correction';

  @override
  String get leaveMoveCarryOver => 'Report';

  @override
  String get leaveMoveExpiry => 'Jours perdus';

  @override
  String get leaveMoveReversal => 'Jours rendus';

  @override
  String get leaveAdjust => 'Corriger le solde';

  @override
  String get leaveAdjustAdd => 'Ajouter';

  @override
  String get leaveAdjustRemove => 'Retirer';

  @override
  String get leaveAdjustDays => 'Nombre de jours';

  @override
  String get leaveAdjustReason => 'Motif (visible par le collaborateur)';

  @override
  String get leaveAdjustReasonHint => 'Ex. : solde de départ';

  @override
  String get leaveSettingsTitle => 'Organisation des congés';

  @override
  String get leaveSettingsIntro =>
      'Un point de départ vous est proposé : adaptez-le à vos règles et vérifiez-le avec votre comptable.';

  @override
  String get leaveTypesTitle => 'Types d\'absence';

  @override
  String get leaveTypeAdd => 'Ajouter un type d\'absence';

  @override
  String get leaveTypeInactive => 'Désactivé';

  @override
  String get leaveRuleApproval => 'Avec accord';

  @override
  String get leaveRuleDeclaration => 'Simple déclaration';

  @override
  String get leaveRuleUnpaid => 'Non payé';

  @override
  String get leaveWorkingDays => 'Jours décomptés';

  @override
  String get leaveWorkingDaysHint =>
      'Seuls ces jours comptent dans un congé. Les jours fériés ne sont jamais décomptés.';

  @override
  String get leaveTypeName => 'Nom';

  @override
  String get leaveTypeApproval => 'Demander un accord';

  @override
  String get leaveTypeApprovalHint =>
      'Sinon, l\'absence est enregistrée dès sa déclaration.';

  @override
  String get leaveTypePaid => 'Absence payée';

  @override
  String get leaveTypeConfidential => 'Masquer le type au chef d\'équipe';

  @override
  String get leaveTypeConfidentialHint =>
      'Le chef d\'équipe voit « absent » et les dates. Les RH et le propriétaire voient tout.';

  @override
  String get leaveTypeBalance => 'Déduire d\'un solde de jours';

  @override
  String get leaveTypeBlock => 'Refuser si le solde est insuffisant';

  @override
  String get leaveTypeBlockHint => 'Sinon, Jobely avertit et vous décidez.';

  @override
  String get leaveTypeActive => 'Proposer ce type';

  @override
  String get leaveTypeActiveHint =>
      'Désactivé, il reste dans l\'historique mais n\'est plus proposé.';

  @override
  String get leaveTypePerMonth => 'Jours acquis par mois';

  @override
  String get leaveTypePerMonthHint =>
      'Ajoutés au solde à la fin de chaque mois. Laissez vide pour ne rien ajouter automatiquement.';

  @override
  String get leaveTypeBack => 'Déclarer une absence passée';

  @override
  String get leaveTypeBackNone => 'Non, à partir du jour même';

  @override
  String leaveTypeBackDays(int count) {
    return 'Jusqu\'à $count jours en arrière';
  }

  @override
  String get leaveTypeBackUnlimited => 'Sans limite';

  @override
  String get holidaysTitle => 'Jours fériés';

  @override
  String get holidaysIntro => 'Ces jours ne sont pas décomptés des congés.';

  @override
  String get holidaysEmpty => 'Aucun jour férié enregistré pour cette année.';

  @override
  String get holidaysPreviousYear => 'Année précédente';

  @override
  String get holidaysNextYear => 'Année suivante';

  @override
  String get holidayAdd => 'Ajouter un jour férié';

  @override
  String get holidayName => 'Nom';

  @override
  String get holidayDate => 'Date';

  @override
  String get holidayHalfDay => 'Demi-journée';

  @override
  String get holidayRemoveTitle => 'Supprimer ce jour férié ?';

  @override
  String get validationDaysInvalid =>
      'Indiquez un nombre de jours valide, par exemple 2,5.';

  @override
  String get failureLeaveOwnBalance =>
      'Votre solde doit être corrigé par quelqu\'un d\'autre.';

  @override
  String get failureLeaveTypeNameTaken =>
      'Un type d\'absence porte déjà ce nom.';

  @override
  String get failureHolidayExists =>
      'Un jour férié est déjà enregistré à cette date.';

  @override
  String get leaveMorning => 'matin';

  @override
  String get leaveAfternoon => 'après-midi';

  @override
  String get leaveFullDay => 'Journée';

  @override
  String get leaveTypeHidden => 'Absence';

  @override
  String get leaveTypeHiddenHint =>
      'Le type de cette absence est confidentiel.';

  @override
  String get leaveFromAfternoon => 'à partir de l\'après-midi';

  @override
  String get leaveUntilNoon => 'jusqu\'à midi';

  @override
  String get leaveStartsAfternoon => 'Commence l\'après-midi';

  @override
  String get leaveEndsNoon => 'Finit à midi';

  @override
  String get leaveComment => 'Message (facultatif)';

  @override
  String get leaveCommentHint =>
      'Lu par votre chef d\'équipe, les RH et le propriétaire. N\'y mettez pas de détail médical.';

  @override
  String get leaveCommentForOther => 'Motif (visible par le collaborateur)';

  @override
  String get leaveRecordSubmit => 'Enregistrer l\'absence';

  @override
  String get leaveImmediate =>
      'Cette absence sera enregistrée aussitôt, sans accord à attendre.';

  @override
  String get leaveWaits =>
      'Votre chef d\'équipe, les RH ou le propriétaire décidera.';

  @override
  String get leaveIssueNoDay =>
      'Aucun jour n\'est décompté à ces dates (jours fériés ou non décomptés).';

  @override
  String get leaveIssueTooOld =>
      'Ces dates sont trop anciennes pour ce type d\'absence. Voyez avec les RH ou le propriétaire.';

  @override
  String get leaveIssueOverlap => 'Une absence existe déjà à ces dates.';

  @override
  String get leaveIssueBalance => 'Le solde ne couvre pas toute cette absence.';

  @override
  String get leaveIssueBalanceBlocked =>
      'Le solde est insuffisant pour ce type d\'absence. Un autre type est peut-être possible, par exemple un congé sans solde.';

  @override
  String get leaveIssueHours =>
      'Des heures sont déjà déclarées sur cette période.';

  @override
  String leaveAdviceAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collègues absents ou en demande à ces dates :',
      one: '1 collègue absent ou en demande à ces dates :',
    );
    return '$_temp0';
  }

  @override
  String get leaveAdvicePending => 'demande en attente';

  @override
  String leaveAdviceMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres',
      one: 'et 1 autre',
    );
    return '$_temp0';
  }

  @override
  String get leaveStatusDeclared => 'Déclarée';

  @override
  String get leaveStatusWithdrawn => 'Retirée';

  @override
  String get leaveWithdraw => 'Retirer ma demande';

  @override
  String get leaveCancel => 'Annuler cette absence';

  @override
  String get leaveCancelReason => 'Motif (conservé dans l\'historique)';

  @override
  String get leaveCancelAsk =>
      'Pour annuler une absence accordée, adressez-vous à votre chef d\'équipe.';

  @override
  String get leaveEventSubmitted => 'Demande envoyée';

  @override
  String get leaveEventDeclared => 'Absence déclarée';

  @override
  String get leaveEventRecorded => 'Absence enregistrée';

  @override
  String get leaveEventApproved => 'Demande accordée';

  @override
  String get leaveEventRejected => 'Demande refusée';

  @override
  String get leaveEventWithdrawn => 'Demande retirée';

  @override
  String get leaveEventCancelled => 'Absence annulée';

  @override
  String get leaveNoAbsence => 'Aucune absence dans les 30 prochains jours.';

  @override
  String leavePendingDays(String days) {
    return '$days en attente d\'accord';
  }

  @override
  String get memberLeaveTitle => 'Congés et absences';

  @override
  String get memberLeaveRecord => 'Enregistrer une absence';

  @override
  String get memberLeaveEmpty => 'Aucune absence enregistrée.';

  @override
  String homeLeaveToDecide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes d\'absence à traiter',
      one: '1 demande d\'absence à traiter',
    );
    return '$_temp0';
  }

  @override
  String get failureLeaveNotActionable =>
      'Cette demande vient d\'être traitée ou ne peut plus être annulée.';

  @override
  String get failureLeaveOwnRequest =>
      'Votre demande doit être traitée par quelqu\'un d\'autre.';

  @override
  String get leaveMoveDeparture => 'Solde au départ';

  @override
  String get leaveIssueMonthClosed =>
      'Les heures de ce mois sont déjà clôturées : prévenez la personne qui prépare la paie.';

  @override
  String get yearEndTitle => 'Fin d\'année';

  @override
  String get yearEndIntro =>
      'Les jours non pris sont tous reportés sur l\'année suivante. Vous pouvez décider d\'un maximum.';

  @override
  String yearEndBalances(int year) {
    return 'Soldes au 31 décembre $year';
  }

  @override
  String get yearEndNotEnded =>
      'Cette année n\'est pas terminée, ou son dernier mois n\'est pas encore crédité.';

  @override
  String get yearEndLimitTitle => 'Limiter le report (facultatif)';

  @override
  String get yearEndKeep => 'Jours gardés au plus';

  @override
  String get yearEndLegalHint =>
      'Vérifiez la loi et vos contrats avant de retirer des jours acquis.';

  @override
  String get yearEndCompute => 'Voir qui dépasse';

  @override
  String get yearEndNobody => 'Personne ne dépasse ce maximum.';

  @override
  String get yearEndRemoved => 'Jours à retirer';

  @override
  String yearEndLine(String days, String removed) {
    return '$days au 31 décembre · $removed';
  }

  @override
  String get yearEndSpareHint =>
      'Désactivez une ligne pour garder tous les jours de cette personne.';

  @override
  String yearEndConfirmTitle(String days) {
    return 'Retirer $days ?';
  }

  @override
  String yearEndConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count collaborateurs sont concernés. Ils verront ce retrait et son motif.',
      one: 'Un collaborateur est concerné. Il verra ce retrait et son motif.',
    );
    return '$_temp0';
  }

  @override
  String get yearEndConfirmAction => 'Retirer ces jours';

  @override
  String get formerMembersTitle => 'Anciens collaborateurs';

  @override
  String get formerMembersEmpty => 'Aucun départ enregistré.';

  @override
  String get departureTitle => 'Enregistrer un départ';

  @override
  String get departureDate => 'Dernier jour de travail';

  @override
  String departurePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count demandes d\'absence en attente seront annulées. Traitez-les d\'abord si besoin.',
      one: 'Une demande d\'absence en attente sera annulée. Traitez-la d\'abord si besoin.',
    );
    return '$_temp0';
  }

  @override
  String departureFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count absences prévues après cette date seront annulées et leurs jours rendus.',
      one: 'Une absence prévue après cette date sera annulée et ses jours rendus.',
    );
    return '$_temp0';
  }

  @override
  String get departureBalance => 'Solde de congés au départ';

  @override
  String get departureBalanceHint =>
      'Dernier mois compté au prorata. Jobely ne paie pas ce solde : à régler avec votre comptable.';

  @override
  String get departureHint =>
      'Son accès sera coupé aussitôt. Sa fiche, ses heures et ses congés sont conservés, et vous pourrez le réintégrer.';

  @override
  String get departureAction => 'Enregistrer le départ';

  @override
  String departureConfirmTitle(String name) {
    return 'Départ de $name ?';
  }

  @override
  String get departureConfirmMessage =>
      'Son accès sera coupé et ses congés soldés.';

  @override
  String departedOn(String date) {
    return 'Parti le $date. Fiche conservée.';
  }

  @override
  String get departedNoDate => 'Fiche archivée avant l\'arrivée.';

  @override
  String get restoreAction => 'Réintégrer';

  @override
  String restoreConfirmTitle(String name) {
    return 'Réintégrer $name ?';
  }

  @override
  String get restoreConfirmMessage =>
      'Son compte retrouve un accès de simple collaborateur. Les absences annulées au départ ne reviennent pas.';

  @override
  String closingPendingAbsences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes d\'absence sont encore en attente sur ce mois.',
      one: 'Une demande d\'absence est encore en attente sur ce mois.',
    );
    return '$_temp0';
  }

  @override
  String get closingAbsencesChanged =>
      'Des absences de ce mois ont changé depuis la clôture : vérifiez-les avant la paie.';

  @override
  String get failureDepartureSelf =>
      'Vous ne pouvez pas enregistrer votre propre départ.';

  @override
  String get failureDepartureOwner =>
      'Le départ d\'un propriétaire ne peut pas être enregistré ainsi.';

  @override
  String get rolesNobody => 'Personne pour le moment';

  @override
  String get rolesChoosePerson => 'Confier une responsabilité';

  @override
  String get groupsTitle => 'Groupes';

  @override
  String get groupsManage => 'Groupes et chefs d\'équipe';

  @override
  String get groupsIntro =>
      'Un chef d\'équipe voit et valide les heures et les absences des personnes de ses groupes. Le premier qui valide suffit.';

  @override
  String get groupsEmpty => 'Aucun groupe';

  @override
  String get groupsEmptyMessage =>
      'Réunissez une ou plusieurs personnes et donnez-leur un ou plusieurs chefs d\'équipe.';

  @override
  String get groupsLeadersDisabled =>
      'La responsabilité « Chef d\'équipe » est désactivée : les chefs d\'équipe n\'ont plus aucun droit.';

  @override
  String get groupAdd => 'Créer un groupe';

  @override
  String get groupNameLabel => 'Nom du groupe';

  @override
  String groupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
      zero: 'Aucune personne',
    );
    return '$_temp0';
  }

  @override
  String get groupLeaders => 'Chefs d\'équipe';

  @override
  String get groupLeadersHint =>
      'Une ou plusieurs personnes ayant un compte. Sans chef d\'équipe, les RH et le propriétaire valident.';

  @override
  String get groupLeadersChoose => 'Choisir les chefs d\'équipe';

  @override
  String get groupNoLeader => 'Aucun chef d\'équipe';

  @override
  String get groupMembers => 'Personnes du groupe';

  @override
  String get groupMembersHint =>
      'Une personne peut être dans plusieurs groupes.';

  @override
  String get groupMembersChoose => 'Choisir les personnes';

  @override
  String get groupMembersRequired => 'Choisissez au moins une personne.';

  @override
  String get groupClose => 'Fermer ce groupe';

  @override
  String groupCloseTitle(String name) {
    return 'Fermer « $name » ?';
  }

  @override
  String get groupCloseMessage =>
      'Les droits donnés sur ce groupe s\'arrêtent aussitôt. Les heures et les absences déjà validées ne changent pas.';

  @override
  String get roleTeamLeaderHint =>
      'Voit et valide les heures et les absences des personnes de ses groupes.';

  @override
  String get roleTypeAdd => 'Créer une responsabilité';

  @override
  String get roleTypeNameLabel => 'Nom de la responsabilité';

  @override
  String get roleTypeRights => 'Ce qu\'elle permet';

  @override
  String get roleTypeRightsRequired => 'Cochez au moins un droit.';

  @override
  String get roleTypeNoPay =>
      'Les salaires et la paie restent réservés aux responsables paie et finance.';

  @override
  String get roleRightHours => 'Contrôler les heures';

  @override
  String get roleRightHoursHint =>
      'Confirmer, contester, demander une correction, saisir pour un autre';

  @override
  String get roleRightLeave => 'Traiter les absences';

  @override
  String get roleRightLeaveHint =>
      'Accorder, refuser, annuler, saisir pour un autre';

  @override
  String get roleRightEmployees => 'Voir les fiches';

  @override
  String get roleRightEmployeesHint => 'Sans les salaires';

  @override
  String get roleRightActivities => 'Gérer les activités';

  @override
  String get roleRightActivitiesHint => 'Pour toute l\'entreprise seulement';

  @override
  String get roleRightInvite => 'Inviter des collaborateurs';

  @override
  String get roleRightInviteHint =>
      'Pour toute l\'entreprise seulement ; permet aussi de voir les fiches';

  @override
  String get roleHolders => 'Confiée à';

  @override
  String rolesMoreHolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count autres personnes',
      one: 'Voir 1 autre personne',
    );
    return '$_temp0';
  }

  @override
  String roleNamesMore(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names et $count autres',
      one: '$names et 1 autre',
    );
    return '$_temp0';
  }

  @override
  String get roleWholeCompany => 'Toute l\'entreprise';

  @override
  String get roleExtent => 'S\'applique à';

  @override
  String get roleDisabled => 'Désactivée';

  @override
  String get roleDisabledHint =>
      'Désactivée : ses droits sont suspendus. Ils reviennent si elle est réactivée.';

  @override
  String get roleDisable => 'Désactiver';

  @override
  String get roleEnable => 'Réactiver';

  @override
  String roleDisableTitle(String name) {
    return 'Désactiver « $name » ?';
  }

  @override
  String get roleDisableNobody =>
      'Personne ne la porte. Elle ne sera plus proposée.';

  @override
  String roleDisableHolders(String names) {
    return '$names : ces droits s\'arrêtent aussitôt. Ils reviennent si vous réactivez cette responsabilité.';
  }

  @override
  String get failureLeaderNoAccount =>
      'Cette personne n\'a pas encore de compte. Envoyez-lui d\'abord une invitation.';

  @override
  String get failureGroupNameTaken => 'Un groupe porte déjà ce nom.';

  @override
  String get failureRoleNameTaken => 'Une responsabilité porte déjà ce nom.';

  @override
  String get failureRoleDisabled =>
      'Cette responsabilité est désactivée. Réactivez-la d\'abord.';

  @override
  String get failureRoleWholeCompany =>
      'Un de ces droits vaut pour toute l\'entreprise : il ne se donne pas sur un groupe.';

  @override
  String get auditActRoleTypeCreated => 'Responsabilité créée';

  @override
  String get auditActRoleTypeChanged => 'Droits d\'une responsabilité modifiés';

  @override
  String get auditActRoleTypeDisabled => 'Responsabilité désactivée';

  @override
  String get auditActRoleTypeEnabled => 'Responsabilité réactivée';

  @override
  String get auditActGroupCreated => 'Groupe créé';

  @override
  String get auditActGroupChanged => 'Groupe modifié';

  @override
  String get auditActGroupArchived => 'Groupe fermé';

  @override
  String get auditActGroupLeaderAdded => 'Chef d\'équipe nommé';

  @override
  String get auditActGroupLeaderRemoved => 'Chef d\'équipe retiré';

  @override
  String get roleHrHint =>
      'Collaborateurs, heures, congés et clôture du mois. Ne voit pas les salaires.';

  @override
  String get rolePayrollHint =>
      'Voit et fixe les rémunérations, prépare la paie. Ne valide pas les montants définitifs.';

  @override
  String get roleFinanceHint =>
      'Voit et fixe les rémunérations, valide les montants définitifs, gère l\'abonnement Jobely.';

  @override
  String get employeeRolesTitle => 'Responsabilités';

  @override
  String get employeeRolesNote =>
      'L\'effet est immédiat. Cette personne garde ses droits de collaborateur.';

  @override
  String get failureOwnerHasAllRights =>
      'Le propriétaire a déjà tous les droits.';

  @override
  String get confirmPasswordTitle => 'Confirmez votre mot de passe';

  @override
  String get confirmPasswordMessage =>
      'Cette action est protégée. Il ne vous sera plus demandé pendant 10 minutes.';

  @override
  String get compensationsTitle => 'Rémunérations';

  @override
  String get compensationsUndefined => 'À définir, si besoin';

  @override
  String get compensationsUndefinedHint =>
      'Rien n\'est obligatoire : sans rémunération, une personne n\'apparaît pas dans la paie.';

  @override
  String get compensationsNote =>
      'Les montants ne s\'affichent qu\'en ouvrant une fiche, et chaque consultation est journalisée.';

  @override
  String get compensationNote =>
      'Chaque consultation est journalisée. Jobely ne verse aucun argent : votre entreprise paie elle-même.';

  @override
  String get compensationOwn =>
      'Votre propre rémunération doit être fixée par quelqu\'un d\'autre.';

  @override
  String get compensationEmpty => 'Aucune rémunération';

  @override
  String get compensationEmptyHint =>
      'Salaire, heures, journées, missions ou bénévolat : choisissez ce qui correspond à cette personne.';

  @override
  String get compensationAdd => 'Ajouter une rémunération';

  @override
  String get compensationChange => 'Changer le montant';

  @override
  String get compensationEnd => 'Arrêter';

  @override
  String get compensationEnded => 'Terminées';

  @override
  String get compensationCancelled => 'Saisie par erreur, jamais appliquée';

  @override
  String get compensationEndTitle => 'Arrêter cette rémunération';

  @override
  String get compensationLastDay => 'Dernier jour compris';

  @override
  String get compensationMistake => 'Saisie par erreur';

  @override
  String get compensationMistakeHint => 'Elle ne comptera pour aucun jour.';

  @override
  String get compensationCancelAction => 'Annuler cette saisie';

  @override
  String get compensationEndNote =>
      'Rien n\'est supprimé : elle reste visible dans l\'historique.';

  @override
  String get compensationHideHistory => 'Masquer l\'historique';

  @override
  String get compensationType => 'Façon d\'être payé';

  @override
  String get compensationEffective => 'À partir du';

  @override
  String get compensationLabel => 'Précision (facultatif)';

  @override
  String get compensationLabelHint => 'Ex. : chantier de Kara';

  @override
  String get compensationReason => 'Motif (facultatif)';

  @override
  String get failureCompensationEnded =>
      'Cette rémunération est arrêtée : ajoutez-en une nouvelle.';

  @override
  String get failureBeforeStart =>
      'Cette date précède le début de la rémunération.';

  @override
  String get payTypeMonthly => 'Salaire mensuel';

  @override
  String get payTypeMonthlyHint =>
      'Le même montant chaque mois, sans compter les heures.';

  @override
  String get payTypeHourly => 'À l\'heure';

  @override
  String get payTypeHourlyHint =>
      'Calculé à partir des heures validées du mois.';

  @override
  String get payTypeDaily => 'À la journée';

  @override
  String get payTypeDailyHint =>
      'Vous indiquerez le nombre de jours chaque mois.';

  @override
  String get payTypeMission => 'À la mission';

  @override
  String get payTypeMissionHint =>
      'Vous indiquerez le nombre de missions chaque mois.';

  @override
  String get payTypeFixed => 'Forfait';

  @override
  String get payTypeFixedHint =>
      'Un montant total convenu, versé quand vous le décidez.';

  @override
  String get payTypeStipend => 'Indemnité';

  @override
  String get payTypeStipendHint =>
      'Un montant mensuel, par exemple pour un stagiaire ou un bénévole.';

  @override
  String get payTypeVolunteer => 'Bénévole';

  @override
  String get payTypeVolunteerHint =>
      'Aucun montant. Ses heures et absences peuvent quand même être suivies.';

  @override
  String payPerMonth(String amount) {
    return '$amount par mois';
  }

  @override
  String payPerHour(String amount) {
    return '$amount par heure';
  }

  @override
  String payPerDay(String amount) {
    return '$amount par jour';
  }

  @override
  String payPerMission(String amount) {
    return '$amount par mission';
  }

  @override
  String payInTotal(String amount) {
    return '$amount au total';
  }

  @override
  String compensationSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String compensationFrom(String date) {
    return 'À partir du $date';
  }

  @override
  String compensationEndedOn(String date) {
    return 'Terminée le $date';
  }

  @override
  String compensationNext(String amount, String date) {
    return '$amount à partir du $date';
  }

  @override
  String compensationAmount(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String compensationHistory(int count) {
    return 'Historique ($count)';
  }

  @override
  String get payTotal => 'Total à payer';

  @override
  String get payEstimate => 'Estimation';

  @override
  String get payRecap => 'Récapitulatif de paie';

  @override
  String get payOwnEmpty => 'Aucune paie validée';

  @override
  String get payOwnEmptyHint =>
      'Votre paie apparaîtra ici une fois validée par votre entreprise.';

  @override
  String payOwnValidatedOn(String date) {
    return 'Validée le $date';
  }

  @override
  String get payMonthTitle => 'Paie du mois';

  @override
  String get payMonthNotEnded =>
      'Ce mois n\'est pas terminé : les montants peuvent encore changer.';

  @override
  String get payHoursNotClosed =>
      'Les heures de ce mois ne sont pas clôturées. Vous pouvez valider quand même : un écart sera proposé le mois suivant.';

  @override
  String get payMonthEmpty => 'Rien à payer ce mois-ci';

  @override
  String get payMonthEmptyHint =>
      'Les personnes ayant une rémunération apparaissent ici.';

  @override
  String get payMonthTotal => 'Total du mois';

  @override
  String get payMonthValidated => 'Paies validées';

  @override
  String payMonthProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get payMonthOthers => 'Rien à payer';

  @override
  String get payMonthOthersHint =>
      'Bénévoles, forfaits sans versement ce mois-ci, personnes sans rémunération. Ouvrez une fiche pour ajouter une prime ou des frais.';

  @override
  String get payStatusOpen => 'À valider';

  @override
  String get payStatusReady => 'Prête';

  @override
  String get payStatusOutdated => 'À revoir';

  @override
  String get payStatusIncomplete => 'À compléter';

  @override
  String get payStatusValidated => 'Validée';

  @override
  String payValidate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Valider $count paies',
      one: 'Valider 1 paie',
    );
    return '$_temp0';
  }

  @override
  String payPrepare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signaler $count paies comme prêtes',
      one: 'Signaler 1 paie comme prête',
    );
    return '$_temp0';
  }

  @override
  String payValidateTitle(int count) {
    return 'Valider $count paies ?';
  }

  @override
  String payValidateOneTitle(String name) {
    return 'Valider la paie de $name ?';
  }

  @override
  String payValidateMessage(String amount, String month) {
    return '$month, total : $amount.\n\nUne paie validée ne change plus et la personne peut la consulter. Une erreur se corrige le mois suivant. Aucun argent n\'est versé par Jobely.';
  }

  @override
  String get payValidateConfirm => 'Valider';

  @override
  String get payAlertQuantity => 'Une quantité ou des heures restent à saisir.';

  @override
  String get payAlertSeveralHourly =>
      'Plusieurs rémunérations à l\'heure : répartissez les heures.';

  @override
  String get payAlertNoHours => 'Aucune heure validée ce mois-ci.';

  @override
  String payAlertHoursPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations d\'heures ne sont pas validées.',
      one: 'Une déclaration d\'heures n\'est pas validée.',
    );
    return '$_temp0';
  }

  @override
  String payAlertLeavePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes d\'absence sont en attente.',
      one: 'Une demande d\'absence est en attente.',
    );
    return '$_temp0';
  }

  @override
  String payAlertOvertime(String duration) {
    return '$duration au-delà de la semaine habituelle, sans majoration calculée.';
  }

  @override
  String get payAlertFixedExceeded => 'Le forfait convenu est dépassé.';

  @override
  String get payAlertNegative => 'Les retenues dépassent ce qui est dû.';

  @override
  String get payAlertChangedSince =>
      'Des données ont changé depuis la validation.';

  @override
  String payGap(String amount) {
    return 'Des données ont changé depuis la validation : un écart de $amount sera proposé sur un mois suivant.';
  }

  @override
  String get payOutdated =>
      'Des données ont changé depuis la préparation : relisez cette paie, puis signalez-la de nouveau.';

  @override
  String get payReadOnly =>
      'Vous pouvez consulter cette paie, pas la modifier.';

  @override
  String get paySheetEmpty => 'Rien à payer ce mois-ci';

  @override
  String get paySheetEmptyHint =>
      'Vous pouvez ajouter une prime ou un remboursement de frais.';

  @override
  String get paySheetCompensation => 'Voir la rémunération';

  @override
  String payPreparedBy(String name, String date) {
    return 'Signalée prête par $name le $date.';
  }

  @override
  String payValidatedBy(String name, String date) {
    return 'Validée par $name le $date.';
  }

  @override
  String get payValidatedNote =>
      'Une paie validée ne change plus. Une erreur se corrige le mois suivant.';

  @override
  String get payLineAbsence => 'Absence non payée';

  @override
  String get payLineOvertime => 'Heures supplémentaires';

  @override
  String get payLineAdjustment => 'Régularisation';

  @override
  String payLineAdjustmentOf(String month) {
    return 'Régularisation : $month';
  }

  @override
  String get payLineToFill => 'À saisir';

  @override
  String payLineChanged(String amount) {
    return 'Modifié · calculé : $amount';
  }

  @override
  String payLineDismissed(String amount) {
    return 'Écart de $amount écarté';
  }

  @override
  String payPercentMore(String percent) {
    return 'majoration de $percent %';
  }

  @override
  String payMissions(String count) {
    return 'Missions : $count';
  }

  @override
  String payAbsenceDays(String days, String total) {
    return '$days sur $total jours travaillés';
  }

  @override
  String payProrata(String days, String total, String amount) {
    return '$days sur $total jours travaillés · $amount pour un mois complet';
  }

  @override
  String payFixedProgress(String agreed, String paid) {
    return 'Convenu : $agreed · déjà validé : $paid';
  }

  @override
  String get payLineDays => 'Nombre de jours';

  @override
  String get payLineMissions => 'Nombre de missions';

  @override
  String get payLineHours => 'Heures';

  @override
  String get payLineMinutes => 'Minutes';

  @override
  String get payLineZeroHint =>
      'Saisissez 0 pour ne rien payer sur cette ligne.';

  @override
  String get payLineFixedHint => 'Montant à verser ce mois-ci, 0 pour rien.';

  @override
  String get payLineAbsenceHint =>
      'Montant à retirer, sans signe. Saisissez 0 pour ne rien retirer.';

  @override
  String get payReasonHint =>
      'Le motif reste interne : la personne ne le voit pas.';

  @override
  String payLineReset(String amount) {
    return 'Revenir au calcul : $amount';
  }

  @override
  String get payLineErase => 'Effacer la saisie';

  @override
  String get payLineRemove => 'Retirer cette ligne';

  @override
  String get payAdjustmentHint =>
      'Des données de ce mois ont changé après sa validation. L\'écart est réglé ici, sauf si vous l\'écartez.';

  @override
  String get payAdjustmentDismissed =>
      'Vous avez écarté cet écart : il ne sera plus proposé.';

  @override
  String get payAdjustmentDismiss => 'Écarter cet écart';

  @override
  String get payAdjustmentRestore => 'Reprendre cet écart';

  @override
  String get payExtraAdd => 'Ajouter une ligne';

  @override
  String get payExtraKind => 'Type de ligne';

  @override
  String get payExtraBonus => 'Prime';

  @override
  String get payExtraReimbursement => 'Remboursement de frais';

  @override
  String get payExtraAdvance => 'Avance déjà versée';

  @override
  String get payExtraDeduction => 'Retenue';

  @override
  String get payExtraBonusHint => 'S\'ajoute au total.';

  @override
  String get payExtraReimbursementHint =>
      'S\'ajoute au total : de l\'argent avancé par la personne.';

  @override
  String get payExtraAdvanceHint =>
      'Se retire du total : la personne l\'a déjà reçue.';

  @override
  String get payExtraDeductionHint =>
      'Se retire du total. Vérifiez qu\'elle est permise par la loi et le contrat.';

  @override
  String get payExtraLabel => 'Intitulé';

  @override
  String get payExtraLabelHint => 'Ex. : prime de fin d\'année';

  @override
  String get payExtraVisible => 'La personne verra cet intitulé.';

  @override
  String get payExtraConfirm => 'Ajouter';

  @override
  String get paySettingsTitle => 'Réglages de la paie';

  @override
  String get paySettingsEstimate => 'Montrer une estimation';

  @override
  String get paySettingsEstimateHint =>
      'Chacun voit une estimation de sa paie du mois en cours, avant validation.';

  @override
  String get paySettingsFourEyes => 'Double validation';

  @override
  String get paySettingsFourEyesHint =>
      'Une personne prépare, une autre valide.';

  @override
  String get paySettingsFourEyesOwner =>
      'Une personne prépare, une autre valide. Seul le propriétaire peut changer ce choix.';

  @override
  String get paySettingsWeekly => 'Heures habituelles par semaine';

  @override
  String get paySettingsWeeklyHint =>
      'Au-delà, les heures sont signalées comme supplémentaires.';

  @override
  String get paySettingsPercent =>
      'Majoration des heures supplémentaires, en % (facultatif)';

  @override
  String get paySettingsPercentHint =>
      'Laissez vide pour qu\'elles soient seulement signalées. Elle s\'applique aux personnes payées à l\'heure.';

  @override
  String get paySettingsInvalid =>
      'Vérifiez les nombres saisis : 1 à 168 heures, 0 à 500 %.';

  @override
  String get paySettingsNote =>
      'Ces réglages ne changent pas les paies déjà validées.';

  @override
  String get failurePayValidated =>
      'Cette paie est déjà validée : elle ne change plus.';

  @override
  String get failurePayChanged =>
      'Des données viennent de changer. Relisez la paie, puis validez de nouveau.';

  @override
  String get failurePayIncomplete =>
      'Il reste des éléments à compléter avant de valider.';

  @override
  String get failurePayNotPrepared =>
      'Cette paie doit d\'abord être signalée comme prête.';

  @override
  String get failurePaySecondPerson =>
      'Vous avez préparé cette paie : une autre personne doit la valider.';

  @override
  String get failurePayTooManyLines => 'Trop de lignes ajoutées ce mois-ci.';

  @override
  String get payValidateThis => 'Valider cette paie';

  @override
  String get payPrepareThis => 'Signaler comme prête';

  @override
  String get payWaitingOther =>
      'Une autre personne autorisée doit maintenant valider les paies prêtes.';

  @override
  String payLineCurrent(String amount) {
    return 'Montant actuel : $amount';
  }

  @override
  String get payOwnTotal => 'Total';

  @override
  String get contributionsTitle => 'Cotisations';

  @override
  String get contributionsNote =>
      'Jobely ne fournit aucun taux : saisissez ceux de votre pays, vérifiés auprès de votre caisse ou de votre comptable.';

  @override
  String get contributionsEmpty => 'Aucune cotisation';

  @override
  String get contributionsEmptyHint =>
      'Rien n\'est obligatoire. Créez celles que votre entreprise retient ou paie.';

  @override
  String get contributionsStopped => 'Arrêtées';

  @override
  String get contributionAdd => 'Ajouter une cotisation';

  @override
  String get contributionChange => 'Modifier';

  @override
  String contributionEmployee(String value) {
    return 'Collaborateur : $value';
  }

  @override
  String contributionEmployer(String value) {
    return 'Entreprise : $value';
  }

  @override
  String contributionPercent(String value) {
    return '$value %';
  }

  @override
  String contributionOn(String types) {
    return 'Sur : $types';
  }

  @override
  String get contributionBonuses => 'primes';

  @override
  String contributionCeilingOf(String amount) {
    return 'Plafond : $amount par mois';
  }

  @override
  String contributionExcept(String names) {
    return 'Sauf : $names';
  }

  @override
  String contributionSince(String month) {
    return 'Appliquée depuis : $month';
  }

  @override
  String contributionFrom(String month) {
    return 'À partir de : $month';
  }

  @override
  String contributionStoppedFrom(String month) {
    return 'Ne s\'applique plus à partir de : $month';
  }

  @override
  String get contributionEndTitle => 'Arrêter cette cotisation';

  @override
  String get contributionEndMonth => 'Premier mois où elle ne s\'applique plus';

  @override
  String get contributionMistakeHint => 'Elle ne comptera pour aucun mois.';

  @override
  String get contributionEndNote =>
      'L\'arrêt est définitif, mais rien n\'est supprimé. Les paies déjà validées ne changent pas.';

  @override
  String get contributionName => 'Nom de la cotisation';

  @override
  String get contributionNameHint => 'Ex. : caisse de retraite';

  @override
  String get contributionModePercent => 'Pourcentage';

  @override
  String get contributionModeFixed => 'Montant fixe';

  @override
  String get contributionModePercentHint =>
      'Calculée sur la rémunération du mois.';

  @override
  String get contributionModeFixedHint =>
      'Le même montant chaque mois, pour chaque personne concernée.';

  @override
  String get contributionShareEmployee => 'Part retenue au collaborateur';

  @override
  String get contributionShareEmployer => 'Part payée par l\'entreprise';

  @override
  String get contributionShareHint => 'Remplissez au moins une des deux parts.';

  @override
  String get contributionCeiling => 'Plafond mensuel, facultatif';

  @override
  String get contributionCeilingHint =>
      'Au-delà de ce montant de rémunération, rien de plus n\'est dû.';

  @override
  String get contributionAppliesTo => 'Rémunérations concernées';

  @override
  String get contributionIncludeBonuses => 'Compter aussi les primes';

  @override
  String get contributionIncludeBonusesHint =>
      'Seulement pour une personne qui a déjà une rémunération concernée.';

  @override
  String get contributionBaseHint =>
      'Le calcul tient compte des heures supplémentaires et des absences non payées, jamais des remboursements, avances ou retenues.';

  @override
  String get contributionTypesRequired =>
      'Choisissez au moins un type de rémunération.';

  @override
  String get contributionExcluded => 'Personnes non concernées';

  @override
  String get contributionExcludedHint =>
      'Cochez les personnes à qui cette cotisation ne s\'applique pas.';

  @override
  String get contributionExcludedNone =>
      'Aucune : elle s\'applique à tous ceux qui ont une rémunération concernée.';

  @override
  String get contributionOwnExclusion =>
      'Seul le propriétaire peut vous retirer d\'une cotisation.';

  @override
  String get contributionFirstMonth => 'À partir de la paie de';

  @override
  String get contributionFirstMonthHint =>
      'Les paies déjà validées gardent leurs cotisations. Pour en corriger une, modifiez la ligne de cotisation d\'un mois suivant.';

  @override
  String get failureContributionEnded => 'Cette cotisation est arrêtée.';

  @override
  String get failureContributionNameTaken =>
      'Une cotisation en cours porte déjà ce nom.';

  @override
  String get validationPercentInvalid => 'Entre 0 et 100, 3 décimales au plus.';

  @override
  String get validationNameInvalid =>
      'Lettres, chiffres et ponctuation simple.';

  @override
  String get payLineContribution => 'Cotisation';

  @override
  String payPercentOf(String percent, String amount) {
    return '$percent % de $amount';
  }

  @override
  String payAdjustmentEmployee(String amount) {
    return 'Dont cotisations retenues : $amount';
  }

  @override
  String payAdjustmentEmployer(String amount) {
    return 'Part de l\'entreprise, en plus : $amount';
  }

  @override
  String get payLineEmployerHint =>
      'Montant à la charge de l\'entreprise, 0 pour rien.';

  @override
  String get payEmployerTitle => 'À la charge de l\'entreprise';

  @override
  String payEmployerHint(String amount) {
    return '$amount en plus du total à payer. La personne ne voit pas cette partie.';
  }

  @override
  String get payContributionsDue => 'Cotisations à reverser';

  @override
  String get payContributionsDueHint =>
      'Calculées sur les paies affichées, validées ou non. Jobely ne déclare et ne verse rien aux caisses.';

  @override
  String get payContributionsAdjusted => 'Régularisations';

  @override
  String payContributionsWithheld(String amount) {
    return 'Collaborateurs : $amount';
  }

  @override
  String get payStatusToPay => 'À payer';

  @override
  String get payStatusPartial => 'Payée en partie';

  @override
  String get payStatusPaid => 'Payée';

  @override
  String get payMonthPaid => 'Versé';

  @override
  String get payMonthRemaining => 'Reste à verser';

  @override
  String get payoutsTitle => 'Versements';

  @override
  String get payoutsNone => 'Aucun versement noté à ce jour.';

  @override
  String get payoutAllPaid => 'Tout a été versé.';

  @override
  String payoutRemaining(String amount) {
    return 'Reste à verser : $amount';
  }

  @override
  String get payoutAdd => 'Noter un versement';

  @override
  String get payoutAddSeveral => 'Noter les versements';

  @override
  String get payoutHint =>
      'Jobely n\'envoie pas d\'argent : notez ici ce que votre entreprise a déjà versé.';

  @override
  String payoutTooMuch(String amount) {
    return 'Au plus $amount. Un surplus se note comme avance sur la paie du mois suivant.';
  }

  @override
  String payoutTotal(String amount) {
    return 'Total : $amount';
  }

  @override
  String get payoutDate => 'Date du versement';

  @override
  String get payoutMethod => 'Moyen de paiement';

  @override
  String get payoutMethodHint => 'Choisir';

  @override
  String get payoutCash => 'Espèces';

  @override
  String get payoutBankTransfer => 'Virement';

  @override
  String get payoutMobileMoney => 'Mobile money';

  @override
  String get payoutCheque => 'Chèque';

  @override
  String get payoutOther => 'Autre';

  @override
  String get payoutReference => 'Référence (facultatif)';

  @override
  String get payoutVisible =>
      'La personne verra la date, le montant, le moyen et la référence.';

  @override
  String get payoutConfirm => 'Noter comme versé';

  @override
  String payoutBy(String name, String date) {
    return 'Noté par $name le $date';
  }

  @override
  String get payoutCancel => 'Annuler ce versement';

  @override
  String get payoutCancelTitle => 'Annuler ce versement ?';

  @override
  String get payoutCancelMessage =>
      'Pour corriger une erreur de saisie. Le versement reste visible ici mais ne compte plus, et la personne ne le voit plus. Aucun argent n\'est récupéré.';

  @override
  String get payoutCancelReason => 'Motif (reste interne)';

  @override
  String payoutCancelledBy(String name, String date) {
    return 'Annulé par $name le $date';
  }

  @override
  String get payRecapShare => 'Partager le PDF';

  @override
  String get payExport => 'Exporter pour le comptable';

  @override
  String get payExportHint =>
      'Fichier CSV à ouvrir dans un tableur, avec les paies validées seulement. Il contient des salaires : choisissez bien à qui vous l\'envoyez.';

  @override
  String get payExportPays => 'Détail des paies';

  @override
  String get payExportPaysHint =>
      'Une ligne par élément : salaire, prime, cotisation…';

  @override
  String get payExportPayoutsHint =>
      'Une ligne par versement : date, moyen, référence.';

  @override
  String get failurePayNotValidated => 'Cette paie n\'est pas encore validée.';

  @override
  String get failurePaymentChanged =>
      'Un versement vient d\'être noté ou annulé. Vérifiez le reste à verser, puis recommencez.';

  @override
  String get failurePayoutCancelled => 'Ce versement est déjà annulé.';

  @override
  String get failurePayoutDate =>
      'La date doit être comprise entre le début du mois de paie et aujourd\'hui.';

  @override
  String get failureNothingToExport => 'Aucune donnée à exporter pour ce mois.';

  @override
  String get notifHoursToReview => 'Heures à valider';

  @override
  String get notifHoursDisputed => 'Vos heures sont contestées';

  @override
  String get notifHoursCorrection => 'Correction demandée sur vos heures';

  @override
  String get notifHoursEntered => 'Heures saisies pour vous';

  @override
  String get notifHoursChanged => 'Vos heures ont été modifiées';

  @override
  String get notifLeaveRequested => 'Demande d\'absence à traiter';

  @override
  String get notifLeaveDeclared => 'Absence déclarée';

  @override
  String get notifLeaveWithdrawn => 'Demande d\'absence retirée';

  @override
  String get notifLeaveApproved => 'Votre absence est acceptée';

  @override
  String get notifLeaveRejected => 'Votre demande d\'absence est refusée';

  @override
  String get notifLeaveCancelled => 'Votre absence est annulée';

  @override
  String get notifLeaveEntered => 'Absence saisie pour vous';

  @override
  String get notifPayPrepared => 'Paie à valider';

  @override
  String get notifPayValidated => 'Votre paie est disponible';

  @override
  String get notifPayPayout => 'Un versement a été noté';

  @override
  String get notifManagerChanged => 'Nouveau chef d\'équipe';

  @override
  String get notifMemberAssigned => 'Votre équipe s\'agrandit';

  @override
  String get notifRoleGranted => 'Nouvelle responsabilité';

  @override
  String get notifInvitationAccepted => 'Invitation acceptée';

  @override
  String get notifUnknown => 'Nouveauté dans Jobely';

  @override
  String get notifUnknownBody =>
      'Mettez l\'application à jour pour voir le détail.';

  @override
  String get notifUnread => 'Non lue';

  @override
  String get notifMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notifShowMore => 'Afficher plus';

  @override
  String notifBellUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lues',
      one: '1 non lue',
    );
    return 'Notifications, $_temp0';
  }

  @override
  String notifHoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations',
      one: '1 déclaration',
    );
    return '$_temp0';
  }

  @override
  String get notifPhoneOff =>
      'Les notifications ne s\'affichent pas sur ce téléphone.';

  @override
  String get notifPhoneEnable => 'Les activer';

  @override
  String get notifPhoneSettings =>
      'Autorisez les notifications de Jobely dans les réglages du téléphone.';

  @override
  String get notifCategoryReminder => 'Rappels';

  @override
  String get notifCategoryHoursHint =>
      'Heures à valider, à corriger ou saisies pour vous';

  @override
  String get notifCategoryLeaveHint => 'Demandes à traiter et réponses';

  @override
  String get notifCategoryPayrollHint =>
      'Paie disponible, versements, paies à valider';

  @override
  String get notifCategoryTeamHint =>
      'Chef d\'équipe, groupes, responsabilités';

  @override
  String get notifCategoryReminderHint =>
      'Seulement si votre entreprise en envoie';

  @override
  String get notifSettingsTitle => 'Réglages des notifications';

  @override
  String get notifSettingsIntro =>
      'Choisissez ce qui fait sonner vos téléphones. Tout reste visible dans la liste des notifications.';

  @override
  String get notifSettingsQuiet => 'Rien ne sonne entre 20 h et 7 h.';

  @override
  String get notifRemindHours => 'Pensez à déclarer vos heures';

  @override
  String get notifRemindHoursReview => 'Des heures attendent votre validation';

  @override
  String get notifRemindLeaveReview =>
      'Des demandes d\'absence attendent votre réponse';

  @override
  String get notifRemindMonth => 'Mois à clôturer';

  @override
  String notifLeaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes',
      one: '1 demande',
    );
    return '$_temp0';
  }

  @override
  String notifDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get remindersTitle => 'Rappels de l\'entreprise';

  @override
  String get remindersRowHint => 'Heures, demandes en attente, clôture du mois';

  @override
  String get remindersIntro =>
      'Aucun rappel n\'est envoyé tant que vous ne l\'avez pas choisi. Un rappel ne bloque rien.';

  @override
  String get remindersNever => 'Jamais';

  @override
  String get remindersHours => 'Heures non déclarées';

  @override
  String get remindersHoursHint =>
      'Rappeler aux collaborateurs de déclarer leurs heures.';

  @override
  String get remindersDaily => 'Chaque jour';

  @override
  String get remindersWeekly => 'Chaque semaine';

  @override
  String get remindersDailyHint =>
      'Aux personnes sans heures ni absence le jour ouvré précédent.';

  @override
  String get remindersWeeklyHint =>
      'En début de semaine, aux personnes à qui il manque des jours la semaine passée.';

  @override
  String get remindersExcluded => 'Personnes sans rappel d\'heures';

  @override
  String get remindersExcludedHint =>
      'Cochez les personnes qui ne comptent pas leurs heures : bénévoles, temps partiel, forfait…';

  @override
  String get remindersExcludedNone =>
      'Aucune : tous ceux qui déclarent leurs heures sont concernés.';

  @override
  String get remindersReview => 'Demandes en attente';

  @override
  String remindersAfterDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Après $days jours',
      one: 'Après 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get remindersReviewHint =>
      'À ceux qui doivent valider des heures ou répondre à une absence, puis au même rythme tant que rien n\'est fait.';

  @override
  String get remindersClose => 'Mois à clôturer';

  @override
  String remindersFromDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'À partir du $day',
      one: 'À partir du 1er',
    );
    return '$_temp0';
  }

  @override
  String get remindersCloseHint =>
      'Une fois par mois, aux RH et au propriétaire, si le mois précédent a des heures et n\'est pas clôturé.';

  @override
  String get remindersHour => 'Heure d\'envoi';

  @override
  String get remindersHourHint =>
      'À l\'heure de l\'entreprise, les jours ouvrés seulement. Un changement fait après cette heure compte dès le lendemain.';

  @override
  String get remindersNote =>
      'Les jours ouvrés et les jours fériés se règlent dans l\'organisation des congés. Chacun peut couper la sonnerie des rappels sur ses téléphones.';

  @override
  String mfaCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il vous reste $count codes de secours.',
      one: 'Il vous reste 1 code de secours.',
      zero: 'Il ne vous reste aucun code de secours. Demandez-en de nouveaux.',
    );
    return '$_temp0';
  }

  @override
  String get failureMfaCodeRequired =>
      'Ce compte est protégé : saisissez aussi le code de votre application d\'authentification.';

  @override
  String get failureMfaSetupRequired =>
      'Votre entreprise exige la double authentification. Activez-la pour continuer.';

  @override
  String get failureMfaAlreadyEnabled =>
      'La double authentification est déjà active sur ce compte.';

  @override
  String get failureMfaNotEnabled =>
      'La double authentification n\'est pas active sur ce compte.';

  @override
  String get failureMfaEnableFirst =>
      'Activez d\'abord la double authentification sur votre propre compte, depuis votre profil.';

  @override
  String get failureMfaResetBySupport =>
      'Cette personne travaille aussi dans une autre entreprise : elle doit écrire à l\'équipe Jobely, depuis « Nous contacter ».';

  @override
  String get failureCurrentDevice =>
      'C\'est l\'appareil que vous utilisez : passez par « Se déconnecter ».';

  @override
  String get validationSecondFactor =>
      'Saisissez les 6 chiffres du code, ou un code de secours.';

  @override
  String get mfaCodeLabel => 'Code à 6 chiffres ou code de secours';

  @override
  String get mfaRecoveryCodeLabel => 'Code de secours';

  @override
  String get mfaLoginTitle => 'Double authentification';

  @override
  String get mfaLoginSubtitle =>
      'Ouvrez votre application d\'authentification et saisissez le code affiché pour Jobely.';

  @override
  String get mfaLoginRecovery =>
      'Saisissez un des codes de secours notés à l\'activation. Chacun ne sert qu\'une fois.';

  @override
  String get mfaUseRecovery => 'Utiliser un code de secours';

  @override
  String get mfaUseApp => 'Utiliser mon application';

  @override
  String get mfaLoginLost =>
      'Ni téléphone ni codes de secours ? Le propriétaire de l\'entreprise peut réinitialiser votre protection. Si c\'est vous, écrivez à l\'équipe Jobely.';

  @override
  String get companyChoiceTitle => 'Choisissez l\'entreprise';

  @override
  String get companyChoiceSubtitle =>
      'Votre compte est rattaché à plusieurs entreprises. Pour en changer, déconnectez-vous puis reconnectez-vous.';

  @override
  String get mfaOn => 'Activée';

  @override
  String get mfaOff => 'Non activée';

  @override
  String get mfaAdvised =>
      'Conseillée : vous avez accès à des informations sensibles';

  @override
  String get mfaEnable => 'Activer';

  @override
  String get mfaOffSubtitle =>
      'En plus de votre mot de passe, un code affiché par votre téléphone est demandé à chaque nouvelle connexion.';

  @override
  String get mfaOnSubtitle =>
      'Votre compte est protégé : un code est demandé à chaque nouvelle connexion.';

  @override
  String get mfaStepApp =>
      'Fonctionne avec Google Authenticator, Microsoft Authenticator ou une application équivalente, même sans Internet';

  @override
  String get mfaStepLogin =>
      'Le code n\'est pas redemandé tant que vous restez connecté';

  @override
  String get mfaStepCodes =>
      'Des codes de secours vous sont donnés, au cas où vous perdriez votre téléphone';

  @override
  String mfaDeadlineNotice(String date) {
    return 'Votre entreprise demande d\'activer la double authentification avant le $date.';
  }

  @override
  String get mfaRequiredNow =>
      'Votre entreprise exige la double authentification. Activez-la pour retrouver l\'accès à Jobely.';

  @override
  String get mfaRenew => 'Nouveaux codes de secours';

  @override
  String get mfaRenewHint => 'Les codes actuels ne fonctionneront plus';

  @override
  String get mfaRenewMessage =>
      'Saisissez un code pour recevoir 10 nouveaux codes de secours. Les anciens ne fonctionneront plus.';

  @override
  String get mfaDisable => 'Désactiver';

  @override
  String get mfaDisableHint => 'Le mot de passe suffira de nouveau';

  @override
  String get mfaDisableMessage =>
      'Votre compte ne sera plus protégé que par votre mot de passe. Saisissez un code pour confirmer.';

  @override
  String get mfaDisabledDone => 'Double authentification désactivée';

  @override
  String get mfaLost =>
      'Vous changez de téléphone ? Désactivez puis réactivez la protection, ou transférez-la depuis votre application d\'authentification.';

  @override
  String get mfaSetupTitle => 'Activer la double authentification';

  @override
  String get mfaSetupSubtitle =>
      'La protection commence quand le premier code est accepté.';

  @override
  String get mfaSetupAdd => '1. Ajoutez Jobely à votre application';

  @override
  String get mfaOpenApp => 'Ouvrir mon application';

  @override
  String get mfaNoApp =>
      'Aucune application d\'authentification n\'a été trouvée. Installez-en une (Google Authenticator, Microsoft Authenticator…), puis réessayez.';

  @override
  String get mfaSetupOther =>
      'Ou ajoutez cette clé à la main. Ne la partagez avec personne.';

  @override
  String get mfaCopyKey => 'Copier la clé';

  @override
  String get mfaKeyCopied => 'Clé copiée';

  @override
  String get mfaShowQr => 'QR code pour un autre appareil';

  @override
  String get mfaHideQr => 'Masquer le QR code';

  @override
  String get mfaQrLabel =>
      'QR code à scanner avec votre application d\'authentification';

  @override
  String get mfaSetupCode => '2. Saisissez le code affiché';

  @override
  String get mfaCodesTitle => 'Vos codes de secours';

  @override
  String get mfaCodesSubtitle =>
      'Ils remplacent votre téléphone si vous le perdez. Chacun ne sert qu\'une fois, et ils ne seront plus jamais affichés.';

  @override
  String get mfaCodesCopy => 'Copier les codes';

  @override
  String get mfaCodesCopied =>
      'Codes copiés. Gardez-les ailleurs que sur ce téléphone.';

  @override
  String get mfaCodesSaved => 'J\'ai gardé ces codes en lieu sûr';

  @override
  String get mfaCodesDone => 'Terminer';

  @override
  String get deviceUnknown => 'Appareil inconnu';

  @override
  String get deviceCurrent => 'Cet appareil';

  @override
  String deviceSince(String date) {
    return 'Connecté depuis le $date';
  }

  @override
  String deviceLastSeen(String date) {
    return 'Utilisé pour la dernière fois vers le $date';
  }

  @override
  String get deviceDisconnect => 'Déconnecter';

  @override
  String deviceDisconnectTitle(String name) {
    return 'Déconnecter « $name » ?';
  }

  @override
  String get deviceDisconnectMessage =>
      'Il faudra s\'y reconnecter avec le mot de passe. L\'effet est immédiat.';

  @override
  String get devicesDisconnectOthers => 'Déconnecter tous les autres';

  @override
  String get devicesSubtitle =>
      'Les téléphones où votre compte est ouvert en ce moment.';

  @override
  String get devicesNote =>
      'Vous ne reconnaissez pas une connexion ? Changez votre mot de passe : tous les autres appareils seront déconnectés.';

  @override
  String get loginsTitle => 'Dernières connexions';

  @override
  String get loginsEmpty => 'Aucune connexion enregistrée pour l\'instant.';

  @override
  String get loginSuccess => 'Connexion';

  @override
  String get loginPassword => 'Mot de passe incorrect';

  @override
  String get loginCode => 'Code incorrect';

  @override
  String get loginRefused => 'Refusée';

  @override
  String loginAddress(String ip) {
    return 'Adresse Internet : $ip';
  }

  @override
  String get securityTitle => 'Sécurité de l\'entreprise';

  @override
  String get securitySubtitle =>
      'Qui doit protéger son compte par un code, en plus du mot de passe.';

  @override
  String get securityOff => 'Conseillée seulement';

  @override
  String get securityOffHint => 'Chacun choisit';

  @override
  String get securitySensitive => 'Obligatoire pour les accès sensibles';

  @override
  String get securitySensitiveHint =>
      'Propriétaire, responsables paie et finance';

  @override
  String get securityAll => 'Obligatoire pour tout le monde';

  @override
  String get securityAllHint => 'Tous les comptes de l\'entreprise';

  @override
  String get securityDelay =>
      'Les personnes concernées sont prévenues et ont 7 jours pour l\'activer. Passé ce délai, Jobely ne s\'ouvre plus sans.';

  @override
  String get securityMembers => 'Collaborateurs';

  @override
  String securityBefore(String date) {
    return 'À activer avant le $date';
  }

  @override
  String get securityMembersNote =>
      'Un collaborateur a perdu son téléphone et ses codes de secours ? Touchez son nom pour réinitialiser sa protection, après avoir vérifié que la demande vient bien de lui.';

  @override
  String get securityReset => 'Réinitialiser';

  @override
  String securityResetTitle(String name) {
    return 'Réinitialiser la protection de $name ?';
  }

  @override
  String get securityResetMessage =>
      'Son mot de passe suffira pour se connecter, jusqu\'à une nouvelle activation. La personne est prévenue, et l\'opération est inscrite au journal.';

  @override
  String securityResetDone(String name) {
    return 'Protection de $name réinitialisée';
  }

  @override
  String get notifNewLogin => 'Nouvelle connexion à votre compte';

  @override
  String get notifNewLoginBody =>
      'Si ce n\'est pas vous, déconnectez cet appareil et changez votre mot de passe.';

  @override
  String get notifMfaRequired => 'Double authentification demandée';

  @override
  String get notifMfaRequiredBody =>
      'Votre entreprise vous demande de l\'activer sous 7 jours.';

  @override
  String get notifMfaReset => 'Double authentification réinitialisée';

  @override
  String get notifMfaResetBody =>
      'Votre mot de passe suffit de nouveau. Réactivez la protection dès que possible.';

  @override
  String get auditCategoryAll => 'Tout';

  @override
  String get auditCategoryLeave => 'Congés';

  @override
  String get auditCategoryTeam => 'Équipe';

  @override
  String get auditSystem => 'Automatique ou équipe Jobely';

  @override
  String auditAbout(String name) {
    return 'Concerne $name';
  }

  @override
  String get auditDenied => 'Refusé';

  @override
  String get auditActOther => 'Autre opération';

  @override
  String get auditActAccessDenied => 'Accès refusé';

  @override
  String get auditActAccountCredentialsChanged => 'Mot de passe changé';

  @override
  String get auditActAccountCredentialsReset =>
      'Mot de passe réinitialisé par e-mail';

  @override
  String get auditActAccountEmailVerified => 'Adresse e-mail vérifiée';

  @override
  String get auditActAccountMfaEnabled => 'Double authentification activée';

  @override
  String get auditActAccountMfaDisabled => 'Double authentification désactivée';

  @override
  String get auditActAccountMfaReset => 'Double authentification réinitialisée';

  @override
  String get auditActAccountRecoveryCodesRenewed =>
      'Codes de secours renouvelés';

  @override
  String get auditActAccountDeviceDisconnected => 'Appareil déconnecté';

  @override
  String get auditActSecurityMfaPolicyChanged =>
      'Règle de double authentification modifiée';

  @override
  String get auditActRolesChanged => 'Responsabilités modifiées';

  @override
  String get auditActCompensationView => 'Rémunération consultée';

  @override
  String get auditActCompensationCreated => 'Rémunération ajoutée';

  @override
  String get auditActCompensationChanged => 'Rémunération modifiée';

  @override
  String get auditActCompensationEnded => 'Rémunération terminée';

  @override
  String get auditActPayrollContributionCreated => 'Cotisation créée';

  @override
  String get auditActPayrollContributionChanged => 'Cotisation modifiée';

  @override
  String get auditActPayrollContributionEnded => 'Cotisation terminée';

  @override
  String get auditActPayrollSettingsChanged => 'Réglages de la paie modifiés';

  @override
  String get auditActPayrollMonthView => 'Paie du mois consultée';

  @override
  String get auditActPayrollMonthPrepared => 'Paie du mois préparée';

  @override
  String get auditActPayrollSheetView => 'Détail d\'une paie consulté';

  @override
  String get auditActPayrollLineChanged => 'Ligne de paie modifiée';

  @override
  String get auditActPayrollValidated => 'Paie validée';

  @override
  String get auditActPayrollPayoutRecorded => 'Versement noté';

  @override
  String get auditActPayrollPayoutCancelled => 'Versement annulé';

  @override
  String get auditActPayrollRecapDownloaded =>
      'Récapitulatif de paie téléchargé';

  @override
  String get auditActPayrollExported => 'Export de la paie';

  @override
  String get auditActTimeEntryDeclare => 'Heures saisies pour un collaborateur';

  @override
  String get auditActTimeEntryCorrect =>
      'Heures corrigées pour un collaborateur';

  @override
  String get auditActTimeEntryCancel => 'Heures annulées pour un collaborateur';

  @override
  String get auditActTimeEntryMaintain =>
      'Heures maintenues après contestation';

  @override
  String get auditActTimeEntrySelfConfirm => 'Heures validées par leur auteur';

  @override
  String get auditActTimePeriodClose => 'Mois clôturé';

  @override
  String get auditActTimePeriodReopen => 'Mois rouvert';

  @override
  String get auditActReportsExported => 'Export des heures et des absences';

  @override
  String get auditActWorkCategoryCreate => 'Activité créée';

  @override
  String get auditActWorkCategoryUpdate => 'Activité modifiée';

  @override
  String get auditActLeaveRecord => 'Absence enregistrée';

  @override
  String get auditActLeaveSelfDecide => 'Demande décidée par son auteur';

  @override
  String get auditActLeaveCancel => 'Absence annulée';

  @override
  String get auditActLeaveBalanceAdjust => 'Solde de congés ajusté';

  @override
  String get auditActLeaveCarryOverLimit => 'Report de fin d\'année limité';

  @override
  String get auditActLeaveHolidayAdd => 'Jour férié ajouté';

  @override
  String get auditActLeaveHolidayRemove => 'Jour férié retiré';

  @override
  String get auditActLeavePolicyUpdate => 'Règles de congés modifiées';

  @override
  String get auditActLeaveTypeCreate => 'Type d\'absence créé';

  @override
  String get auditActLeaveTypeUpdate => 'Type d\'absence modifié';

  @override
  String get auditActEmployeeCreated => 'Collaborateur ajouté';

  @override
  String get auditActEmployeeUpdated => 'Fiche modifiée';

  @override
  String get auditActEmployeeArchived => 'Départ enregistré';

  @override
  String get auditActEmployeeRestored => 'Collaborateur réintégré';

  @override
  String get auditActEmployeeManagerChanged => 'Responsable modifié';

  @override
  String get auditActInvitationCreated => 'Invitation envoyée';

  @override
  String get auditActInvitationEmailFailed => 'E-mail d\'invitation non envoyé';

  @override
  String get auditActInvitationRevoked => 'Invitation annulée';

  @override
  String get auditActInvitationAccepted => 'Invitation acceptée';

  @override
  String get auditActInvitationTemporaryAccessRenewed =>
      'Accès provisoire renouvelé';

  @override
  String get auditActRemindersUpdate => 'Rappels modifiés';

  @override
  String get auditActPaymentStarted => 'Paiement commencé';

  @override
  String get auditActSubscriptionStart => 'Abonnement choisi';

  @override
  String get auditActSubscriptionKeep => 'Formule conservée';

  @override
  String get auditActSubscriptionUpgrade => 'Passage à une formule supérieure';

  @override
  String get auditActSubscriptionSchedule => 'Changement de formule programmé';

  @override
  String get auditActSubscriptionRenewal => 'Renouvellement demandé';

  @override
  String get auditActSubscriptionCancel => 'Fin de l\'abonnement demandée';

  @override
  String get auditActSubscriptionResume => 'Abonnement repris';

  @override
  String get auditActCompanyProvisioned => 'Entreprise créée';

  @override
  String get profileExportHint => 'Un PDF de vos données, paies comprises';

  @override
  String get profileRectificationHint =>
      'Faire corriger une information inexacte';

  @override
  String get validationUnchanged =>
      'Indiquez une valeur différente de l\'actuelle.';

  @override
  String get dataOwnIntro =>
      'Touchez l\'information à corriger et indiquez la bonne valeur. Votre fiche change dès que la demande est acceptée.';

  @override
  String get dataFileTitle => 'Ma fiche';

  @override
  String get dataFieldJobTitle => 'Fonction';

  @override
  String get dataFieldWorkEmail => 'E-mail professionnel';

  @override
  String get dataFieldWorkPhone => 'Téléphone professionnel';

  @override
  String get dataFieldEmployeeNumber => 'Matricule';

  @override
  String get dataFieldHiredOn => 'Date d\'embauche';

  @override
  String get dataFieldOther => 'Autre information';

  @override
  String get dataFieldOtherHint => 'Heures, absences, paie…';

  @override
  String get dataNotSet => 'Non renseigné';

  @override
  String get dataMyRequests => 'Mes demandes';

  @override
  String get dataMyRequestsEmpty => 'Aucune demande pour le moment.';

  @override
  String get dataStatusPending => 'En attente';

  @override
  String get dataStatusAccepted => 'Acceptée';

  @override
  String get dataStatusHandled => 'Traitée';

  @override
  String get dataStatusRefused => 'Refusée';

  @override
  String get dataStatusWithdrawn => 'Retirée';

  @override
  String get dataCurrentValue => 'Valeur actuelle';

  @override
  String get dataNewValue => 'Bonne valeur';

  @override
  String get dataRequestedValue => 'Valeur demandée';

  @override
  String get dataToClear => 'À effacer';

  @override
  String get dataClearHint =>
      'Laissez vide pour faire effacer cette information.';

  @override
  String get dataClearDate => 'Effacer la date';

  @override
  String get dataMessageOptional => 'Précision (facultatif)';

  @override
  String get dataMessageLabel => 'Que faut-il corriger ?';

  @override
  String get dataOtherIntro =>
      'Dites ce qui est inexact et ce qu\'il faudrait lire à la place, avec la date, l\'absence ou la paie concernée.';

  @override
  String get dataSend => 'Envoyer la demande';

  @override
  String get dataSent => 'Demande envoyée.';

  @override
  String dataAnswerBefore(String date) {
    return 'Réponse attendue avant le $date';
  }

  @override
  String dataAnswerLate(String date) {
    return 'En retard : réponse attendue avant le $date';
  }

  @override
  String dataHandledBy(String name, String date) {
    return 'Par $name, le $date';
  }

  @override
  String get dataTeamTitle => 'Demandes de rectification';

  @override
  String get dataToHandle => 'À traiter';

  @override
  String get dataHandled => 'Terminées';

  @override
  String get dataToHandleEmpty => 'Aucune demande à traiter.';

  @override
  String get dataHandledEmpty => 'Aucune demande terminée.';

  @override
  String get dataAccept => 'Accepter';

  @override
  String get dataAcceptTitle => 'Corriger la fiche ?';

  @override
  String dataAcceptMessage(
    String name,
    String field,
    String current,
    String value,
  ) {
    return '$name · $field : « $current » devient « $value ».';
  }

  @override
  String dataAcceptClear(String name, String field, String current) {
    return '$name · $field : « $current » sera effacé.';
  }

  @override
  String get dataMarkHandled => 'Marquer comme traitée';

  @override
  String get dataMarkHandledHint =>
      'Corrigez d\'abord les heures, l\'absence ou la paie concernée dans son écran.';

  @override
  String get dataMarkHandledLabel =>
      'Ce que vous avez fait (lu par la personne)';

  @override
  String get dataRefuseReason => 'Motif (lu par la personne)';

  @override
  String get dataOwnNote =>
      'C\'est votre demande : quelqu\'un d\'autre doit la traiter.';

  @override
  String get dataArchivedNote =>
      'Cette personne est partie : sa fiche ne change plus, la demande peut seulement être refusée.';

  @override
  String homeDataRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rectifications à traiter',
      one: '1 rectification à traiter',
    );
    return '$_temp0';
  }

  @override
  String get failureEmployeeNumberTaken =>
      'Ce matricule est déjà celui d\'une autre personne.';

  @override
  String get failureDataRequestClosed => 'Cette demande est déjà terminée.';

  @override
  String get failureDataRequestPending =>
      'Une demande est déjà en attente pour cette information.';

  @override
  String get notifDataRequested => 'Rectification demandée';

  @override
  String get notifDataAnswered => 'Réponse à votre demande de rectification';

  @override
  String get auditActAccountDataExported => 'Données personnelles exportées';

  @override
  String get auditActDataRequestCreated => 'Rectification demandée';

  @override
  String get auditActDataRequestWithdrawn => 'Demande de rectification retirée';

  @override
  String get auditActDataRequestAccepted => 'Rectification acceptée';

  @override
  String get auditActDataRequestRefused => 'Rectification refusée';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get activateAcceptTexts =>
      'J\'accepte les conditions d\'utilisation et j\'ai lu la politique de confidentialité de Jobely.';

  @override
  String get companyLegalAgreement =>
      'En créant votre entreprise, vous acceptez les conditions d\'utilisation et vous avez pris connaissance de la politique de confidentialité.';

  @override
  String get failureLegalTextChanged =>
      'Les conditions d\'utilisation ou la politique de confidentialité viennent de changer. Relisez-les, puis validez de nouveau.';

  @override
  String get failureCompanyDeletionPlanned =>
      'L\'entreprise va être supprimée : annulez la suppression avant de payer.';

  @override
  String get failureDeletionChanged =>
      'Les effets de la suppression viennent de changer. Relisez-les avant de confirmer.';

  @override
  String get deletionTitle => 'Supprimer mon compte';

  @override
  String get deletionDone => 'Votre compte est supprimé.';

  @override
  String get deletionCancel => 'Annuler la suppression';

  @override
  String get deletionSchedule => 'Programmer la suppression';

  @override
  String get deletionAccountErased =>
      'Votre adresse e-mail, votre mot de passe, vos appareils, vos notifications et vos échanges avec Jobe sont effacés tout de suite.';

  @override
  String deletionAccountKept(String company) {
    return 'Votre fiche, vos heures, vos absences et votre paie restent chez $company, qui en a besoin pour ses registres.';
  }

  @override
  String get deletionAccountNotified =>
      'Les RH et le propriétaire sont prévenus.';

  @override
  String get deletionAccountFinal =>
      'C\'est définitif. Pour revenir, il faudra une nouvelle invitation.';

  @override
  String deletionCompanyTitle(String company) {
    return 'Supprimer mon compte et $company';
  }

  @override
  String deletionCompanyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous êtes le seul propriétaire : l\'entreprise est supprimée avec votre compte. Cela concerne $count personnes.',
      one: 'Vous êtes le seul propriétaire : l\'entreprise est supprimée avec votre compte.',
    );
    return '$_temp0';
  }

  @override
  String deletionCompanyDelay(int days) {
    return 'Pendant $days jours, tout continue de fonctionner et vous pouvez annuler.';
  }

  @override
  String get deletionCompanyNotified =>
      'Chacun est prévenu aujourd\'hui, pour garder une copie de ses données.';

  @override
  String get deletionCompanyErased =>
      'Ensuite, tout est effacé : fiches, heures, absences, paie et comptes.';

  @override
  String get deletionCompanyInvoices =>
      'Seuls le nom de l\'entreprise et ses factures sont gardés, pour la comptabilité.';

  @override
  String get deletionCompanyPayments =>
      'Aucun paiement n\'est possible d\'ici là. Une période déjà payée n\'est pas remboursée.';

  @override
  String get deletionPlannedTitle => 'Suppression prévue';

  @override
  String deletionPlannedText(String company, String date) {
    return 'Votre compte et toutes les données de $company seront effacés le $date. D\'ici là, tout fonctionne et vous pouvez annuler.';
  }

  @override
  String deletionNotice(String company, String date) {
    return 'L\'entreprise $company sera supprimée de Jobely le $date, avec les données de toute l\'équipe.';
  }

  @override
  String get notifAccountDeleted => 'Compte supprimé par son titulaire';

  @override
  String get notifCompanyDeletion => 'L\'entreprise va être supprimée';

  @override
  String notifCompanyDeletionBody(String date) {
    return 'Prévue le $date. Exportez vos données avant cette date.';
  }

  @override
  String get notifCompanyDeletionCancelled =>
      'Suppression de l\'entreprise annulée';

  @override
  String get notifCompanyDeletionCancelledBody => 'Rien n\'est effacé.';

  @override
  String get auditActCompanyDeletionPlanned =>
      'Suppression de l\'entreprise demandée';
}
