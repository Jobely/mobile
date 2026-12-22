import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/team_invitations/data/unconfigured_invitation_repository.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

/// À surcharger avec l'implémentation réelle (API).
final Provider<InvitationRepository> invitationRepositoryProvider =
    Provider<InvitationRepository>(
      (Ref ref) => const UnconfiguredInvitationRepository(),
    );

final FutureProvider<InvitationOverview> invitationOverviewProvider =
    FutureProvider.autoDispose<InvitationOverview>(
      (Ref ref) => ref.read(invitationRepositoryProvider).loadOverview(),
      retry: noRetry,
    );

class SendInvitationController extends AsyncActionNotifier {
  Future<bool> submit({required String email, required String roleId}) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(invitationRepositoryProvider)
          .invite(email: email.trim(), roleId: roleId);
      return true;
    });
    if (ok ?? false) ref.invalidate(invitationOverviewProvider);
    return ok ?? false;
  }
}

final AsyncNotifierProvider<SendInvitationController, void>
sendInvitationControllerProvider =
    AsyncNotifierProvider.autoDispose<SendInvitationController, void>(
      SendInvitationController.new,
    );
