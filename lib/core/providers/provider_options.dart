/// Riverpod 3 relance par défaut les providers en erreur. Pour les appels
/// réseau on préfère afficher l'erreur et laisser l'utilisateur réessayer.
Duration? noRetry(int retryCount, Object error) => null;
