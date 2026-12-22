/// Pays proposé à la création d'entreprise, avec ses fuseaux horaires.
class CountryOption {
  const CountryOption({
    required this.code,
    required this.name,
    required this.timeZones,
  });

  final String code;
  final String name;
  final List<String> timeZones;
}

/// Tranche d'effectif (max `null` = sans borne haute).
class HeadcountRange {
  const HeadcountRange({required this.id, required this.min, this.max});

  final String id;
  final int min;
  final int? max;
}

/// Options de configuration fournies par le backend.
class CompanySetupOptions {
  const CompanySetupOptions({
    required this.countries,
    required this.headcountRanges,
    this.defaultCountryCode,
  });

  final List<CountryOption> countries;
  final List<HeadcountRange> headcountRanges;
  final String? defaultCountryCode;
}

class CompanyDraft {
  const CompanyDraft({
    required this.name,
    required this.countryCode,
    required this.timeZone,
    required this.headcountRangeId,
  });

  final String name;
  final String countryCode;
  final String timeZone;
  final String headcountRangeId;
}
