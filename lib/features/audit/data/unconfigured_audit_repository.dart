import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/domain/audit_repository.dart';

class UnconfiguredAuditRepository implements AuditRepository {
  const UnconfiguredAuditRepository();

  @override
  Future<AuditPageData> load({AuditCategory? category, String? cursor}) =>
      notConfigured();
}
