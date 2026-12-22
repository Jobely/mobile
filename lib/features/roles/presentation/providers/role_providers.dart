import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/roles/data/unconfigured_role_repository.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';

final Provider<RoleRepository> roleRepositoryProvider =
    Provider<RoleRepository>((Ref ref) => const UnconfiguredRoleRepository());

final FutureProvider<List<RoleSummary>> rolesProvider =
    FutureProvider.autoDispose<List<RoleSummary>>(
      (Ref ref) => ref.read(roleRepositoryProvider).loadRoles(),
      retry: noRetry,
    );

class SelectedRole extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;
}

final NotifierProvider<SelectedRole, String?> selectedRoleProvider =
    NotifierProvider.autoDispose<SelectedRole, String?>(SelectedRole.new);

final FutureProviderFamily<RoleDetails, String> roleDetailsProvider =
    FutureProvider.autoDispose.family<RoleDetails, String>(
      (Ref ref, String roleId) =>
          ref.read(roleRepositoryProvider).loadRole(roleId),
      retry: noRetry,
    );

class PermissionToggleController extends AsyncActionNotifier {
  Future<bool> set({
    required String roleId,
    required String key,
    required bool granted,
  }) async {
    final bool? ok = await run<bool>(() async {
      await ref
          .read(roleRepositoryProvider)
          .setPermission(roleId: roleId, permissionKey: key, granted: granted);
      return true;
    });
    ref.invalidate(roleDetailsProvider(roleId));
    return ok ?? false;
  }
}

final AsyncNotifierProvider<PermissionToggleController, void>
permissionToggleControllerProvider =
    AsyncNotifierProvider.autoDispose<PermissionToggleController, void>(
      PermissionToggleController.new,
    );
