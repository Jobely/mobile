import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

class UnconfiguredInvitationRepository implements InvitationRepository {
  const UnconfiguredInvitationRepository();

  static const AppFailure _failure = AppFailure(AppFailureType.notConfigured);

  @override
  Future<InvitationOverview> loadOverview() =>
      Future<InvitationOverview>.error(_failure);

  @override
  Future<void> invite({required String email, required String roleId}) =>
      Future<void>.error(_failure);
}
