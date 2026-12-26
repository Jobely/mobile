import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/domain/personal_data_repository.dart';

class UnconfiguredPersonalDataRepository implements PersonalDataRepository {
  const UnconfiguredPersonalDataRepository();

  @override
  Future<SharedDocument> export(String lang) => notConfigured();

  @override
  Future<OwnDataRequests> loadOwn() => notConfigured();

  @override
  Future<OwnDataRequests> create({
    FileField? field,
    String? value,
    String? message,
  }) => notConfigured();

  @override
  Future<OwnDataRequests> withdraw(String id) => notConfigured();

  @override
  Future<List<TeamDataRequest>> loadTeam({required bool closed}) =>
      notConfigured();

  @override
  Future<int> countToHandle() => notConfigured();

  @override
  Future<void> accept(String id, {String? answer}) => notConfigured();

  @override
  Future<void> refuse(String id, String reason) => notConfigured();
}
