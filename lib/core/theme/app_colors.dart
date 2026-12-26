import 'package:flutter/material.dart';

/// Palette brute issue de la charte graphique Jobely.
/// SEUL fichier autorisé à contenir des valeurs hexadécimales.
abstract final class AppColors {
  // Marque
  static const Color ink = Color(0xFF0B1020);
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF3730A3);
  static const Color primarySoft = Color(0xFFEEF2FF);
  static const Color white = Color(0xFFFFFFFF);

  // Neutres (clair)
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF667085);
  static const Color border = Color(0xFFE4E7EC);
  static const Color borderStrong = Color(0xFFD0D5DD);
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color neutralSoft = Color(0xFFF2F4F7);
  static const Color neutralText = Color(0xFF344054);
  static const Color disabled = Color(0xFF98A2B3);

  // Sémantiques (clair)
  static const Color success = Color(0xFF067647);
  static const Color successSoft = Color(0xFFECFDF3);
  static const Color warning = Color(0xFFB54708);
  static const Color warningSoft = Color(0xFFFFFAEB);
  static const Color error = Color(0xFFB42318);
  static const Color errorSoft = Color(0xFFFEF3F2);

  // Calendrier. Les trois teintes d'absence restent distinctes entre elles, sur
  // fond clair et sombre, pour les daltoniens (vérifié par calcul).
  static const Color absence1 = Color(0xFF0EA5E9);
  static const Color absence2 = Color(0xFFA855F7);
  static const Color absence3 = Color(0xFFDB2777);
  static const Color holiday = Color(0xFF0D9488);
  static const Color darkHoliday = Color(0xFF2DD4BF);

  // Mode sombre (proposition de la charte)
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF151B2E);
  static const Color darkBorder = Color(0xFF2A3350);
  static const Color darkText = Color(0xFFF2F4F7);
  static const Color darkPrimary = Color(0xFF818CF8);
  static const Color darkTextSecondary = Color(0xFF98A2B3);
  static const Color darkBorderStrong = Color(0xFF3A4566);

  // Sémantiques sombres (à valider avec la charte)
  static const Color darkSuccess = Color(0xFF6CE9A6);
  static const Color darkSuccessSoft = Color(0xFF053D2A);
  static const Color darkWarning = Color(0xFFFEC84B);
  static const Color darkWarningSoft = Color(0xFF4A2A05);
  static const Color darkError = Color(0xFFFDA29B);
  static const Color darkErrorSoft = Color(0xFF55160C);
  static const Color darkInfo = Color(0xFFA5B4FC);
  static const Color darkInfoSoft = Color(0xFF232A52);

  // Surfaces sur fond encre (écran de bienvenue)
  static const Color onInkMuted = Color(0xFFC7CCE0);
  static const Color glassFill = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x38FFFFFF);
}
