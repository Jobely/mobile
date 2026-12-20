/// Chemins et noms de routes centralisés.
abstract final class AppRoutes {
  static const String welcomePath = '/welcome';
  static const String welcomeName = 'welcome';

  static const String loginPath = '/login';
  static const String loginName = 'login';

  static const String forgotPasswordPath = '/forgot-password';
  static const String forgotPasswordName = 'forgotPassword';

  static const String verifyCodePath = '/forgot-password/verify';
  static const String verifyCodeName = 'verifyCode';

  static const String resetPasswordPath = '/forgot-password/reset';
  static const String resetPasswordName = 'resetPassword';

  static const String passwordUpdatedPath = '/forgot-password/done';
  static const String passwordUpdatedName = 'passwordUpdated';

  static const String createCompanyPath = '/company/create';
  static const String createCompanyName = 'createCompany';

  static const String homePath = '/home';
  static const String homeName = 'home';
}
