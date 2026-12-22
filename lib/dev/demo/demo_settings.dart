import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simulations activables depuis la galerie pour voir les états d'erreur et vides.
class DemoSettings {
  const DemoSettings({
    this.failNetwork = false,
    this.forbidden = false,
    this.emptyData = false,
    this.failPayment = false,
  });

  final bool failNetwork;
  final bool forbidden;
  final bool emptyData;
  final bool failPayment;

  DemoSettings copyWith({
    bool? failNetwork,
    bool? forbidden,
    bool? emptyData,
    bool? failPayment,
  }) => DemoSettings(
    failNetwork: failNetwork ?? this.failNetwork,
    forbidden: forbidden ?? this.forbidden,
    emptyData: emptyData ?? this.emptyData,
    failPayment: failPayment ?? this.failPayment,
  );
}

class DemoSettingsNotifier extends Notifier<DemoSettings> {
  @override
  DemoSettings build() => const DemoSettings();

  void update(DemoSettings Function(DemoSettings s) change) =>
      state = change(state);
}

final NotifierProvider<DemoSettingsNotifier, DemoSettings>
demoSettingsProvider = NotifierProvider<DemoSettingsNotifier, DemoSettings>(
  DemoSettingsNotifier.new,
);
