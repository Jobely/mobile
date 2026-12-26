import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/hours_format.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:jobely/features/attendance/presentation/widgets/work_category_field.dart';

/// Correction d'une déclaration existante : le même formulaire, prérempli.
class CorrectHoursPage extends ConsumerWidget {
  const CorrectHoursPage({required this.entryId, super.key});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<TimesheetDetails>(
        value: ref.watch(timesheetEntryProvider(entryId)),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(timesheetEntryProvider(entryId)),
        // La clé recharge le formulaire si la déclaration a changé entre-temps.
        builder: (BuildContext _, TimesheetDetails d) => DeclareHoursPage(
          key: ValueKey<int>(d.entry.version),
          entry: d.entry,
          employeeId: d.employeeId,
          employeeName: d.entry.own ? null : d.employeeName,
        ),
      );
}

/// Déclarer pour un collaborateur (sans téléphone, par exemple).
class DeclareForPage extends ConsumerWidget {
  const DeclareForPage({required this.employeeId, super.key});

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<EmployeeFile>(
        value: ref.watch(employeeFileProvider(employeeId)),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(employeeFileProvider(employeeId)),
        builder: (BuildContext _, EmployeeFile e) =>
            DeclareHoursPage(employeeId: e.id, employeeName: e.name),
      );
}

/// Écrans 22 et 46 · Déclarer des heures (avec erreurs de validation).
class DeclareHoursPage extends ConsumerStatefulWidget {
  const DeclareHoursPage({
    this.entry,
    this.employeeId,
    this.employeeName,
    this.day,
    super.key,
  });

  /// Déclaration à corriger ; `null` pour une nouvelle.
  final TimesheetEntry? entry;

  /// Saisie pour un collaborateur si [employeeName] est donné : motif obligatoire.
  final String? employeeId;
  final String? employeeName;

  /// Jour proposé (choisi dans le calendrier) ; ignoré s'il n'est pas déclarable.
  final DateTime? day;

  bool get forOther => employeeName != null;
  bool get reasonRequired => forOther || (entry?.needsAnswer ?? false);

  @override
  ConsumerState<DeclareHoursPage> createState() => _DeclareHoursPageState();
}

