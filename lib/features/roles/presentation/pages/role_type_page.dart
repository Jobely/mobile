import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/pages/roles_page.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';

/// Créer une responsabilité, changer la sienne, en désactiver une.
class RoleTypePage extends ConsumerWidget {
  const RoleTypePage({required this.typeId, super.key});

  /// [AppRoutes.newRoleType] pour une création.
  final String typeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<List<RoleType>>(
        value: ref.watch(rolesProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(rolesProvider),
        builder: (BuildContext _, List<RoleType> types) => _TypeForm(
          key: ValueKey<String>(typeId),
          type: types.where((RoleType t) => t.id == typeId).firstOrNull,
        ),
      );
}

class _TypeForm extends ConsumerStatefulWidget {
  const _TypeForm({required this.type, super.key});

  final RoleType? type;

  @override
  ConsumerState<_TypeForm> createState() => _TypeFormState();
}

class _TypeFormState extends ConsumerState<_TypeForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.type?.name,
  );
  late Set<RoleRight> _rights = widget.type?.rights ?? const <RoleRight>{};
  bool _missingRight = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _leave() => context.popOrGo(AppRoutes.rolesPath);

  void _toggle(RoleRight right, bool on) => setState(() {
    _missingRight = false;
    _rights = <RoleRight>{
      for (final RoleRight r in RoleRight.values)
        if (r == right ? on : _rights.contains(r)) r,
      // Inviter quelqu'un, c'est aussi voir sa fiche.
      if (on && right == RoleRight.invite) RoleRight.employees,
    };
    if (!on && right == RoleRight.employees) _rights.remove(RoleRight.invite);
  });

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final bool named = _formKey.currentState?.validate() ?? false;
    setState(() => _missingRight = _rights.isEmpty);
    if (!named || _missingRight) return;
    final bool ok = await ref
        .read(rolesControllerProvider.notifier)
        .saveType(widget.type, name: _name.text.trim(), rights: _rights);
    if (ok && mounted) _leave();
  }

  Future<void> _setActive(RoleType type, {required bool active}) async {
    final l10n = context.l10n;
    if (!active) {
      final List<String> names = <String>[
        for (final RoleHolder h in type.holders) h.name,
      ];
      final bool sure = await AppDialog.confirm(
        context,
        title: l10n.roleDisableTitle(type.name),
        message: names.isEmpty
            ? l10n.roleDisableNobody
            : l10n.roleDisableHolders(shortNames(l10n, names)),
        confirmLabel: l10n.roleDisable,
        isDestructive: true,
      );
      if (!sure || !mounted) return;
    }
    await ref
        .read(rolesControllerProvider.notifier)
        .setTypeActive(type, active: active);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final RoleType? type = widget.type;
    final bool editable = !(type?.builtIn ?? false);
    final AsyncValue<void> action = ref.watch(rolesControllerProvider);
    return AppFormPage(
      onBack: _leave,
      title: type?.name ?? l10n.roleTypeAdd,
      subtitle: editable ? null : type!.hint(l10n),
      bottom: editable
          ? AppButton(
              label: l10n.commonSave,
              isLoading: action.isLoading,
              onPressed: _save,
            )
          : null,
      children: <Widget>[
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapLg,
        ],
        if (!(type?.active ?? true)) ...<Widget>[
          AppBanner(tone: AppTone.warning, message: l10n.roleDisabledHint),
          AppSpacing.gapLg,
        ],
        if (editable) ...<Widget>[
          Form(
            key: _formKey,
            child: AppTextField(
              label: l10n.roleTypeNameLabel,
              controller: _name,
              enabled: !action.isLoading,
              validator: Validators.required,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(60),
              ],
            ),
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.roleTypeRights),
          AppListCard(
            children: <Widget>[
              for (final RoleRight r in RoleRight.values)
                AppToggleRow(
                  label: r.label(l10n),
                  hint: r.hint(l10n),
                  value: _rights.contains(r),
                  onChanged: action.isLoading
                      ? null
                      : (bool on) => _toggle(r, on),
                ),
            ],
          ),
          if (_missingRight) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(
              tone: AppTone.error,
              message: l10n.roleTypeRightsRequired,
            ),
          ],
          AppSpacing.gapMd,
          AppFootnote.hint(l10n.roleTypeNoPay),
        ],
        if (type != null) ...<Widget>[
          if (editable) AppSpacing.gapXl,
          AppSectionHeader(title: l10n.roleHolders),
          if (type.holders.isEmpty)
            AppFootnote.hint(l10n.rolesNobody)
          else
            AppListCard(
              children: <Widget>[
                for (final RoleHolder h in type.holders) HolderRow(holder: h),
              ],
            ),
          AppSpacing.gapXl,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: type.active ? l10n.roleDisable : l10n.roleEnable,
            icon: type.active
                ? Icons.block_rounded
                : Icons.settings_backup_restore_rounded,
            onPressed: action.isLoading
                ? null
                : () => _setActive(type, active: !type.active),
          ),
        ],
      ],
    );
  }
}
