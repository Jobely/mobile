import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/authentication/presentation/pages/activate_account_page.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';
import 'package:jobely/features/support/presentation/pages/contact_page.dart';
import 'package:jobely/features/support/presentation/providers/support_providers.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

/// La politique change entre l'ouverture de l'écran et l'activation.
class _ChangingPolicy extends FakeAuthRepository {
  final List<LegalVersions?> sent = <LegalVersions?>[];

  @override
  Future<InvitationPreview> loadInvitation(String token) async =>
      InvitationPreview(
        companyName: 'Atelier',
        email: 'kossi@demo.test',
        legal: (terms: 't1', privacy: sent.isEmpty ? 'v1' : 'v2'),
      );

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) async {
    sent.add(legal);
    throw const AppFailure(AppFailureType.legalTextChanged);
  }
}

/// L'invité a déjà un compte, protégé par la double authentification.
class _ProtectedAccount extends FakeAuthRepository {
  final List<String?> codes = <String?>[];

  @override
  Future<InvitationPreview> loadInvitation(String token) async =>
      const InvitationPreview(
        companyName: 'Atelier',
        email: 'kossi@demo.test',
        accountExists: true,
      );

  @override
  Future<AppSession> activateAccount({
    required String token,
    required String password,
    LegalVersions? legal,
    String? code,
  }) async {
    codes.add(code);
    throw AppFailure(
      code == null
          ? AppFailureType.mfaCodeRequired
          : AppFailureType.invalidCode,
    );
  }
}

class _Support implements SupportRepository {
  _Support({required this.hasMailApp});

  final bool hasMailApp;
  ContactMessage? message;

  @override
  Future<ContactInfo> loadContactInfo() async =>
      const ContactInfo(email: 'contact@demo.test');

  @override
  Future<bool> openMessage(ContactMessage m) async {
    message = m;
    return hasMailApp;
  }
}

void main() {
  testWidgets('activation : « J\'ai lu » obligatoire, à refaire si la '
      'politique change', (WidgetTester tester) async {
    final _ChangingPolicy repo = _ChangingPolicy();
    await pumpApp(
      tester,
      const ActivateAccountPage(token: 't'),
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    final Finder button = find.text('Activer mon compte');
    Finder field(int i) => find.byType(TextFormField).at(i);
    await tester.enterText(field(1), 'Motdepasse-2026');
    await tester.enterText(field(2), 'Motdepasse-2026');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.sent, isEmpty); // case non cochée : rien n'est envoyé

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.sent, <LegalVersions>[(terms: 't1', privacy: 'v1')]);
    expect(find.textContaining('viennent de changer'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.sent, hasLength(1));

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.sent.last, (terms: 't1', privacy: 'v2'));
    expect(find.text("Conditions d'utilisation"), findsOneWidget);
  });

  testWidgets('activation : le code est demandé si le compte est protégé', (
    WidgetTester tester,
  ) async {
    final _ProtectedAccount repo = _ProtectedAccount();
    await pumpApp(
      tester,
      const ActivateAccountPage(token: 't'),
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    Finder field(int i) => find.byType(TextFormField).at(i);
    await tester.enterText(field(1), 'Motdepasse-2026');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    final Finder button = find.text('Activer mon compte');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Code à 6 chiffres ou code de secours'), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.codes, <String?>[null]); // code vide : rien n'est envoyé

    await tester.enterText(field(2), '123456');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.codes, <String?>[null, '123456']);
    expect(find.textContaining('Code incorrect'), findsOneWidget);
  });

  for (final bool hasMailApp in <bool>[true, false]) {
    testWidgets('contact : jamais « envoyé » (messagerie : $hasMailApp)', (
      WidgetTester tester,
    ) async {
      final _Support repo = _Support(hasMailApp: hasMailApp);
      await pumpApp(
        tester,
        const ContactPage(),
        overrides: [supportRepositoryProvider.overrideWithValue(repo)],
      );
      expect(find.text('contact@demo.test'), findsOneWidget);
      await tester.tap(find.text('Ouvrir ma messagerie'));
      await tester.pumpAndSettle();
      expect(repo.message, isNull); // message vide
      await tester.tap(find.text('Facturation'));
      await tester.enterText(find.byType(TextField), 'Bonjour');
      await tester.tap(find.text('Ouvrir ma messagerie'));
      await tester.pumpAndSettle();
      expect(repo.message?.to, 'contact@demo.test');
      expect(repo.message?.subject, 'Jobely · Facturation');
      expect(
        find.textContaining("Aucune messagerie n'a pu"),
        hasMailApp ? findsNothing : findsOneWidget,
      );
      expect(find.textContaining('envoyé'), findsNothing);
    });
  }
}
