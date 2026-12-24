import 'dart:ui';

import 'package:jobely/features/legal/domain/legal_models.dart';

abstract interface class LegalRepository {
  Future<PrivacyPolicy> loadPrivacyPolicy(Locale locale);
}
