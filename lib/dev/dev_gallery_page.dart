import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/dev/demo/demo_sessions.dart';
import 'package:jobely/dev/demo/demo_settings.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';

class _Screen {
  const _Screen(this.number, this.label, this.path, {this.prepare});

  final int number;
  final String label;
  final String path;
  final Future<void> Function(WidgetRef ref)? prepare;
}

/// Galerie de développement (mode démo uniquement) : accès direct à tous les
/// écrans, changement de profil et simulation d'erreurs, sans API.
/// Texte volontairement non traduit : outil interne, absent des builds release.
class DevGalleryPage extends ConsumerWidget {
  const DevGalleryPage({super.key});

  static Future<void> _selectPlan(WidgetRef ref) async =>
      ref.read(planSelectionProvider.notifier).selectPlan('business');

  static Future<void> _startPayment(WidgetRef ref) async {
    await _selectPlan(ref);
    final CheckoutQuote quote = await ref
        .read(subscriptionRepositoryProvider)
        .prepareCheckout(planId: 'business', cycle: BillingCycle.monthly);
    unawaited(
      ref
          .read(paymentControllerProvider.notifier)
          .pay(PaymentRequest(quote: quote, method: PaymentMethodType.card)),
    );
  }

  static final List<(String, List<_Screen>)>
  _groups = <(String, List<_Screen>)>[
    (
      'Accès',
      <_Screen>[
        const _Screen(1, 'Bienvenue', AppRoutes.welcomePath),
        const _Screen(2, 'Connexion', AppRoutes.loginPath),
        const _Screen(3, 'Mot de passe oublié', AppRoutes.forgotPasswordPath),
        _Screen(
          4,
          'Vérification du code (123456)',
          AppRoutes.verifyCodePath,
          prepare: (WidgetRef r) async => r
              .read(passwordResetFlowProvider.notifier)
              .start('amina@demo.com'),
        ),
        _Screen(
          5,
          'Nouveau mot de passe',
          AppRoutes.resetPasswordPath,
          prepare: (WidgetRef r) async {
            r.read(passwordResetFlowProvider.notifier)
              ..start('amina@demo.com')
              ..codeVerified('demo-reset-token');
          },
        ),
        const _Screen(
          6,
          'Mot de passe mis à jour',
          AppRoutes.passwordUpdatedPath,
        ),
        const _Screen(
          17,
          'Activation du compte',
          '${AppRoutes.activatePath}?token=demo',
        ),
        const _Screen(
          18,
          'Politique de confidentialité',
          AppRoutes.privacyPath,
        ),
        const _Screen(18, "Conditions d'utilisation", AppRoutes.termsPath),
        const _Screen(29, 'Supprimer son compte', AppRoutes.deleteAccountPath),
        const _Screen(19, "Contacter l'équipe", AppRoutes.contactSalesPath),
      ],
    ),
    (
      'Entreprise et abonnement',
      <_Screen>[
        const _Screen(
          7,
          'Création de l\'entreprise',
          AppRoutes.createCompanyPath,
        ),
        const _Screen(8, 'Formules', AppRoutes.plansPath),
        _Screen(
          10,
          'Essai activé',
          AppRoutes.trialActivatedPath,
          prepare: (WidgetRef r) async =>
              r.read(trialControllerProvider.notifier).start().then((_) {}),
        ),
        _Screen(
          11,
          'Moyen de paiement',
          AppRoutes.paymentMethodPath,
          prepare: _selectPlan,
        ),
        _Screen(
          12,
          'Paiement par carte',
          AppRoutes.cardPaymentPath,
          prepare: _selectPlan,
        ),
        _Screen(
          13,
          'Paiement en cours',
          AppRoutes.paymentProcessingPath,
          prepare: _startPayment,
        ),
        _Screen(
          14,
          'Abonnement activé',
          AppRoutes.paymentProcessingPath,
          prepare: _startPayment,
        ),
        const _Screen(15, 'Paiement échoué', AppRoutes.paymentFailedPath),
        const _Screen(16, "Invitation de l'équipe", AppRoutes.inviteTeamPath),
      ],
    ),
    (
      'Espace collaborateur',
      <_Screen>[
        const _Screen(20, 'Accueil', AppRoutes.homePath),
        const _Screen(21, 'Notifications', AppRoutes.notificationsPath),
        const _Screen(23, 'Mes heures', AppRoutes.hoursPath),
        const _Screen(22, 'Déclarer des heures', AppRoutes.declareHoursPath),
        _Screen(24, 'Contestation', AppRoutes.hoursEntryLocation('e-disputed')),
        const _Screen(26, 'Mes congés', AppRoutes.leavePath),
        const _Screen(25, 'Demander un congé', AppRoutes.requestLeavePath),
        const _Screen(27, 'Ma paie', AppRoutes.payrollPath),
        const _Screen(29, 'Profil', AppRoutes.profilePath),
      ],
    ),
    (
      'Responsable',
      <_Screen>[
        const _Screen(30, 'Mon équipe', AppRoutes.teamPath),
        const _Screen(31, "Congés de l'équipe", AppRoutes.teamLeavePath),
        _Screen(32, 'Fiche collaborateur', AppRoutes.employeeLocation('m1')),
        const _Screen(33, 'Planning', AppRoutes.teamSchedulePath),
        const _Screen(35, 'Jobe, assistant', AppRoutes.assistantPath),
      ],
    ),
    (
      'Administration et paie',
      <_Screen>[
        const _Screen(36, 'Rôles et permissions', AppRoutes.rolesPath),
        const _Screen(37, 'Paie du mois', AppRoutes.payMonthPath),
        const _Screen(38, 'Abonnement', AppRoutes.subscriptionAdminPath),
        const _Screen(39, "Journal d'audit", AppRoutes.auditPath),
        const _Screen(40, 'Accès restreint', AppRoutes.restrictedPath),
        const _Screen(0, 'Réglages', AppRoutes.settingsPath),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    final DemoSettings settings = ref.watch(demoSettingsProvider);
    final DemoSettingsNotifier notifier = ref.read(
      demoSettingsProvider.notifier,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Galerie des écrans (démo)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'Mode démo : données fictives, aucune API. Le bouton DEV ramène ici.',
          ),
          const SizedBox(height: 16),
          Text(
            'Profil : ${session?.displayName ?? '—'}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<NavProfile>(
            showSelectedIcon: false,
            segments: const <ButtonSegment<NavProfile>>[
              ButtonSegment<NavProfile>(
                value: NavProfile.employee,
                label: Text('Collab.'),
              ),
              ButtonSegment<NavProfile>(
                value: NavProfile.manager,
                label: Text('Resp.'),
              ),
              ButtonSegment<NavProfile>(
                value: NavProfile.finance,
                label: Text('Paie'),
              ),
              ButtonSegment<NavProfile>(
                value: NavProfile.admin,
                label: Text('Admin'),
              ),
            ],
            selected: <NavProfile>{session?.navProfile ?? NavProfile.employee},
            onSelectionChanged: (Set<NavProfile> s) => ref
                .read(sessionProvider.notifier)
                .signedIn(DemoSessions.forProfile(s.first)),
          ),
          SwitchListTile(
            title: const Text('Abonnement en défaut de paiement'),
            subtitle: const Text('Redirige l\'admin vers l\'écran 40'),
            value: session?.billingRestricted ?? false,
            onChanged: session == null
                ? null
                : (bool v) => ref
                      .read(sessionProvider.notifier)
                      .signedIn(session.copyWith(billingRestricted: v)),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Simuler une panne réseau (écran 44)'),
            value: settings.failNetwork,
            onChanged: (bool v) =>
                notifier.update((DemoSettings s) => s.copyWith(failNetwork: v)),
          ),
          SwitchListTile(
            title: const Text('Simuler un accès refusé (écran 45)'),
            value: settings.forbidden,
            onChanged: (bool v) =>
                notifier.update((DemoSettings s) => s.copyWith(forbidden: v)),
          ),
          SwitchListTile(
            title: const Text('Listes vides (écrans 41, 42)'),
            value: settings.emptyData,
            onChanged: (bool v) =>
                notifier.update((DemoSettings s) => s.copyWith(emptyData: v)),
          ),
          SwitchListTile(
            title: const Text('Paiement refusé (écran 15)'),
            value: settings.failPayment,
            onChanged: (bool v) =>
                notifier.update((DemoSettings s) => s.copyWith(failPayment: v)),
          ),
          for (final (String title, List<_Screen> screens)
              in _groups) ...<Widget>[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final _Screen s in screens)
              ListTile(
                dense: true,
                leading: Text(s.number == 0 ? '·' : '${s.number}'),
                title: Text(s.label),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await s.prepare?.call(ref);
                  if (context.mounted) context.go(s.path);
                },
              ),
          ],
        ],
      ),
    );
  }
}
