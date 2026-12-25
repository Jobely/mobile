import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';

/// Choix de plusieurs personnes ; `null` si l'on renonce.
Future<List<PersonRef>?> showPeopleSheet(
  BuildContext context, {
  required String title,
  required String hint,
  required List<PersonRef> chosen,
  required FutureProvider<List<PersonRef>> people,
}) => showModalBottomSheet<List<PersonRef>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (BuildContext ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * 0.75,
    child: _People(title: title, hint: hint, chosen: chosen, people: people),
  ),
);

class _People extends ConsumerStatefulWidget {
  const _People({
    required this.title,
    required this.hint,
    required this.chosen,
    required this.people,
  });

  final String title;
  final String hint;
  final List<PersonRef> chosen;
  final FutureProvider<List<PersonRef>> people;

  @override
  ConsumerState<_People> createState() => _PeopleState();
}

class _PeopleState extends ConsumerState<_People> {
  late final Map<String, PersonRef> _chosen = <String, PersonRef>{
    for (final PersonRef p in widget.chosen) p.id: p,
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
          Text(widget.title, style: context.textStyles.titleLarge),
          AppSpacing.gapSm,
          AppFootnote.hint(widget.hint),
          AppSpacing.gapMd,
          Expanded(
            child: AppAsyncView<List<PersonRef>>(
              value: ref.watch(widget.people),
              onRetry: () => ref.invalidate(widget.people),
              builder: (BuildContext context, List<PersonRef> present) {
                final Set<String> ids = <String>{
                  for (final PersonRef p in present) p.id,
                };
                final List<PersonRef> people = <PersonRef>[
                  ...present,
                  // Parties depuis : leur choix est conservé.
                  for (final PersonRef p in widget.chosen)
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
