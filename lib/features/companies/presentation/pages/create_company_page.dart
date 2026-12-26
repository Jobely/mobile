import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_error_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_password_field.dart';
import 'package:jobely/core/widgets/app_requirement_item.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_step_progress.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/companies/presentation/providers/company_providers.dart';
import 'package:jobely/features/legal/presentation/widgets/legal_links.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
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
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _countryCode;
  String? _timeZone;
  String? _headcountId;

  @override
  void dispose() {
    _name.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _headcountLabel(HeadcountRange range) {
    final l10n = context.l10n;
    return range.max == null
        ? l10n.companyHeadcountOpen(range.min)
        : l10n.companyHeadcountRange(range.min, range.max!);
  }

  Future<void> _submit(CompanySetupOptions options) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(createCompanyControllerProvider.notifier)
        .submit(
          CompanyDraft(
            name: _name.text.trim(),
            countryCode: _countryCode!,
            currency: options.countries
                .firstWhere((CountryOption c) => c.code == _countryCode)
                .currency,
            timeZone: _timeZone!,
            headcountRangeId: _headcountId,
            legal: options.legal,
            owner: OwnerDraft(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
            ),
          ),
        );
    if (!mounted) return;
    final Object? error = ref.read(createCompanyControllerProvider).error;
    if (error is AppFailure && error.type == AppFailureType.legalTextChanged) {
      // Versions à jour pour le prochain essai ; la saisie reste.
      ref.invalidate(companySetupOptionsProvider);
    }
    if (!ok) return;
    context.go(
      ref.read(sessionProvider)?.emailVerified ?? true
          ? AppRoutes.plansPath
          : AppRoutes.verifyEmailPath,
    );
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
            onPressed: () => _submit(data),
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
                    hint: l10n.companyCountryHint,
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
                  if (country != null) ...<Widget>[
                    AppSpacing.gapSm,
                    AppFootnote.hint(
                      l10n.companyCurrencyNote(
                        AppFormatters.currencyLabel(
                          country.currency,
                          l10n.localeName,
                        ),
                      ),
                    ),
                  ],
                  AppSpacing.gapLg,
                  AppDropdown<String>(
                    label: l10n.companyTimeZoneLabel,
                    // Sans pays, l'erreur est déjà affichée au-dessus.
                    isRequired: country != null,
                    enabled: !loading && country != null,
                    value: _timeZone,
                    items: <AppDropdownItem<String>>[
                      for (final String tz in country?.timeZones ?? <String>[])
                        AppDropdownItem<String>(value: tz, label: tz),
                    ],
                    onChanged: (String? tz) => setState(() => _timeZone = tz),
                  ),
                  if (data.headcountRanges.isNotEmpty) ...<Widget>[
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
                  AppSpacing.gapXl,
                  AppSectionHeader(title: l10n.companyAccountSection),
                  AppTextField(
                    label: l10n.firstNameLabel,
                    controller: _firstName,
                    enabled: !loading,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.givenName],
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.lastNameLabel,
                    controller: _lastName,
                    enabled: !loading,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.familyName],
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.authEmailLabel,
                    controller: _email,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: Validators.compose(<Validator>[
                      Validators.required,
                      Validators.email,
                    ]),
                  ),
                  AppSpacing.gapLg,
                  AppPasswordField(
                    label: l10n.activateChoosePassword,
                    controller: _password,
                    enabled: !loading,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    validator: Validators.compose(<Validator>[
                      Validators.required,
                      Validators.password,
                    ]),
                  ),
                  AppSpacing.gapMd,
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _password,
                    builder: (BuildContext _, TextEditingValue v, Widget? __) =>
                        Column(
                          children: <Widget>[
                            AppRequirementItem(
                              label: l10n.authRuleMinLength(
                                AppLimits.passwordMinLength,
                              ),
                              isMet: PasswordRules.hasMinLength(v.text),
                            ),
                            AppSpacing.gapSm,
                            AppRequirementItem(
                              label: l10n.authRuleUpperAndDigit,
                              isMet: PasswordRules.hasUpperAndDigit(v.text),
                            ),
                          ],
                        ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapXl,
            AppFootnote.hint(l10n.companyLegalAgreement),
            const LegalLinks(),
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
