import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jobely/features/notifications/domain/push_messaging.dart';

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging([this._storage = const FlutterSecureStorage()]);

  static const String _registeredKey = 'jobely.push_registered';

  final FlutterSecureStorage _storage;
  Future<bool>? _started;

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  /// La configuration vient de `google-services.json` (Android) ou de
  /// `GoogleService-Info.plist` (iOS), absents d'une version sans Firebase.
  @override
  Future<bool> start() => _started ??= () async {
    try {
      await Firebase.initializeApp();
      return true;
    } on Object catch (e) {
      debugPrint('Firebase indisponible (${e.runtimeType})');
      return false;
    }
  }();

  @override
  Stream<String> get registrations => _fcm.onRegistered;

  /// L'inscription est notée avant l'appel : interrompue, elle sera défaite à
  /// la déconnexion, ou à l'ouverture suivante.
  @override
  Future<void> register() async {
    await _storage.write(key: _registeredKey, value: '1');
    await _fcm.register();
  }

  @override
  Future<void> unregister() async {
    if (await _storage.read(key: _registeredKey) == null) return;
    await _fcm.unregister();
    await _storage.delete(key: _registeredKey);
  }

  @override
  Future<PushPermission> permission() async =>
      _permission(await _fcm.getNotificationSettings());

  @override
  Future<PushPermission> askPermission() async =>
      _permission(await _fcm.requestPermission());

  @override
  Stream<void> get received => FirebaseMessaging.onMessage;

  @override
  Stream<String?> get opened async* {
    final RemoteMessage? first = await _fcm.getInitialMessage();
    if (first != null) yield _notificationId(first);
    yield* FirebaseMessaging.onMessageOpenedApp.map(_notificationId);
  }

  static String? _notificationId(RemoteMessage m) {
    final Object? id = m.data['notificationId'];
    return id is String ? id : null;
  }

  static PushPermission _permission(NotificationSettings s) =>
      switch (s.authorizationStatus) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => PushPermission.granted,
        AuthorizationStatus.notDetermined => PushPermission.notAsked,
        _ => PushPermission.denied,
      };
}
