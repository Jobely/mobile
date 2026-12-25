import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';

/// Ouvre ce que le serveur attend après [result].
void openSignInStep(BuildContext context, SignInResult result) {
  switch (result) {
    case SignedIn():
      context.go(AppRoutes.homePath);
    case SecondFactorRequired():
      context.push(AppRoutes.loginCodePath);
    case CompanyChoiceRequired():
      context.push(AppRoutes.loginCompanyPath);
  }
}
