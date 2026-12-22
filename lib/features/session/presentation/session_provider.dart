import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/session/domain/app_session.dart';

/// Session courante (`null` = non connecté). Alimentée uniquement par les
/// réponses du serveur (connexion, activation de compte).
class SessionNotifier extends Notifier<AppSession?> {
  @override
  AppSession? build() => null;

  void signedIn(AppSession session) => state = session;

  void signOut() => state = null;
}

final NotifierProvider<SessionNotifier, AppSession?> sessionProvider =
    NotifierProvider<SessionNotifier, AppSession?>(SessionNotifier.new);
