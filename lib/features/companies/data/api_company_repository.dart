import 'dart:ui';

import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/authentication/data/api_auth_repository.dart';
import 'package:jobely/features/companies/domain/company_repository.dart';
import 'package:jobely/features/companies/domain/company_setup.dart';
import 'package:jobely/features/session/domain/app_session.dart';

class ApiCompanyRepository implements CompanyRepository {
  const ApiCompanyRepository(this._api);

  final ApiClient _api;

  @override
  Future<CompanySetupOptions> loadSetupOptions() async {
    final Locale locale = PlatformDispatcher.instance.locale;
    final JsonMap json = await _api.public(
      'GET',
      '/reference/countries',
      query: <String, String>{
        'lang': locale.languageCode == 'en' ? 'en' : 'fr',
      },
    );
    return CompanySetupOptions(
      defaultCountryCode: locale.countryCode,
      headcountRanges: const <HeadcountRange>[],
      countries: <CountryOption>[
        for (final JsonMap c
            in (json['items'] as List<dynamic>).cast<JsonMap>())
          CountryOption(
            code: c['code'] as String,
            name: c['name'] as String,
            currency: c['currency'] as String,
            timeZones: (c['timeZones'] as List<dynamic>).cast<String>(),
          ),
      ],
    );
  }

  @override
  Future<AppSession> createCompany(CompanyDraft draft) async {
    await _api.openSession(
      await _api.public(
        'POST',
        '/auth/register-company',
        body: <String, dynamic>{
          'legalName': draft.name,
          'displayName': draft.name,
          'countryCode': draft.countryCode,
          'currency': draft.currency,
          'timezone': draft.timeZone,
          'ownerFirstName': draft.owner.firstName,
          'ownerLastName': draft.owner.lastName,
          'email': draft.owner.email,
          'password': draft.owner.password,
        },
      ),
    );
    return loadNewSession(_api);
  }
}
