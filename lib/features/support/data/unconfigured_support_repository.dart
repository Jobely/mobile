import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';

class UnconfiguredSupportRepository implements SupportRepository {
  const UnconfiguredSupportRepository();

  @override
  Future<ContactInfo> loadContactInfo() => notConfigured();

  @override
  Future<bool> openMessage(ContactMessage message) => notConfigured();
}
