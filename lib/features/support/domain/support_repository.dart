import 'package:jobely/features/support/domain/support_models.dart';

abstract interface class SupportRepository {
  Future<ContactInfo> loadContactInfo();

  Future<void> sendMessage(ContactMessage message);
}
