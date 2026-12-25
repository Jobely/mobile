import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/notifications/domain/push_messaging.dart';
import 'package:jobely/features/notifications/presentation/providers/notification_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// `null` : pas d'envoi sur le téléphone (démo, tests).
final Provider<PushMessaging?> pushMessagingProvider = Provider<PushMessaging?>(
  (Ref ref) => null,
);

enum PushStatus {
  /// Rien à proposer : version ou serveur sans Firebase, ou hors ligne.
  unavailable,

  /// Le téléphone est inscrit, mais il ne montre pas les notifications.
  blocked,
  active,
}

/// Session complète : ni mot de passe provisoire, ni abonnement en défaut.
final Provider<bool> _readyProvider = Provider<bool>((Ref ref) {
  final AppSession? s = ref.watch(sessionProvider);
  return s != null && !s.billingRestricted && !s.passwordChangeRequired;
});

/// Inscrit ce téléphone à chaque ouverture et à chaque connexion ; le
/// désinscrit à la déconnexion.
class PushController extends Notifier<PushStatus> {
  PushMessaging? get _messaging => ref.read(pushMessagingProvider);

  @override
  PushStatus build() {
    ref.watch(sessionKeyProvider);
    final bool ready = ref.watch(_readyProvider);
    if (_messaging != null) {
      final AppLifecycleListener listener = AppLifecycleListener(
        onResume: () => _quietly(_resume),
      );
      ref.onDispose(listener.dispose);
      _quietly(() => ready ? _register(ref) : _forget(ref));
    }
    return PushStatus.unavailable;
  }

  /// Un échec n'empêche jamais d'utiliser l'application : il sera retenté au
  /// retour dans l'application.
  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      debugPrint('Notifications du téléphone : ${e.runtimeType}');
    }
  }

  /// [ref] : celui de cette session ; il se ferme quand elle change.
  Future<void> _register(Ref ref) async {
    final PushMessaging messaging = _messaging!;
    if (!await messaging.start() || !ref.mounted) return;
    final StreamSubscription<String> registrations = messaging.registrations
        .listen((String id) => _quietly(() => _announce(ref, id)));
    final StreamSubscription<void> received = messaging.received.listen((_) {
      ref
        ..invalidate(unreadNotificationsProvider)
        ..invalidate(notificationsProvider);
    });
    ref
      ..onDispose(registrations.cancel)
      ..onDispose(received.cancel);
    await messaging.register();
  }

  Future<void> _announce(Ref ref, String installationId) async {
    if (!ref.mounted) return;
    final bool enabled = await ref
        .read(notificationRepositoryProvider)
        .registerDevice(
          installationId,
          ios: defaultTargetPlatform == TargetPlatform.iOS,
          // Même choix que l'application : français, sauf téléphone en anglais.
          language:
              WidgetsBinding.instance.platformDispatcher.locale.languageCode ==
                  'en'
              ? 'en'
              : 'fr',
        );
    // La question n'est posée que si le serveur envoie vraiment.
    if (!enabled || !ref.mounted) return;
    PushPermission permission = await _messaging!.permission();
    if (permission == PushPermission.notAsked) {
      permission = await _messaging!.askPermission();
    }
    if (ref.mounted) _show(permission);
  }

  /// Au démarrage, la session n'est pas encore relue : seule l'absence de
  /// jeton prouve la déconnexion.
  Future<void> _forget(Ref ref) async {
    if (ref.read(sessionProvider) != null) return;
    if (await ref.read(apiClientProvider).hasSession()) return;
    if (await _messaging!.start()) await _messaging!.unregister();
  }

  Future<void> _resume() async {
    if (state == PushStatus.unavailable) {
      if (ref.read(_readyProvider) && await _messaging!.start()) {
        await _messaging!.register();
      }
    } else {
      final Ref current = ref;
      final PushPermission permission = await _messaging!.permission();
      if (current.mounted) _show(permission);
    }
  }

  /// Bouton « Activer » ; `false` : à autoriser dans les réglages du téléphone.
  Future<bool> enable() async {
    final Ref current = ref;
    final PushPermission permission = await _messaging!.askPermission();
    if (current.mounted) _show(permission);
    return permission == PushPermission.granted;
  }

  void _show(PushPermission p) => state = p == PushPermission.granted
      ? PushStatus.active
      : PushStatus.blocked;
}

final NotifierProvider<PushController, PushStatus> pushControllerProvider =
    NotifierProvider<PushController, PushStatus>(PushController.new);

/// Notification touchée, en attente d'une session prête. L'identifiant est
/// `null` quand il y en a plusieurs : la liste suffit.
typedef PushTap = ({String? notificationId});

class PushTapNotifier extends Notifier<PushTap?> {
  @override
  PushTap? build() {
    final PushMessaging? messaging = ref.read(pushMessagingProvider);
    if (messaging != null) unawaited(_listen(ref, messaging));
    return null;
  }

  Future<void> _listen(Ref ref, PushMessaging messaging) async {
    if (!await messaging.start() || !ref.mounted) return;
    final StreamSubscription<String?> taps = messaging.opened.listen(
      (String? id) => state = (notificationId: id),
      onError: (Object _) {},
    );
    ref.onDispose(taps.cancel);
  }

  void clear() => state = null;
}

final NotifierProvider<PushTapNotifier, PushTap?> pushTapProvider =
    NotifierProvider<PushTapNotifier, PushTap?>(PushTapNotifier.new);

/// Ce qu'il faut ouvrir maintenant.
final Provider<PushTap?> pushToOpenProvider = Provider<PushTap?>(
  (Ref ref) => ref.watch(_readyProvider) ? ref.watch(pushTapProvider) : null,
);
