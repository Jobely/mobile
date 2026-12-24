import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/team_invitations/domain/invitation_models.dart';
import 'package:jobely/features/team_invitations/domain/invitation_repository.dart';

class ApiInvitationRepository implements InvitationRepository {
  const ApiInvitationRepository(this._api);

  final ApiClient _api;

  @override
  Future<InvitationOverview> loadOverview() async {
    final (int used, int? limit) = await _seats();
    final JsonMap pending = await _api.get(
      '/employees',
      query: const <String, String>{'status': 'pending', 'limit': '100'},
    );
    return InvitationOverview(
      usedSeats: used,
      seatLimit: limit,
      defaultRoleId: 'employee',
      // Seul rôle que l'API accepte de donner par invitation.
      roles: const <InvitableRole>[InvitableRole(id: 'employee', label: '')],
      invitations: <TeamInvitation>[
        for (final JsonMap e
            in (pending['items'] as List<dynamic>).cast<JsonMap>())
          TeamInvitation(
            id: e['id'] as String,
            displayName: '${e['firstName']} ${e['lastName']}',
            email: e['workEmail'] as String? ?? '',
            status: InvitationStatus.pending,
          ),
      ],
    );
  }

  /// La limite reste contrôlée par le serveur si l'appelant ne peut pas la lire.
  Future<(int, int?)> _seats() async {
    try {
      final JsonMap s = await _api.get('/subscription');
      return (s['employees'] as int, s['employeeLimit'] as int?);
    } on AppFailure catch (e) {
      if (e.type != AppFailureType.forbidden) rethrow;
      return (0, null);
    }
  }

  @override
  Future<String?> invite(InvitationDraft draft) async {
    final String email = draft.email.trim().toLowerCase();
    // Reprise après un envoi raté : la fiche existe déjà, ne pas la dupliquer.
    final String employeeId =
        await _findEmployee(email) ??
        (await _api.post('/employees', <String, dynamic>{
              'firstName': draft.firstName,
              'lastName': draft.lastName,
              'workEmail': email,
            }))['id']
            as String;
    final JsonMap invitation = await _api.post(
      '/employees/$employeeId/invitation',
      <String, dynamic>{'delivery': draft.asLink ? 'link' : 'email'},
    );
    return invitation['link'] as String?;
  }

  Future<String?> _findEmployee(String email) async {
    final JsonMap found = await _api.get(
      '/employees',
      query: <String, String>{'search': email, 'limit': '100'},
    );
    for (final JsonMap e in (found['items'] as List<dynamic>).cast<JsonMap>()) {
      if ((e['workEmail'] as String?)?.toLowerCase() == email) {
        return e['id'] as String;
      }
    }
    return null;
  }
}
