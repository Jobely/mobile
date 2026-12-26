import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/personal_data/data/unconfigured_personal_data_repository.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/domain/personal_data_repository.dart';
import 'package:jobely/features/profile/presentation/providers/profile_providers.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

final Provider<PersonalDataRepository> personalDataRepositoryProvider =
    Provider<PersonalDataRepository>(
      (Ref ref) => const UnconfiguredPersonalDataRepository(),
    );

final FutureProvider<OwnDataRequests> ownDataRequestsProvider =
    FutureProvider.autoDispose<OwnDataRequests>(
      (Ref ref) => ref.read(personalDataRepositoryProvider).loadOwn(),
      retry: noRetry,
    );

/// Paramètre : `true` pour les demandes déjà traitées.
final FutureProviderFamily<List<TeamDataRequest>, bool>
teamDataRequestsProvider = FutureProvider.autoDispose
    .family<List<TeamDataRequest>, bool>(
      (Ref ref, bool closed) =>
          ref.read(personalDataRepositoryProvider).loadTeam(closed: closed),
      retry: noRetry,
    );

final FutureProvider<int> dataRequestTodoProvider =
    FutureProvider.autoDispose<int>(
      (Ref ref) => ref.read(personalDataRepositoryProvider).countToHandle(),
      retry: noRetry,
    );

class DataRequestController extends AsyncActionNotifier {
  PersonalDataRepository get _repository =>
      ref.read(personalDataRepositoryProvider);

  Future<bool> create({FileField? field, String? value, String? message}) =>
      _own(
        () => _repository.create(field: field, value: value, message: message),
      );

  Future<bool> withdraw(String id) => _own(() => _repository.withdraw(id));

  Future<bool> accept(TeamDataRequest r, {String? answer}) =>
      _decide(r, () => _repository.accept(r.request.id, answer: answer));

  Future<bool> refuse(TeamDataRequest r, String reason) =>
      _decide(r, () => _repository.refuse(r.request.id, reason));

  /// Relues même après un échec : la demande a pu être traitée entre-temps.
  Future<bool> _own(Future<OwnDataRequests> Function() action) async {
    final OwnDataRequests? done = await run(action);
    if (!ref.mounted) return done != null;
    ref
      ..invalidate(ownDataRequestsProvider)
      ..invalidate(teamDataRequestsProvider)
      ..invalidate(dataRequestTodoProvider);
    return done != null;
  }

  Future<bool> _decide(
    TeamDataRequest r,
    Future<void> Function() action,
  ) async {
    final bool? ok = await run<bool>(() async {
      await action();
      return true;
    });
    if (!ref.mounted) return ok ?? false;
    ref
      ..invalidate(teamDataRequestsProvider)
      ..invalidate(dataRequestTodoProvider);
    if (ok ?? false) {
      ref
        ..invalidate(employeeFileProvider(r.employeeId))
        ..invalidate(membersProvider);
      if (r.own) {
        ref
          ..invalidate(ownDataRequestsProvider)
          ..invalidate(profileProvider);
      }
    }
    return ok ?? false;
  }
}

final AsyncNotifierProvider<DataRequestController, void>
dataRequestControllerProvider =
    AsyncNotifierProvider.autoDispose<DataRequestController, void>(
      DataRequestController.new,
    );
