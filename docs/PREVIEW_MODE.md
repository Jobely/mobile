# Mode de prévisualisation (sans API)

Permet de parcourir **tous les écrans** (1 à 46) avec des données fictives, avant que l'API existe.

    flutter run --dart-define=JOBELY_DEMO=true

- Actif uniquement en **debug** (`DevConfig.isActive` est une constante de compilation :
  tout le code démo disparaît des builds release).
- L'app s'ouvre sur la **galerie des écrans** ; le bouton **DEV** (en haut à droite) y ramène.
- La galerie permet de :
  - changer de profil (collaborateur, responsable, paie, administrateur) ;
  - simuler une panne réseau, un accès refusé, des listes vides, un paiement refusé ;
  - simuler un abonnement en défaut de paiement (écran 40) ;
  - ouvrir un écran directement (les étapes préalables sont préparées automatiquement).
- Identifiants fictifs : e-mail `admin@…`, `finance@…`, `manager@…` (sinon collaborateur) ;
  mot de passe `wrong` = échec ; code de vérification `123456`.

## Brancher la vraie API
Chaque module expose un `XxxRepository` (interface) et un provider `xxxRepositoryProvider`.
Par défaut le dépôt est `UnconfiguredXxxRepository` : il échoue explicitement
(« Ce service n'est pas encore disponible »). Pour brancher l'API, surcharger le provider
avec l'implémentation réelle ; aucune page ne change.
