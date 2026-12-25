import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/presentation/device_labels.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';

/// Appareils connectés à son compte et dernières connexions.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  /// [device] `null` : tous les autres.
  Future<void> _disconnect(
    BuildContext context,
    WidgetRef ref,
    UserDevice? device,
  ) async {
    final l10n = context.l10n;
    final bool ok = await AppDialog.confirm(
      context,
      title: device == null
          ? l10n.devicesDisconnectOthers
          : l10n.deviceDisconnectTitle(deviceName(device.label, l10n)),
      message: l10n.deviceDisconnectMessage,
      confirmLabel: l10n.deviceDisconnect,
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    final bool done = await ref
        .read(securityControllerProvider.notifier)
        .disconnect(device?.id);
    if (!context.mounted) return;
    if (!done) {
      AppFeedback.showError(
        context,
        ref.read(securityControllerProvider).error!,
      );
    }
    // Même après un refus : l'appareil a pu être déconnecté ailleurs.
    ref.invalidate(devicesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bool busy = ref.watch(securityControllerProvider).isLoading;
    return AppAsyncView<DeviceOverview>(
      value: ref.watch(devicesProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(devicesProvider),
      builder: (BuildContext _, DeviceOverview data) {
        final bool severalCompanies =
            data.devices.map((UserDevice d) => d.company).toSet().length > 1;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.profilePath),
          title: l10n.profileDevices,
          subtitle: l10n.devicesSubtitle,
          children: <Widget>[
            AppListCard(
              children: <Widget>[
                for (final UserDevice d in data.devices)
                  AppListRow(
                    title: deviceName(d.label, l10n),
                    subtitle: <String>[
                      if (severalCompanies && d.company != null) d.company!,
                      l10n.deviceSince(context.formatDayTime(d.since)),
                      if (!d.isCurrent)
                        l10n.deviceLastSeen(
                          context.formatDayTime(d.lastSeenAt),
                        ),
                    ].join('\n'),
                    trailing: d.isCurrent
                        ? AppBadge(
                            label: l10n.deviceCurrent,
                            tone: AppTone.success,
                          )
                        : IconButton(
                            icon: const Icon(Icons.logout_rounded),
                            tooltip: l10n.deviceDisconnect,
                            onPressed: busy
                                ? null
                                : () => _disconnect(context, ref, d),
                          ),
                  ),
              ],
            ),
            if (data.devices.any((UserDevice d) => !d.isCurrent)) ...<Widget>[
              AppSpacing.gapLg,
              AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.devicesDisconnectOthers,
                isLoading: busy,
                onPressed: () => _disconnect(context, ref, null),
              ),
            ],
            AppSpacing.gapXl,
            AppSectionHeader(title: l10n.loginsTitle),
            if (data.logins.isEmpty)
              AppFootnote.hint(l10n.loginsEmpty)
            else
              AppListCard(
                children: <Widget>[
                  for (final LoginEvent e in data.logins)
                    AppListRow(
                      title: switch (e.outcome) {
                        LoginOutcome.success => l10n.loginSuccess,
                        LoginOutcome.passwordRefused => l10n.loginPassword,
                        LoginOutcome.codeRefused => l10n.loginCode,
                      },
                      subtitle: <String>[
                        '${deviceName(e.label, l10n)} · '
                            '${context.formatDayTime(e.at)}',
                        if (e.ip != null) l10n.loginAddress(e.ip!),
                      ].join('\n'),
                      trailing: e.outcome == LoginOutcome.success
                          ? null
                          : AppBadge(
                              label: l10n.loginRefused,
                              tone: AppTone.warning,
                            ),
                    ),
                ],
              ),
            AppSpacing.gapLg,
            AppFootnote.hint(l10n.devicesNote),
          ],
        );
      },
    );
  }
}
