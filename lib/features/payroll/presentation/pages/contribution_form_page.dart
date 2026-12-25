import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/localization/generated/app_localizations.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_month_picker.dart';
import 'package:jobely/core/widgets/app_people_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';
import 'package:jobely/features/payroll/presentation/contribution_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/contribution_providers.dart';
import 'package:jobely/features/payroll/presentation/providers/payroll_providers.dart';

/// Nouvelle cotisation, ou nouvelles règles de [contributionId] à partir d'un
/// mois. Aucune valeur n'est proposée : l'entreprise saisit les siennes.
class ContributionFormPage extends ConsumerWidget {
  const ContributionFormPage({this.contributionId, super.key});

  final String? contributionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<Contributions>(
        value: ref.watch(contributionsProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(contributionsProvider),
        builder: (BuildContext _, Contributions data) => _Form(
          currency: data.currency,
          changing: data.items
              .where((Contribution c) => c.id == contributionId)
              .firstOrNull,
          // Le mois regardé dans la paie, pour que l'effet soit visible.
          month: ref.read(payMonthCursorProvider),
        ),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.currency, required this.month, this.changing});

  final String currency;
  final DateTime month;
  final Contribution? changing;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const int _maxName = 60;
  static const TextInputType _decimal = TextInputType.numberWithOptions(
    decimal: true,
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey _typesKey = GlobalKey();
  late final ContributionVersion? _before = widget.changing?.shown;
  late final TextEditingController _name = TextEditingController(
    text: _before?.name,
  );
  final TextEditingController _employee = TextEditingController();
  final TextEditingController _employer = TextEditingController();
  final TextEditingController _ceiling = TextEditingController();
  late ContributionMode _mode = _before?.mode ?? ContributionMode.percent;
  late final Set<CompensationType> _types = <CompensationType>{
    ...?_before?.types,
  };
  late bool _bonuses = _before?.includeBonuses ?? false;
  late List<PersonRef> _excluded = _before?.excluded ?? const <PersonRef>[];
  late DateTime _from = _initialMonth;
  bool _filled = false;
  bool _submitted = false;

  DateTime? get _start => widget.changing?.startsOn;
  DateTime get _initialMonth =>
      _start != null && widget.month.isBefore(_start!) ? _start! : widget.month;

  bool get _percent => _mode == ContributionMode.percent;
  int get _decimals => AppFormatters.decimalDigits(widget.currency);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    // Décimales dans la langue de l'utilisateur (« 4,5 »).
    final String mark = context.l10n.localeName == 'fr' ? ',' : '.';
    String show(String? v) => (v ?? '').replaceFirst('.', mark);
    _employee.text = show(_before?.employee);
    _employer.text = show(_before?.employer);
    final Money? ceiling = _before?.ceiling;
    if (ceiling != null) {
      final String digits = '${ceiling.minorUnits}'.padLeft(_decimals + 1, '0');
      final int cut = digits.length - _decimals;
      _ceiling.text = _decimals == 0
          ? digits
          : '${digits.substring(0, cut)}$mark${digits.substring(cut)}';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _employee.dispose();
    _employer.dispose();
    _ceiling.dispose();
    super.dispose();
  }

  void _leave() => context.popOrGo(AppRoutes.contributionsPath);

  String? _share(TextEditingController c) => _percent
      ? parsePercent(c.text)
      : parseAmount(c.text, decimals: _decimals);

  /// Au moins une des deux parts, et chacune acceptable.
  ValidationError? _checkShare(String? value) {
    if (_employee.text.trim().isEmpty && _employer.text.trim().isEmpty) {
      return ValidationError.required;
    }
    return _percent
        ? Validators.percent(value)
        : Validators.positiveAmount(decimals: _decimals)(value);
  }

  void _setMode(ContributionMode mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      // « 4 » ne veut pas dire la même chose en % et en francs.
      _employee.clear();
      _employer.clear();
      _ceiling.clear();
    });
  }

  Future<void> _choosePeople() async {
    final List<PersonRef>? people = await showPeopleSheet(
      context,
      title: context.l10n.contributionExcluded,
      hint: context.l10n.contributionExcludedHint,
      chosen: _excluded,
      people: payPeopleProvider,
    );
    if (people != null && mounted) setState(() => _excluded = people);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final bool filled = _formKey.currentState?.validate() ?? false;
    if (!filled || _types.isEmpty) {
      // L'erreur peut être hors de l'écran : on y revient.
      final BuildContext? target =
          (filled ? _typesKey : _formKey).currentContext;
      if (target != null) {
        await Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
        );
      }
      return;
    }
    final ContributionController controller = ref.read(
      contributionControllerProvider.notifier,
    );
    final ContributionDraft draft = ContributionDraft(
      name: _name.text.trim(),
      mode: _mode,
      employee: _share(_employee),
      employer: _share(_employer),
      ceiling: _percent
          ? parseAmount(_ceiling.text, decimals: _decimals)
          : null,
      types: <CompensationType>[
        for (final CompensationType t in contributionTypes)
          if (_types.contains(t)) t,
      ],
      includeBonuses: _bonuses,
      excluded: <String>[for (final PersonRef p in _excluded) p.id],
      from: _from,
    );
    final bool ok = await runWithPassword(
      context,
      failure: () => controller.failure,
      action: () => controller.save(widget.changing?.id, draft),
    );
    if (ok && mounted) _leave();
  }

  static String _error(Object error, AppLocalizations l10n) =>
      error is AppFailure && error.type == AppFailureType.ownCompensation
      ? l10n.contributionOwnExclusion
      : errorMessage(error, l10n);

  /// Champ de valeur ; un montant est relu avec ses espaces.
  List<Widget> _value(
    TextEditingController controller,
    String label, {
    required bool enabled,
    required Validator validator,
    bool percent = false,
  }) {
    final l10n = context.l10n;
    final String? amount = percent
        ? null
        : parseAmount(controller.text, decimals: _decimals);
    final String unit = percent
        ? '%'
        : AppFormatters.currencySymbol(widget.currency, l10n.localeName);
    return <Widget>[
      AppTextField(
        label: '$label ($unit)',
        controller: controller,
        enabled: enabled,
        keyboardType: _decimal,
        validator: validator,
        onChanged: (_) => setState(() {}),
      ),
      if (amount != null) ...<Widget>[
        AppSpacing.gapSm,
        AppFootnote.hint(
          l10n.payPerMonth(
            context.formatMoney(
              Money.typed(amount, widget.currency, _decimals),
            ),
          ),
        ),
      ],
      AppSpacing.gapLg,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(contributionControllerProvider);
    final bool enabled = !state.isLoading;
    return AppFormPage(
      onBack: _leave,
      title: widget.changing == null
          ? l10n.contributionAdd
          : l10n.contributionChange,
      subtitle: _before?.name,
      bottom: AppButton(
        label: l10n.commonSave,
        isLoading: state.isLoading,
        onPressed: _submit,
      ),
      children: <Widget>[
        AppFootnote(l10n.contributionsNote),
        AppSpacing.gapLg,
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppTextField(
                label: l10n.contributionName,
                hint: l10n.contributionNameHint,
                controller: _name,
                enabled: enabled,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(_maxName),
                ],
                validator: Validators.compose(<Validator>[
                  Validators.required,
                  Validators.plainName,
                ]),
              ),
              AppSpacing.gapSm,
              AppFootnote.hint(l10n.payExtraVisible),
              AppSpacing.gapLg,
              AppSegmentedControl<ContributionMode>(
                segments: <AppSegment<ContributionMode>>[
                  AppSegment<ContributionMode>(
                    value: ContributionMode.percent,
                    label: l10n.contributionModePercent,
                  ),
                  AppSegment<ContributionMode>(
                    value: ContributionMode.fixed,
                    label: l10n.contributionModeFixed,
                  ),
                ],
                selected: _mode,
                onChanged: (ContributionMode m) {
                  if (enabled) _setMode(m);
                },
              ),
              AppSpacing.gapSm,
              AppFootnote.hint(
                _percent
                    ? l10n.contributionModePercentHint
                    : l10n.contributionModeFixedHint,
              ),
              AppSpacing.gapLg,
              ..._value(
                _employee,
                l10n.contributionShareEmployee,
                enabled: enabled,
                validator: _checkShare,
                percent: _percent,
              ),
              ..._value(
                _employer,
                l10n.contributionShareEmployer,
                enabled: enabled,
                validator: _checkShare,
                percent: _percent,
              ),
              AppFootnote.hint(l10n.contributionShareHint),
              AppSpacing.gapLg,
              if (_percent) ...<Widget>[
                ..._value(
                  _ceiling,
                  l10n.contributionCeiling,
                  enabled: enabled,
                  validator: Validators.positiveAmount(decimals: _decimals),
                ),
                AppFootnote.hint(l10n.contributionCeilingHint),
                AppSpacing.gapLg,
              ],
            ],
          ),
        ),
        AppSectionHeader(key: _typesKey, title: l10n.contributionAppliesTo),
        if (_submitted && _types.isEmpty) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: l10n.contributionTypesRequired,
          ),
          AppSpacing.gapMd,
        ],
        AppListCard(
          children: <Widget>[
            for (final CompensationType t in contributionTypes)
              AppToggleRow(
                label: t.label(l10n),
                value: _types.contains(t),
                onChanged: enabled
                    ? (bool v) =>
                          setState(() => v ? _types.add(t) : _types.remove(t))
                    : null,
              ),
            AppToggleRow(
              label: l10n.contributionIncludeBonuses,
              hint: l10n.contributionIncludeBonusesHint,
              value: _bonuses,
              onChanged: enabled
                  ? (bool v) => setState(() => _bonuses = v)
                  : null,
            ),
          ],
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.contributionBaseHint),
        AppSpacing.gapLg,
        AppListCard(
          children: <Widget>[
            AppListRow(
              title: l10n.contributionExcluded,
              subtitle: _excluded.isEmpty
                  ? l10n.contributionExcludedNone
                  : _excluded.map((PersonRef p) => p.name).join(', '),
              showChevron: true,
              onTap: enabled ? _choosePeople : null,
            ),
          ],
        ),
        AppSpacing.gapXl,
        AppSectionHeader(title: l10n.contributionFirstMonth),
        AppMonthPicker(
          month: _from,
          first: _start,
          last: DateTime(DateTime.now().year + 5, 12),
          onPrevious: () =>
              setState(() => _from = DateTime(_from.year, _from.month - 1)),
          onNext: () =>
              setState(() => _from = DateTime(_from.year, _from.month + 1)),
        ),
        AppSpacing.gapSm,
        AppFootnote.hint(l10n.contributionFirstMonthHint),
        if (state.hasError && !state.isLoading) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: _error(state.error!, l10n)),
        ],
      ],
    );
  }
}
