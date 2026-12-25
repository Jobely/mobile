import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Réglages de la paie : l'entreprise choisit ses règles.
class PayrollSettingsPage extends ConsumerWidget {
  const PayrollSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<PayrollSettings>(
        value: ref.watch(payrollSettingsProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(payrollSettingsProvider),
        builder: (BuildContext _, PayrollSettings data) => _Form(data: data),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.data});

  final PayrollSettings data;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  TextEditingController? _hours;
  TextEditingController? _percent;
  late bool _fourEyes = widget.data.fourEyes;
  late bool _estimate = widget.data.employeeSeesEstimate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nombres affichés dans la langue de l'utilisateur (« 37,5 »).
    _hours ??= TextEditingController(
      text: context.formatDecimal(widget.data.overtimeWeeklyHours),
    );
    _percent ??= TextEditingController(
      text: widget.data.overtimePercent == null
          ? ''
          : context.formatDecimal(widget.data.overtimePercent!),
    );
  }

  @override
  void dispose() {
    _hours?.dispose();
    _percent?.dispose();
    super.dispose();
  }

  /// `null` si le nombre est refusé.
  static double? _number(
    String text, {
    required int decimals,
    required double min,
    required double max,
  }) {
    final String v = text.trim().replaceAll(',', '.');
    if (!RegExp('^\\d{1,3}(\\.\\d{1,$decimals})?\$').hasMatch(v)) return null;
    final double n = double.parse(v);
    return n >= min && n <= max ? n : null;
  }

  Future<void> _save(double hours, double? percent) async {
    FocusScope.of(context).unfocus();
    final bool ok = await ref
        .read(payrollControllerProvider.notifier)
        .saveSettings(
          PayrollSettings(
            fourEyes: _fourEyes,
            employeeSeesEstimate: _estimate,
            overtimeWeeklyHours: hours,
            overtimePercent: percent,
          ),
          fourEyes: _fourEyes == widget.data.fourEyes ? null : _fourEyes,
        );
    if (ok && mounted) context.popOrGo(AppRoutes.payMonthPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(payrollControllerProvider);
    final bool canEdit = ref.can(AppPermissions.payrollValidate);
    final bool enabled = canEdit && !action.isLoading;
    final double? hours = _number(_hours!.text, decimals: 1, min: 1, max: 168);
    final bool noPercent = _percent!.text.trim().isEmpty;
    final double? percent = noPercent
        ? null
        : _number(_percent!.text, decimals: 2, min: 0, max: 500);
    final bool valid = hours != null && (noPercent || percent != null);
    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.payMonthPath),
      title: l10n.paySettingsTitle,
      bottom: canEdit
          ? AppButton(
              label: l10n.commonSave,
              isLoading: action.isLoading,
              onPressed: valid ? () => _save(hours, percent) : null,
            )
          : null,
      children: <Widget>[
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapLg,
        ],
        AppListCard(
          children: <Widget>[
            AppToggleRow(
              label: l10n.paySettingsEstimate,
              hint: l10n.paySettingsEstimateHint,
              value: _estimate,
              onChanged: enabled
                  ? (bool v) => setState(() => _estimate = v)
                  : null,
            ),
            AppToggleRow(
              label: l10n.paySettingsFourEyes,
              // Le serveur réserve ce choix au propriétaire.
              hint: ref.can(AppPermissions.rolesAssign)
                  ? l10n.paySettingsFourEyesHint
                  : l10n.paySettingsFourEyesOwner,
              value: _fourEyes,
              onChanged: enabled && ref.can(AppPermissions.rolesAssign)
                  ? (bool v) => setState(() => _fourEyes = v)
                  : null,
            ),
          ],
        ),
        AppSpacing.gapXl,
        AppTextField(
          label: l10n.paySettingsWeekly,
          controller: _hours,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.paySettingsWeeklyHint),
        AppSpacing.gapLg,
        AppTextField(
          label: l10n.paySettingsPercent,
          controller: _percent,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.paySettingsPercentHint),
        if (!valid) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: l10n.paySettingsInvalid),
        ],
        AppSpacing.gapLg,
        AppFootnote(l10n.paySettingsNote),
      ],
    );
  }
}
