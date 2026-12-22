import 'package:jobely/features/audit/domain/audit_models.dart';

abstract interface class AuditRepository {
  Future<List<AuditEntry>> loadEntries();
}
