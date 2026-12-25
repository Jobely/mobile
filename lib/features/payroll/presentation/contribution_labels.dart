import 'package:flutter/widgets.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';

/// Une cotisation ne porte pas sur le bénévolat : il n'y a aucun montant.
const List<CompensationType> contributionTypes = <CompensationType>[
  CompensationType.monthly,
  CompensationType.hourly,
  CompensationType.daily,
  CompensationType.mission,
  CompensationType.fixed,
  CompensationType.stipend,
];

extension ContributionVersionLabels on ContributionVersion {
  /// « Collaborateur : 4 % », « Entreprise : 17,5 % ».
  List<String> shares(BuildContext context, String currency) {
    final l10n = context.l10n;
    String value(String v) => mode == ContributionMode.percent
        ? l10n.contributionPercent(context.formatDecimal(double.parse(v)))
        : context.formatMoney(
            Money.typed(v, currency, AppFormatters.decimalDigits(currency)),
          );
    return <String>[
      if (employee != null) l10n.contributionEmployee(value(employee!)),
      if (employer != null) l10n.contributionEmployer(value(employer!)),
    ];
  }

  /// Sur quoi, jusqu'à combien, et pour qui.
  List<String> scope(BuildContext context) {
    final l10n = context.l10n;
    return <String>[
      l10n.contributionOn(
        <String>[
          for (final CompensationType t in types) t.label(l10n),
          if (includeBonuses) l10n.contributionBonuses,
        ].join(', '),
      ),
      if (ceiling != null)
        l10n.contributionCeilingOf(context.formatMoney(ceiling!)),
      if (excluded.isNotEmpty)
        l10n.contributionExcept(
          excluded.map((PersonRef p) => p.name).join(', '),
        ),
    ];
  }
}
