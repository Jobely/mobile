import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';

/// Personnes à qui la cotisation ne s'applique pas ; `null` si l'on renonce.
Future<List<PersonRef>?> showExcludedPeopleSheet(
  BuildContext context,
  List<PersonRef> excluded,
) => showModalBottomSheet<List<PersonRef>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (BuildContext ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * 0.75,
    child: _People(excluded: excluded),
  ),
);

class _People extends ConsumerStatefulWidget {
  const _People({required this.excluded});

  final List<PersonRef> excluded;

  @override
  ConsumerState<_People> createState() => _PeopleState();
}

class _PeopleState extends ConsumerState<_People> {
  late final Map<String, PersonRef> _chosen = <String, PersonRef>{
    for (final PersonRef p in widget.excluded) p.id: p,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.contributionExcluded, style: context.textStyles.titleLarge),
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.contributionExcludedHint),
          AppSpacing.gapMd,
          Expanded(
            child: AppAsyncView<List<MemberPay>>(
              value: ref.watch(membersPayProvider),
              onRetry: () => ref.invalidate(membersPayProvider),
              builder: (BuildContext context, List<MemberPay> members) {
                final Set<String> ids = <String>{
                  for (final MemberPay m in members) m.employeeId,
                };
                final List<PersonRef> people = <PersonRef>[
                  for (final MemberPay m in members)
                    (id: m.employeeId, name: m.name),
                  // Parties depuis : leur exclusion est conservée.
                  for (final PersonRef p in widget.excluded)
                    if (!ids.contains(p.id)) p,
                ];
                return ListView.builder(
                  itemCount: people.length,
                  itemBuilder: (BuildContext _, int i) {
                    final PersonRef p = people[i];
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(p.name),
                      value: _chosen.containsKey(p.id),
                      onChanged: (bool? v) => setState(
                        () => (v ?? false)
                            ? _chosen[p.id] = p
                            : _chosen.remove(p.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          AppSpacing.gapMd,
          AppButton(
            label: l10n.commonConfirm,
            onPressed: () => Navigator.of(context).pop(_chosen.values.toList()),
          ),
          AppSpacing.gapSm,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
