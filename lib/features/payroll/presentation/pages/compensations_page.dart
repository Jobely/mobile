import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tab_page.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';

/// Comment chacun est rémunéré, sans aucun montant.
class CompensationsPage extends ConsumerWidget {
  const CompensationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<List<MemberPay>>(
      value: ref.watch(membersPayProvider),
      onRetry: () => ref.invalidate(membersPayProvider),
      builder: (BuildContext _, List<MemberPay> members) {
        final List<MemberPay> undefined = <MemberPay>[
          for (final MemberPay m in members)
            if (m.types.isEmpty) m,
        ];
        final List<MemberPay> defined = <MemberPay>[
          for (final MemberPay m in members)
            if (m.types.isNotEmpty) m,
        ];
        return AppTabPage(
          title: l10n.compensationsTitle,
          onRefresh: () => ref.refresh(membersPayProvider.future),
          children: <Widget>[
            if (defined.isNotEmpty) ...<Widget>[
              _Members(members: defined),
              AppSpacing.gapXl,
            ],
            if (undefined.isNotEmpty) ...<Widget>[
              AppSectionHeader(title: l10n.compensationsUndefined),
              AppFootnote.hint(l10n.compensationsUndefinedHint),
              AppSpacing.gapMd,
              _Members(members: undefined),
              AppSpacing.gapXl,
            ],
            AppFootnote(l10n.compensationsNote),
          ],
        );
      },
    );
  }
}

class _Members extends StatelessWidget {
  const _Members({required this.members});

  final List<MemberPay> members;

  @override
  Widget build(BuildContext context) => AppListCard(
    children: <Widget>[
      for (final MemberPay m in members)
        AppListRow(
          title: m.name,
          subtitle: m.types.isEmpty
              ? m.jobTitle
              : <String>[
                  for (final CompensationType t in m.types)
                    t.label(context.l10n),
                ].join(' · '),
          leading: AppAvatar(name: m.name, size: AppDimensions.avatarSm),
          showChevron: true,
          onTap: () =>
              context.push(AppRoutes.memberCompensationLocation(m.employeeId)),
        ),
    ],
  );
}
