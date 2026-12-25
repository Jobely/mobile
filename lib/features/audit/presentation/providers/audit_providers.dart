import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/audit/data/unconfigured_audit_repository.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/domain/audit_repository.dart';

final Provider<AuditRepository> auditRepositoryProvider =
    Provider<AuditRepository>((Ref ref) => const UnconfiguredAuditRepository());

/// Rubrique affichée ; `null` : toutes.
class AuditFilter extends Notifier<AuditCategory?> {
  @override
  AuditCategory? build() => null;

  void set(AuditCategory? value) => state = value;
}

final NotifierProvider<AuditFilter, AuditCategory?> auditFilterProvider =
    NotifierProvider.autoDispose<AuditFilter, AuditCategory?>(AuditFilter.new);

class AuditController extends AsyncNotifier<AuditPageData> {
  bool _loadingMore = false;

  @override
  Future<AuditPageData> build() {
    _loadingMore = false;
    return ref
        .read(auditRepositoryProvider)
        .load(category: ref.watch(auditFilterProvider));
  }

  Future<void> loadMore() async {
    final String? cursor = state.value?.nextCursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final AuditPageData next = await ref
          .read(auditRepositoryProvider)
          .load(category: ref.read(auditFilterProvider), cursor: cursor);
      final AuditPageData? now = ref.mounted ? state.value : null;
      // Rubrique changée entre-temps : cette suite n'est plus la sienne.
      if (now == null || now.nextCursor != cursor) return;
      state = AsyncData<AuditPageData>(
        AuditPageData(
          items: <AuditEntry>[...now.items, ...next.items],
          nextCursor: next.nextCursor,
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }
}

final AsyncNotifierProvider<AuditController, AuditPageData> auditProvider =
    AsyncNotifierProvider.autoDispose<AuditController, AuditPageData>(
      AuditController.new,
      retry: noRetry,
    );
