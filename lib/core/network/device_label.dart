import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Modèle de l'appareil (« Samsung SM-A155F »). Le nom choisi par la personne
/// n'est jamais lu.
Future<String> readDeviceLabel() async {
  String model = '';
  try {
    final DeviceInfoPlugin plugin = DeviceInfoPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidDeviceInfo a = await plugin.androidInfo;
      model = deviceModel(a.manufacturer, a.model);
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      model = deviceModel('', (await plugin.iosInfo).modelName);
    }
  } catch (_) {
    // Sans importance : le système suffit à décrire l'appareil.
  }
  return model.isEmpty ? defaultTargetPlatform.name : model;
}

/// Un en-tête HTTP n'admet que des caractères simples.
String deviceModel(String maker, String model) {
  String clean(String v) => v.replaceAll(RegExp(r'[^ -~]'), '').trim();
  final String m = clean(model);
  final String k = clean(maker);
  if (m.isEmpty) return '';
  final String name = k.isEmpty || m.toLowerCase().startsWith(k.toLowerCase())
      ? m
      : '${k[0].toUpperCase()}${k.substring(1)} $m';
  return name.length > 60 ? name.substring(0, 60) : name;
}