class _DeclareHoursPageState extends ConsumerState<DeclareHoursPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _comment = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  late DateTime _date;
  TimeOfDay? _start;
  TimeOfDay? _end;
  int _break = 0;

  /// `null` tant que l'utilisateur n'a rien changé.
  List<WorkCategory>? _chosen;
  bool _categoryMissing = false;
  List<TimesheetIssue> _issues = const <TimesheetIssue>[];

  @override
  void initState() {
    super.initState();
    final TimesheetEntry? e = widget.entry;
    final DateTime? day = widget.day;
    _date =
        e?.date ??
        (day != null && TimesheetDraft.canDeclareOn(day)
            ? DateUtils.dateOnly(day)
            : DateUtils.dateOnly(DateTime.now()));
    if (e == null) return;
    _start = e.start.timeOfDay;
    _end = e.end.timeOfDay;
    _break = e.breakMinutes;
    _comment.text = e.comment ?? '';
  }

  @override
  void dispose() {
    _reason.dispose();
    _comment.dispose();
    super.dispose();
  }

  LocalTime _local(TimeOfDay t) => LocalTime(t.hour, t.minute);

  /// Une seule catégorie proposée (« Général » au départ) : déjà choisie.
  List<WorkCategory> _selected(List<WorkCategory>? offered) {
    final List<WorkCategory> kept =
        widget.entry?.categories ?? const <WorkCategory>[];
    final List<WorkCategory>? chosen = _chosen;
    if (chosen == null) {
      return kept.isEmpty && offered?.length == 1 ? offered! : kept;
    }
    if (offered == null) return chosen;
    // Désactivée pendant la saisie : elle disparaît du choix.
    final Set<String> known = <String>{
      for (final WorkCategory c in offered.followedBy(kept)) c.id,
    };
    return chosen.where((WorkCategory c) => known.contains(c.id)).toList();
  }

  TimesheetDraft? _draft() {
    if (_start == null || _end == null) return null;
    return TimesheetDraft(
      date: _date,
      start: _local(_start!),
      end: _local(_end!),
      breakMinutes: _break,
      categories: _selected(ref.read(workCategoriesProvider).value),
      // Ancien texte libre : une correction ne l'efface pas.
      project: widget.entry?.project,
      comment: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool formOk = _formKey.currentState?.validate() ?? false;
    final TimesheetDraft? draft = _draft();
    final List<TimesheetIssue> issues =
        draft?.validate() ?? const <TimesheetIssue>[];
    final bool noCategory = _selected(ref.read(workCategoriesProvider).value)
        .isEmpty;
    setState(() {
      _issues = issues;
      _categoryMissing = noCategory;
    });
    if (!formOk || draft == null || issues.isNotEmpty || noCategory) return;
    final HoursController controller = ref.read(
      hoursControllerProvider.notifier,
    );
    final TimesheetEntry? entry = widget.entry;
    final String reason = _reason.text.trim();
    final bool ok = entry == null
        ? await controller.submit(
            draft,
            onBehalf: widget.forOther
                ? (employeeId: widget.employeeId!, reason: reason)
                : null,
          )
        : await controller.correct(
            entry,
            draft,
            reason: reason.isEmpty ? null : reason,
          );
    if (!ok || !mounted) return;
    if (widget.forOther) {
      context.popOrGo(AppRoutes.memberHoursLocation(widget.employeeId!));
    } else if (entry == null) {
      // Retour au calendrier de l'accueil, ou à la liste des heures.
      context.popOrGo(AppRoutes.hoursPath);
    } else {
      context.go(AppRoutes.hoursPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(hoursControllerProvider);
    final bool loading = state.isLoading;
    final AsyncValue<List<WorkCategory>> categories = ref.watch(
      workCategoriesProvider,
    );
    final TimesheetDraft? preview = _draft();
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    // Un oubli découvert tard : les RH et le propriétaire, pour un autre.
    final DateTime oldest =
        widget.forOther && ref.can(AppPermissions.attendanceClosePeriod)
        ? DateTime(today.year - 1)
        : DateTime(
            today.year,
            today.month,
            today.day - TimesheetDraft.maxDaysBack,
          );

    final String? endError = _issues.contains(TimesheetIssue.tooLong)
        ? l10n.hoursErrorTooLong
        : null;
    final String? breakError = _issues.contains(TimesheetIssue.breakTooLong)
        ? l10n.hoursErrorBreakTooLong
        : null;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.hoursPath),
      title: widget.entry == null ? l10n.declareTitle : l10n.hoursCorrectTitle,
      subtitle: widget.employeeName == null
          ? null
          : l10n.declareForOther(widget.employeeName!),
      bottom: AppButton(
        label: widget.entry == null
            ? l10n.declareSubmit
            : l10n.hoursCorrectSubmit,
        isLoading: loading,
        // La catégorie choisie d'office n'est connue qu'une fois la liste lue.
        onPressed: categories.isLoading ? null : _submit,
      ),
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppDateField(
                label: l10n.declareDate,
                value: _date,
                enabled: !loading,
                // Le jour déjà déclaré reste permis au-delà de 31 jours.
                firstDate: _date.isBefore(oldest) ? _date : oldest,
                lastDate: _date.isAfter(today) ? _date : today,
                onChanged: (DateTime d) => setState(() => _date = d),
              ),
              AppSpacing.gapLg,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareStart,
                      value: _start,
                      enabled: !loading,
                      onChanged: (TimeOfDay t) => setState(() {
                        _start = t;
                        _issues = const <TimesheetIssue>[];
                      }),
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: AppTimeField(
                      label: l10n.declareEnd,
                      value: _end,
                      enabled: !loading,
                      errorText: endError,
                      onChanged: (TimeOfDay t) => setState(() {
                        _end = t;
                        _issues = const <TimesheetIssue>[];
                      }),
                    ),
                  ),
                ],
              ),
              if (preview != null && preview.endsNextDay)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.hoursEndsNextDay,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              AppSpacing.gapLg,
              AppDurationField(
                label: l10n.declareBreak,
                minutes: _break,
                zeroLabel: l10n.declareBreakNone,
                enabled: !loading,
                errorText: breakError,
                onChanged: (int minutes) => setState(() {
                  _break = minutes;
                  _issues = const <TimesheetIssue>[];
                }),
              ),
              AppSpacing.gapLg,
              WorkCategoryField(
                offered: categories,
                current: widget.entry?.categories ?? const <WorkCategory>[],
                selected: _selected(categories.value),
                enabled: !loading,
                errorText: _categoryMissing
                    ? l10n.declareCategoryRequired
                    : null,
                onChanged: (List<WorkCategory> c) => setState(() {
                  _chosen = c;
                  _categoryMissing = false;
                }),
                onRetry: () => ref.invalidate(workCategoriesProvider),
              ),
              AppSpacing.gapLg,
              AppTextField(
                label: l10n.declareComment,
                controller: _comment,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(1000),
                ],
                enabled: !loading,
                maxLines: 3,
              ),
              if (widget.entry != null || widget.forOther) ...<Widget>[
                AppSpacing.gapLg,
                AppTextField(
                  label: widget.reasonRequired
                      ? l10n.hoursReasonRequired
                      : l10n.hoursCorrectReason,
                  controller: _reason,
                  validator: widget.reasonRequired ? Validators.required : null,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(500),
                  ],
                  enabled: !loading,
                  maxLines: 2,
                ),
              ],
            ],
          ),
        ),
        if (preview != null && preview.validate().isEmpty) ...<Widget>[
          AppSpacing.gapLg,
          AppSummaryCard(
            entries: <AppSummaryEntry>[
              AppSummaryEntry(
                label: l10n.declareEstimatedDuration,
                value: context.formatDuration(preview.estimatedMinutes),
              ),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            l10n.declareServerNote,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
        if (_issues.isNotEmpty || _categoryMissing) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: l10n.declareFixErrors),
        ],
        if (state.hasError && !loading) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(state.error!, l10n),
          ),
        ],
      ],
    );
  }
}
