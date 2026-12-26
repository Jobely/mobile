import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/account_deletion/domain/account_deletion.dart';

class UnconfiguredAccountDeletionRepository
    implements AccountDeletionRepository {
  const UnconfiguredAccountDeletionRepository();

  @override
  Future<AccountDeletion> load() => notConfigured();

  @override
  Future<DateTime?> request() => notConfigured();

  @override
  Future<void> cancel() => notConfigured();
}
