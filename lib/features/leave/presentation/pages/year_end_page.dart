import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_dropdown.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/core/widgets/app_year_picker.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/leave/presentation/providers/leave_providers.dart';

/// Soldes au 31 décembre. Tout est reporté d'office : retirer des jours est une
/// décision de l'entreprise, personne par personne.
class YearEndPage extends ConsumerStatefulWidget {
  const YearEndPage({super.key});

  @override
  ConsumerState<YearEndPage> createState() => _YearEndPageState();
}

class _YearEndPageState extends ConsumerState<YearEndPage> {
  static const double _maxDays = 999;

  final TextEditingController _keep = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  int _year = DateTime.now().year - 1;
  String? _typeId;

  /// Maximum appliqué à l'affichage ; `null` : aucun calcul demandé.
  double? _keepDays;
  final Set<String> _spared = <String>{};

  double? get _typedKeep =>
      parseDays(_keep.text, max: _maxDays, allowZero: true);

  @override
  void dispose() {
    _keep.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _reset() {
    _keepDays = null;
    _keep.clear();
    _spared.clear();
  }

  Future<void> _apply(String typeId, List<YearEndMember> chosen) async {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final double total = chosen.fold(0, (double s, YearEndMember m) {
      return s + m.excess;
    });
    final bool ok = await AppDialog.confirm(
      context,
      title: l10n.yearEndConfirmTitle(context.formatDays(total)),
      message: l10n.yearEndConfirmMessage(chosen.length),
      confirmLabel: l10n.yearEndConfirmAction,
      isDestructive: true,
    );
    if (!ok) return;
    final bool done = await ref
        .read(leaveSetupControllerProvider.notifier)
        .limitCarryOver(
          CarryOverLimit(
            year: _year,
            typeId: typeId,
            keepDays: _keepDays!,
            employeeIds: <String>[for (final YearEndMember m in chosen) m.id],
            reason: _reason.text.trim(),
          ),
        );
    if (done && mounted) {
      setState(() {
        _reset();
        _reason.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final YearEndQuery query = (year: _year, keepDays: _keepDays);
    final AsyncValue<void> action = ref.watch(leaveSetupControllerProvider);
    return AppAsyncView<List<YearEndType>>(
      value: ref.watch(yearEndProvider(query)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(yearEndProvider(query)),
      builder: (BuildContext context, List<YearEndType> types) {
        final YearEndType? type =
            types.where((YearEndType t) => t.id == _typeId).firstOrNull ??
            types.firstOrNull;
        final List<YearEndMember> over = <YearEndMember>[
          for (final YearEndMember m in type?.members ?? <YearEndMember>[])
            if (m.excess > 0) m,
        ];
        final List<YearEndMember> chosen = <YearEndMember>[
          for (final YearEndMember m in over)
            if (!_spared.contains(m.id)) m,
        ];
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.leaveSettingsPath),
          title: l10n.yearEndTitle,
          subtitle: l10n.yearEndIntro,
          bottom: over.isEmpty
              ? null
              : AppButton(
                  variant: AppButtonVariant.destructive,
                  label: l10n.yearEndConfirmAction,
                  isLoading: action.isLoading,
                  // Maximum modifié depuis le calcul : à recalculer d'abord.
                  onPressed:
                      chosen.isEmpty ||
                          _reason.text.trim().isEmpty ||
                          _typedKeep != _keepDays
                      ? null
                      : () => _apply(type!.id, chosen),
                ),
          children: <Widget>[
            AppYearPicker(
              year: _year,
              last: DateTime.now().year,
              onChanged: (int y) => setState(() {
                _year = y;
                _reset();
              }),
            ),
            AppSpacing.gapLg,
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
              AppSpacing.gapMd,
            ],
            if (type == null)
              AppBanner(message: l10n.leaveNoBalance)
            else ...<Widget>[
              if (types.length > 1) ...<Widget>[
                AppDropdown<String>(
                  label: l10n.leaveType,
                  value: type.id,
                  items: <AppDropdownItem<String>>[
                    for (final YearEndType t in types)
                      AppDropdownItem<String>(value: t.id, label: t.name),
                  ],
                  onChanged: (String? id) => setState(() {
                    _typeId = id;
                    _spared.clear();
                  }),
                ),
                AppSpacing.gapLg,
              ],
              if (!type.ended) ...<Widget>[
                AppBanner(message: l10n.yearEndNotEnded),
                AppSpacing.gapLg,
              ],
              if (over.isEmpty) ...<Widget>[
                AppSectionHeader(title: l10n.yearEndBalances(_year)),
                if (type.members.isEmpty)
                  AppBanner(message: l10n.membersEmpty)
                else
                  AppListCard(
                    children: <Widget>[
                      for (final YearEndMember m in type.members)
                        AppListRow(
                          title: m.name,
                          trailing: Text(
                            context.formatDays(m.days),
                            style: context.textStyles.titleSmall,
                          ),
                        ),
                    ],
                  ),
                if (_keepDays != null) ...<Widget>[
                  AppSpacing.gapMd,
                  AppBanner(message: l10n.yearEndNobody),
                ],
              ] else ...<Widget>[
                AppSectionHeader(title: l10n.yearEndRemoved),
                AppListCard(
                  children: <Widget>[
                    for (final YearEndMember m in over)
                      AppToggleRow(
                        label: m.name,
                        hint: l10n.yearEndLine(
                          context.formatDays(m.days),
                          context.formatDays(-m.excess),
                        ),
                        value: !_spared.contains(m.id),
                        onChanged: (bool on) => setState(
                          () => on ? _spared.remove(m.id) : _spared.add(m.id),
                        ),
                      ),
                  ],
                ),
                AppSpacing.gapSm,
                AppFootnote(l10n.yearEndSpareHint),
                AppSpacing.gapLg,
                AppTextField(
                  label: l10n.leaveCommentForOther,
                  controller: _reason,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                ),
              ],
              if (type.ended) ...<Widget>[
                AppSpacing.gapXl,
                AppSectionHeader(title: l10n.yearEndLimitTitle),
                AppTextField(
                  label: l10n.yearEndKeep,
                  controller: _keep,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                AppSpacing.gapSm,
                AppFootnote(l10n.yearEndLegalHint),
                AppSpacing.gapMd,
                AppButton(
                  variant: AppButtonVariant.secondary,
                  label: l10n.yearEndCompute,
                  onPressed: _typedKeep == null
                      ? null
                      : () => setState(() {
                          _keepDays = _typedKeep;
                          _spared.clear();
                        }),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}
