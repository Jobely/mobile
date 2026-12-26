import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_toggle_row.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/presentation/providers/attendance_providers.dart';

/// Catégories de travail de l'entreprise, gérées par le propriétaire et les RH.
class WorkCategoriesPage extends ConsumerWidget {
  const WorkCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<List<WorkCategory>>(
      value: ref.watch(allWorkCategoriesProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(allWorkCategoriesProvider),
      builder: (BuildContext context, List<WorkCategory> all) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.teamPath),
        title: l10n.workCategoriesTitle,
        subtitle: l10n.workCategoriesIntro,
        children: <Widget>[
          AppListCard(
            children: <Widget>[
              for (final WorkCategory c in all)
                AppListRow(
                  title: c.name,
                  trailing: c.isActive
                      ? null
                      : AppBadge(label: l10n.workCategoryInactive),
                  showChevron: true,
                  onTap: () =>
                      context.push(AppRoutes.workCategoryLocation(c.id)),
                ),
            ],
          ),
          AppSpacing.gapMd,
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.workCategoryAdd,
            icon: Icons.add_rounded,
            onPressed: () => context.push(
              AppRoutes.workCategoryLocation(AppRoutes.newWorkCategory),
            ),
          ),
        ],
      ),
    );
  }
}

/// Créer, renommer, désactiver ou réactiver une catégorie.
class WorkCategoryPage extends ConsumerWidget {
  const WorkCategoryPage({required this.categoryId, super.key});

  /// [AppRoutes.newWorkCategory] pour une création.
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<List<WorkCategory>>(
        value: ref.watch(allWorkCategoriesProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(allWorkCategoriesProvider),
        builder: (BuildContext _, List<WorkCategory> all) => _CategoryForm(
          key: ValueKey<String>(categoryId),
          category: all
              .where((WorkCategory c) => c.id == categoryId)
              .firstOrNull,
        ),
      );
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({required this.category, super.key});

  final WorkCategory? category;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final WorkCategory? _before = widget.category;
  late final TextEditingController _name = TextEditingController(
    text: _before?.name,
  );
  late bool _active = _before?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(workCategoryControllerProvider.notifier)
        .save(_before, name: _name.text.trim(), isActive: _active);
    if (ok && mounted) context.popOrGo(AppRoutes.workCategoriesPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(workCategoryControllerProvider);
    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.workCategoriesPath),
      title: _before?.name ?? l10n.workCategoryAdd,
      bottom: AppButton(
        label: l10n.commonSave,
        isLoading: action.isLoading,
        onPressed: _save,
      ),
      children: <Widget>[
        if (action.hasError && !action.isLoading) ...<Widget>[
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(action.error!, l10n),
          ),
          AppSpacing.gapLg,
        ],
        Form(
          key: _formKey,
          child: AppTextField(
            label: l10n.workCategoryNameLabel,
            controller: _name,
            enabled: !action.isLoading,
            validator: Validators.required,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(60),
            ],
          ),
        ),
        if (_before != null) ...<Widget>[
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.workCategoryRenameHint),
          AppSpacing.gapLg,
          AppListCard(
            children: <Widget>[
              AppToggleRow(
                label: l10n.workCategoryActive,
                hint: l10n.workCategoryActiveHint,
                value: _active,
                onChanged: action.isLoading
                    ? null
                    : (bool v) => setState(() => _active = v),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
