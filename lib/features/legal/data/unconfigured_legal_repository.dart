import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

class UnconfiguredLegalRepository implements LegalRepository {
  const UnconfiguredLegalRepository();

  @override
  Future<PrivacyPolicy> loadPrivacyPolicy() => notConfigured();
}
