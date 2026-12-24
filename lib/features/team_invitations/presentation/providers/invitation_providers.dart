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
  /// `null` en cas d'échec ; `link` est renseigné pour un lien à partager.
  Future<({String? link})?> submit(InvitationDraft draft) async {
    final ({String? link})? result = await run<({String? link})>(
      () async =>
          (link: await ref.read(invitationRepositoryProvider).invite(draft)),
    );
    if (result != null) ref.invalidate(invitationOverviewProvider);
    return result;
  }
}

final AsyncNotifierProvider<SendInvitationController, void>
sendInvitationControllerProvider =
    AsyncNotifierProvider.autoDispose<SendInvitationController, void>(
      SendInvitationController.new,
    );
