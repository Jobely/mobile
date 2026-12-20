# Jobely — Socle technique et module Authentification (v0.2)

## Source de vérité visuelle
Charte graphique (maquette, pages « Charte ») : encre #0B1020, indigo #4F46E5, Inter,
espacements 4/8/12/16/24/32, rayons 8 (champs) / 12 (boutons) / 16 (cartes), cartes à bordure fine.
Tous les hex vivent dans `core/theme/app_colors.dart`. Le mode sombre est une proposition de la charte
(à valider), ainsi que ses couleurs sémantiques.

## Règles appliquées
- Textes : uniquement via `context.l10n` (ARB dans `assets/l10n`, FR par défaut/secours, EN).
- Widgets : `Theme` / `context.colors` / `context.semanticColors`, `AppSpacing`, `AppRadius`.
- Validation : `Validators` (sans UI) + message traduit via `ValidationError.message`.
- Erreurs : `AppFailure` → message traduit, jamais de détail technique.
- Aucune opération simulée : `UnconfiguredAuthRepository` échoue explicitement
  (`failureNotConfigured`) tant que l'API n'existe pas. Surcharger `authRepositoryProvider`.

## Écrans livrés (maquette 1 à 6)
Bienvenue · Connexion · Mot de passe oublié · Vérification du code · Nouveau mot de passe · Mot de passe mis à jour.
`/company/create` et `/home` sont des écrans d'attente (`AppPendingPage`) jusqu'aux modules suivants.

## Commandes
    flutter pub get
    flutter gen-l10n
    flutter analyze
    flutter test
