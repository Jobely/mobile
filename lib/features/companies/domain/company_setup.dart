import 'package:jobely/features/legal/domain/legal_models.dart';

/// Pays proposé à la création d'entreprise, avec ses fuseaux horaires.
class CountryOption {
  const CountryOption({
    required this.code,
    required this.name,
    required this.currency,
    required this.timeZones,
  });

  final String code;
  final String name;

  /// Devise par défaut de l'entreprise (ISO 4217).
  final String currency;
  final List<String> timeZones;
}

/// Tranche d'effectif (max `null` = sans borne haute).
class HeadcountRange {
  const HeadcountRange({required this.id, required this.min, this.max});

  final String id;
  final int min;
  final int? max;
}

/// Options de configuration fournies par le backend. Aucun pays n'est proposé
/// d'office : la région du téléphone est souvent fausse, et le pays fixe la devise.
class CompanySetupOptions {
  const CompanySetupOptions({
    required this.countries,
    required this.headcountRanges,
    this.legal,
  });

  final List<CountryOption> countries;

  /// Vide : la question n'est pas posée.
  final List<HeadcountRange> headcountRanges;

  /// Textes en vigueur, à accepter en créant l'entreprise.
  final LegalVersions? legal;
}

class CompanyDraft {
  const CompanyDraft({
    required this.name,
    required this.countryCode,
    required this.currency,
    required this.timeZone,
    required this.owner,
    this.headcountRangeId,
    this.legal,
  });

  final String name;
  final String countryCode;
  final String currency;
  final String timeZone;
  final OwnerDraft owner;
  final String? headcountRangeId;
  final LegalVersions? legal;
}

/// Compte du propriétaire, créé en même temps que l'entreprise.
class OwnerDraft {
  const OwnerDraft({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;

  @override
  String toString() => 'OwnerDraft(***)';
}
