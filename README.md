# Jobely — application mobile

Application Flutter de Jobely. Le serveur (`Jobely/api`) décide de tout : prix, droits, limites et paiements.

## Lancer avec l'API locale
1. Dans le dossier de l'API : `cp .env.example .env` (la première fois), puis `docker compose --profile app up --build`.
2. Ici, avec un émulateur Android ouvert :

```bash
flutter run --dart-define=JOBELY_API_URL=http://10.0.2.2:3000
```

`10.0.2.2` désigne le Mac vu de l'émulateur. Le paiement ouvre une page de test, ou le bac à sable FedaPay si l'API est réglée avec `PAYMENT_PROVIDER=fedapay` : jamais d'argent réel en local.

| Mode | Option |
|---|---|
| API | `--dart-define=JOBELY_API_URL=…` (`https` obligatoire hors debug) |
| Démo, données fictives (debug) | `--dart-define=JOBELY_DEMO=true` (voir `docs/PREVIEW_MODE.md`) |
| Aucune option | tous les services répondent « pas encore disponible » |

## Relié à l'API
Inscription, connexion, reprise de session, déconnexion, formules, devis, paiement, renouvellement en un geste (bandeau à l'approche de l'échéance), résiliation, factures, accès bloqué, invitations (e-mail ou lien), activation d'un compte invité (politique de confidentialité lue), changement de mot de passe, contact par la messagerie de l'appareil, profil, accueil des collaborateurs (calendrier du mois avec l'état des heures, les absences et les jours fériés, heures par semaine, légende), heures (déclaration avec activités créées par l'entreprise, correction, contrôle, saisie pour un autre, clôture du mois), collaborateurs, groupes et chefs d'équipe, congés (demande, déclaration, décision, annulation, saisie pour un autre, absences de l'équipe, soldes, types d'absence, jours fériés, fin d'année), départ et réintégration d'un collaborateur, responsabilités (chef d'équipe, RH, paie, finance, et celles que l'entreprise crée ou désactive), rémunérations et paie du mois (préparer, valider, réglages ; mot de passe redemandé avant de changer un salaire ou de valider), cotisations (créées par l'entreprise, aucun taux fourni), versements (notés après coup, Jobely n'envoie pas d'argent), récapitulatif PDF et export comptable par la feuille de partage du téléphone, « Ma paie », mes données (export PDF, mot de passe redemandé à chaque fois ; demandes de rectification, traitées par le propriétaire et les RH), notifications dans l'application (liste, non lues, ouverture de la bonne page) et sur le téléphone (Firebase), Jobe, l'assistant des responsables (onglet du milieu, droit `ai.use` ; désactivé tant que le propriétaire ne l'active pas ; messages limités par jour ; suggestions seulement).

**Pas encore dans l'API** (affiché « Bientôt disponible », jamais de fausses données) : plannings, déverrouillage biométrique (ligne masquée).

## Identifiant de l'application
`com.jobely.app` sur Android et iOS. Il ne pourra plus changer après la première publication dans un magasin ; l'application enregistrée dans Firebase doit porter exactement le même.

## Sécurité du compte
- Connexion en trois étapes au plus : mot de passe, code (`/login/code`), entreprise (`/login/company`). La demande reste en mémoire, libérée avec la page de connexion ; elle n'est jamais enregistrée.
- Double authentification : clé, QR code (dessiné sur l'appareil) et codes de secours ne sont ni conservés ni journalisés. Délai de l'entreprise dépassé : `sessionGuard` n'ouvre plus que l'activation.
- Appareils, sécurité de l'entreprise (propriétaire) et journal d'audit (`audit.view`). Une action d'audit inconnue s'affiche « Autre opération » : ajouter son texte dans `audit_labels.dart`.
- L'en-tête `accept-language` suit la langue des écrans (`appLanguageProvider`) : le serveur traduit les textes fournis par Jobely, jamais ceux saisis par l'entreprise. Un fournisseur qui affiche ces noms observe `appLanguageProvider`, pour se relire quand la langue du téléphone change.
- L'en-tête `x-device-label` donne le modèle de l'appareil, jamais le nom choisi par la personne.

## Textes légaux et suppression du compte
- Conditions d'utilisation et politique de confidentialité viennent du serveur. L'inscription et l'activation renvoient les versions affichées (`LegalVersions`), gardées comme preuve d'accord.
- Profil → « Supprimer mon compte » (exigé par Google Play et l'App Store) : le serveur décide de l'effet, l'écran l'écrit avant le mot de passe. La page reste ouverte malgré un abonnement terminé ou une protection exigée.
- `deletion` de `GET /me` : l'entreprise va être supprimée ; l'accueil prévient chacun.

## Notifications sur le téléphone
- **Android** : console Firebase, application Android `com.jobely.app`, télécharger `google-services.json` dans `android/app/`. Il n'est pas commité (dépôt public) ; sans lui, l'application se compile et fonctionne sans notification sur le téléphone. L'appareil doit avoir les services Google.
- **iPhone, à compléter avec le compte Apple Developer** : application iOS `com.jobely.app` dans Firebase, `GoogleService-Info.plist` à ajouter à la cible Runner dans Xcode, capacité « Push Notifications » sur l'identifiant, clé APNs (`.p8`) à déposer dans Firebase. Le code, les droits (`Runner.entitlements`) et `Info.plist` sont prêts.
- Chacun choisit ce qui sonne (Profil ou Réglages → Notifications) ; le propriétaire et les RH y règlent aussi les rappels de l'entreprise.
- L'autorisation est demandée après la connexion, une seule fois, et seulement si le serveur envoie vraiment. Ensuite, un bouton dans la liste des notifications.
- Rien n'est créé chez Firebase avant la connexion ; la déconnexion désinscrit le téléphone.

## Règles
- `lib/app/api_overrides.dart` relie chaque dépôt à l'API ; un nouveau module s'ajoute là.
- Jeton de renouvellement dans le trousseau (iOS) ou le Keystore (Android) ; jeton d'accès en mémoire seulement. Un seul renouvellement à la fois : l'API révoque la session si un jeton sert deux fois.
- Aucun numéro de carte dans l'application : le paiement se fait sur la page du prestataire. `CardPaymentPage` ne sert qu'à la démo.
- L'invité accepte sur la page web de l'API, qui ouvre `jobely://app/login` (Android et iOS, aucun jeton dans le lien) ou le magasin. `…/activate#token=…` reste accepté en debug sur Android ; l'ouvrir directement depuis l'e-mail demandera un lien `https` vérifié (App Links / Universal Links).
- Mot de passe provisoire (`passwordChangeRequired` de `GET /me`) : `sessionGuard` n'affiche que `ChangePasswordPage`. Le serveur refuse de toute façon le reste.

## Vérifier
```bash
flutter analyze
flutter test
```
