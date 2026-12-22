import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/audit/data/unconfigured_audit_repository.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/domain/audit_repository.dart';

final Provider<AuditRepository> auditRepositoryProvider =
    Provider<AuditRepository>((Ref ref) => const UnconfiguredAuditRepository());

final FutureProvider<List<AuditEntry>> auditEntriesProvider =
    FutureProvider.autoDispose<List<AuditEntry>>(
      (Ref ref) => ref.read(auditRepositoryProvider).loadEntries(),
      retry: noRetry,
    );
