import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/features/team_invitations/presentation/pages/invite_team_page.dart';
import 'package:jobely/features/team_invitations/presentation/providers/invitation_providers.dart';
import 'package:flutter/material.dart';

import '../../helpers/fakes_lot1.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche la capacité et le statut des invitations', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const InviteTeamPage(),
      overrides: [
        invitationRepositoryProvider.overrideWithValue(
          FakeInvitationRepository(),
        ),
      ],
    );

    expect(find.text('3 / 10'), findsOneWidget);
    expect(find.text('Acceptée'), findsOneWidget);
    expect(find.text('Invitation envoyée'), findsOneWidget);
  });

  testWidgets("désactive l'envoi quand la limite de la formule est atteinte", (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      const InviteTeamPage(),
      overrides: [
        invitationRepositoryProvider.overrideWithValue(
          FakeInvitationRepository(usedSeats: 10, seatLimit: 10),
        ),
      ],
    );

    final FilledButton button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, "Envoyer l'invitation"),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('La limite de collaborateurs de votre formule est atteinte.'),
      findsOneWidget,
    );
  });
}
