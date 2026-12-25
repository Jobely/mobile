import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/roles/data/unconfigured_role_repository.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

final Provider<RoleRepository> roleRepositoryProvider =
    Provider<RoleRepository>((Ref ref) => const UnconfiguredRoleRepository());

final FutureProvider<RoleHolders> rolesProvider =
    FutureProvider.autoDispose<RoleHolders>(
      (Ref ref) => ref.read(roleRepositoryProvider).loadRoles(),
      retry: noRetry,
    );

class SetRolesController extends AsyncActionNotifier {
  Future<bool> save(String employeeId, Set<AssignableRole> roles) async {
    final RoleHolders? saved = await run<RoleHolders>(
      () => ref.read(roleRepositoryProvider).setRoles(employeeId, roles),
    );
    if (saved == null) return false;
    ref.invalidate(rolesProvider);
    return true;
  }
}

final AsyncNotifierProvider<SetRolesController, void>
setRolesControllerProvider =
    AsyncNotifierProvider.autoDispose<SetRolesController, void>(
      SetRolesController.new,
    );
