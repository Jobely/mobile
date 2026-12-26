import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_avatar.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_people_sheet.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/presentation/providers/role_providers.dart';
import 'package:jobely/features/roles/presentation/role_labels.dart';

/// Groupes de l'entreprise, avec leurs chefs d'équipe.
class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppAsyncView<WorkGroups>(
      value: ref.watch(groupsProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(groupsProvider),
      builder: (BuildContext context, WorkGroups groups) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.teamPath),
        title: l10n.groupsTitle,
        subtitle: l10n.groupsIntro,
        bottom: AppButton(
          label: l10n.groupAdd,
          icon: Icons.add_rounded,
          onPressed: () =>
              context.push(AppRoutes.groupLocation(AppRoutes.newGroup)),
        ),
        children: <Widget>[
          if (!groups.leadersActive) ...<Widget>[
            AppBanner(
              tone: AppTone.warning,
              message: l10n.groupsLeadersDisabled,
            ),
            AppSpacing.gapLg,
          ],
          if (groups.items.isEmpty)
            AppEmptyState(
              title: l10n.groupsEmpty,
              message: l10n.groupsEmptyMessage,
            ),
          for (final WorkGroup g in groups.items) ...<Widget>[
            _GroupCard(group: g),
            AppSpacing.gapMd,
          ],
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final WorkGroup group;

  static const int _maxShown = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final int hidden = group.members.length - _maxShown;
    void open() => context.push(AppRoutes.groupLocation(group.id));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppListRow(
              title: group.name,
              subtitle: l10n.groupMembersCount(group.members.length),
              leading: const AppIconBadge(icon: Icons.groups_outlined),
              showChevron: true,
            ),
            if (group.members.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    for (final PersonRef p in group.members.take(_maxShown))
                      Tooltip(
                        message: p.name,
                        child: AppAvatar(
                          name: p.name,
                          size: AppDimensions.avatarSm,
                        ),
                      ),
                    if (hidden > 0)
                      Text('+$hidden', style: context.textStyles.labelLarge),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  Icon(
                    group.leaders.isEmpty
                        ? Icons.person_off_outlined
                        : Icons.supervisor_account_outlined,
                    size: AppDimensions.iconSm,
                    color: context.colors.onSurfaceVariant,
                  ),
                  AppSpacing.gapSm,
                  Expanded(
                    child: Text(
                      group.leaders.isEmpty
                          ? l10n.groupNoLeader
                          : group.leaders.names(l10n),
                      style: context.textStyles.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Créer un groupe, changer ses personnes et ses chefs d'équipe, le fermer.
class GroupPage extends ConsumerWidget {
  const GroupPage({required this.groupId, super.key});

  /// [AppRoutes.newGroup] pour une création.
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView<WorkGroups>(
    value: ref.watch(groupsProvider),
    scaffoldStates: true,
    onRetry: () => ref.invalidate(groupsProvider),
    builder: (BuildContext _, WorkGroups groups) => _GroupForm(
      key: ValueKey<String>(groupId),
      group: groups.items.where((WorkGroup g) => g.id == groupId).firstOrNull,
    ),
  );
}

class _GroupForm extends ConsumerStatefulWidget {
  const _GroupForm({required this.group, super.key});

  final WorkGroup? group;

  @override
  ConsumerState<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends ConsumerState<_GroupForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.group?.name,
  );
  late List<PersonRef> _members = widget.group?.members ?? const <PersonRef>[];
  late List<PersonRef> _leaders = widget.group?.leaders ?? const <PersonRef>[];
  bool _missingMembers = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _leave() => context.popOrGo(AppRoutes.groupsPath);

  static Set<String> _ids(List<PersonRef> people) => <String>{
    for (final PersonRef p in people) p.id,
  };

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final bool named = _formKey.currentState?.validate() ?? false;
    setState(() => _missingMembers = _members.isEmpty);
    if (!named || _missingMembers) return;
    final bool ok = await ref
        .read(rolesControllerProvider.notifier)
        .saveGroup(
          widget.group,
          name: _name.text.trim(),
          memberIds: _ids(_members),
          leaderIds: _ids(_leaders),
        );
    if (ok && mounted) _leave();
  }

  Future<void> _close(WorkGroup group) async {
    final l10n = context.l10n;
    final bool sure = await AppDialog.confirm(
      context,
      title: l10n.groupCloseTitle(group.name),
      message: l10n.groupCloseMessage,
      confirmLabel: l10n.groupClose,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    final bool ok = await ref
        .read(rolesControllerProvider.notifier)
        .closeGroup(group);
    if (ok && mounted) _leave();
  }

  Future<void> _chooseMembers() async {
    final l10n = context.l10n;
    final List<PersonRef>? people = await showPeopleSheet(
      context,
      title: l10n.groupMembers,
      hint: l10n.groupMembersHint,
      chosen: _members,
      people: groupPeopleProvider,
    );
    if (people == null || !mounted) return;
    setState(() {
      _members = people;
      _missingMembers = false;
    });
  }

  Future<void> _chooseLeaders() async {
    final l10n = context.l10n;
    final List<PersonRef>? people = await showPeopleSheet(
      context,
      title: l10n.groupLeaders,
      hint: l10n.groupLeadersHint,
      chosen: _leaders,
      people: leaderCandidatesProvider,
    );
    if (people != null && mounted) setState(() => _leaders = people);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final WorkGroup? group = widget.group;
    final AsyncValue<void> action = ref.watch(rolesControllerProvider);
    return AppFormPage(
      onBack: _leave,
      title: group?.name ?? l10n.groupAdd,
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
            label: l10n.groupNameLabel,
            controller: _name,
            enabled: !action.isLoading,
            validator: Validators.required,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(60),
            ],
          ),
        ),
        AppSpacing.gapXl,
        _PeopleCard(
          title: l10n.groupLeaders,
          hint: l10n.groupLeadersHint,
          people: _leaders,
          empty: l10n.groupNoLeader,
          action: l10n.groupLeadersChoose,
          onChoose: action.isLoading ? null : _chooseLeaders,
        ),
        AppSpacing.gapXl,
        _PeopleCard(
          title: l10n.groupMembers,
          hint: l10n.groupMembersHint,
          people: _members,
          empty: l10n.groupMembersCount(0),
          action: l10n.groupMembersChoose,
          onChoose: action.isLoading ? null : _chooseMembers,
        ),
        if (_missingMembers) ...<Widget>[
          AppSpacing.gapMd,
          AppBanner(tone: AppTone.error, message: l10n.groupMembersRequired),
        ],
        if (group != null) ...<Widget>[
          AppSpacing.gapXl,
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.groupClose,
            onPressed: action.isLoading ? null : () => _close(group),
          ),
        ],
      ],
    );
  }
}

class _PeopleCard extends StatelessWidget {
  const _PeopleCard({
    required this.title,
    required this.hint,
    required this.people,
    required this.empty,
    required this.action,
    required this.onChoose,
  });

  final String title;
  final String hint;
  final List<PersonRef> people;
  final String empty;
  final String action;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      AppSectionHeader(title: title),
      AppFootnote.hint(hint),
      AppSpacing.gapMd,
      AppListCard(
        children: <Widget>[
          if (people.isEmpty) AppListRow(title: empty),
          for (final PersonRef p in people)
            AppListRow(
              title: p.name,
              leading: AppAvatar(name: p.name, size: AppDimensions.avatarSm),
            ),
          AppListRow(
            title: action,
            leading: const AppIconBadge(icon: Icons.group_add_outlined),
            showChevron: true,
            onTap: onChoose,
          ),
        ],
      ),
    ],
  );
}
