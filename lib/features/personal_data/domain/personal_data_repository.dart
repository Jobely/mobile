import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';

abstract interface class PersonalDataRepository {
  /// Toutes ses données dans un PDF ; le serveur n'en garde pas de copie.
  Future<SharedDocument> export(String lang);

  Future<OwnDataRequests> loadOwn();

  /// [field] à `null` : demande libre, [message] obligatoire.
  Future<OwnDataRequests> create({
    FileField? field,
    String? value,
    String? message,
  });

  Future<OwnDataRequests> withdraw(String id);

  Future<List<TeamDataRequest>> loadTeam({required bool closed});

  /// Demandes que l'on peut traiter soi-même.
  Future<int> countToHandle();

  /// Une demande sur une information corrige aussitôt la fiche.
  Future<void> accept(String id, {String? answer});

  Future<void> refuse(String id, String reason);
}
