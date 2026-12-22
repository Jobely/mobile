import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_error_state.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_step_progress.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:flutter/material.dart';

/// Écran 7 · Création de l'espace entreprise (étape 1 sur 3).
class CreateCompanyPage extends ConsumerStatefulWidget {
  const CreateCompanyPage({super.key});

  @override
  ConsumerState<CreateCompanyPage> createState() => _CreateCompanyPageState();
}

class _CreateCompanyPageState extends ConsumerState<CreateCompanyPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  String? _countryCode;
  String? _timeZone;
  String? _headcountId;
  bool _defaultsApplied = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _applyDefaults(CompanySetupOptions options) {
    if (_defaultsApplied) return;
    _defaultsApplied = true;
    final String? code = options.defaultCountryCode;
    final CountryOption? country = options.countries
        .where((CountryOption c) => c.code == code)
        .firstOrNull;
    if (country != null) {
      _countryCode = country.code;
      _timeZone = country.timeZones.firstOrNull;
    }
  }

  String _headcountLabel(HeadcountRange range) {
    final l10n = context.l10n;
    return range.max == null
        ? l10n.companyHeadcountOpen(range.min)
        : l10n.companyHeadcountRange(range.min, range.max!);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(createCompanyControllerProvider.notifier)
        .submit(
          CompanyDraft(
            name: _name.text.trim(),
            countryCode: _countryCode!,
            timeZone: _timeZone!,
            headcountRangeId: _headcountId!,
          ),
        );
    if (ok && mounted) context.go(AppRoutes.plansPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<CompanySetupOptions> options = ref.watch(
      companySetupOptionsProvider,
    );

    return options.when(
      loading: () => const Scaffold(body: AppLoader()),
      error: (Object error, StackTrace _) => Scaffold(
        appBar: AppBar(),
        body: AppErrorState(
          message: errorMessage(error, l10n),
          onRetry: () => ref.invalidate(companySetupOptionsProvider),
        ),
      ),
      data: (CompanySetupOptions data) {
        _applyDefaults(data);
        final AsyncValue<void> state = ref.watch(
          createCompanyControllerProvider,
        );
        final bool loading = state.isLoading;
        final CountryOption? country = data.countries
            .where((CountryOption c) => c.code == _countryCode)
            .firstOrNull;

        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.welcomePath),
          header: const AppStepProgress(current: 1, total: 3),
          title: l10n.companyCreateTitle,
          subtitle: l10n.companyCreateSubtitle,
          bottom: AppButton(
            label: l10n.commonContinue,
            isLoading: loading,
            onPressed: _submit,
          ),
          children: <Widget>[
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppTextField(
                    label: l10n.companyNameLabel,
                    controller: _name,
                    enabled: !loading,
                    textInputAction: TextInputAction.next,
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppDropdown<String>(
                    label: l10n.companyCountryLabel,
                    enabled: !loading,
                    value: _countryCode,
                    items: <AppDropdownItem<String>>[
                      for (final CountryOption c in data.countries)
                        AppDropdownItem<String>(value: c.code, label: c.name),
                    ],
                    onChanged: (String? code) => setState(() {
                      _countryCode = code;
                      _timeZone = data.countries
                          .where((CountryOption c) => c.code == code)
                          .firstOrNull
                          ?.timeZones
                          .firstOrNull;
                    }),
                  ),
                  AppSpacing.gapLg,
                  AppDropdown<String>(
                    label: l10n.companyTimeZoneLabel,
                    enabled: !loading && country != null,
                    value: _timeZone,
                    items: <AppDropdownItem<String>>[
                      for (final String tz in country?.timeZones ?? <String>[])
                        AppDropdownItem<String>(value: tz, label: tz),
                    ],
                    onChanged: (String? tz) => setState(() => _timeZone = tz),
                  ),
                  AppSpacing.gapLg,
                  AppDropdown<String>(
                    label: l10n.companyHeadcountLabel,
                    enabled: !loading,
                    value: _headcountId,
                    items: <AppDropdownItem<String>>[
                      for (final HeadcountRange r in data.headcountRanges)
                        AppDropdownItem<String>(
                          value: r.id,
                          label: _headcountLabel(r),
                        ),
                    ],
                    onChanged: (String? id) =>
                        setState(() => _headcountId = id),
                  ),
                ],
              ),
            ),
            if (state.hasError && !loading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(state.error!, l10n),
              ),
            ],
          ],
        );
      },
    );
  }
}
