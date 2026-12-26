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
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/presentation/data_request_labels.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';

/// Demander la correction d'une information ; [field] à `null` : demande libre.
class NewDataRequestPage extends ConsumerWidget {
  const NewDataRequestPage({required this.field, super.key});

  final FileField? field;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppAsyncView<OwnDataRequests>(
        value: ref.watch(ownDataRequestsProvider),
        scaffoldStates: true,
        onRetry: () => ref.invalidate(ownDataRequestsProvider),
        builder: (BuildContext _, OwnDataRequests data) =>
            _Form(field: field, current: data.file[field]),
      );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.field, required this.current});

  final FileField? field;
  final String? current;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const int _messageMaxLength = 1000;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _value = TextEditingController(
    text: widget.current,
  );
  final TextEditingController _message = TextEditingController();
  late DateTime? _date = _isDate && widget.current != null
      ? DateTime.parse(widget.current!)
      : null;
  bool _unchangedDate = false;

  bool get _isDate => widget.field == FileField.hiredOn;

  @override
  void dispose() {
    _value.dispose();
    _message.dispose();
    super.dispose();
  }

  void _leave() => context.popOrGo(AppRoutes.ownDataRequestsPath);

  static String? _orNull(String text) =>
      text.trim().isEmpty ? null : text.trim();

  /// Valeur saisie, dans la forme attendue par le serveur.
  String? get _entered => _isDate
      ? _date?.toIso8601String().substring(0, 10)
      : _orNull(_value.text);

  ValidationError? _changed(String? _) =>
      _entered == widget.current ? ValidationError.unchanged : null;

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final bool valid = _formKey.currentState!.validate();
    setState(() => _unchangedDate = _isDate && _entered == widget.current);
    if (!valid || _unchangedDate) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String sent = context.l10n.dataSent;
    final bool ok = await ref
        .read(dataRequestControllerProvider.notifier)
        .create(
          field: widget.field,
          value: widget.field == null ? null : _entered,
          message: _orNull(_message.text),
        );
    if (!ok || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(sent)));
    _leave();
  }

  List<Widget> _valueFields(FileField field) {
    final l10n = context.l10n;
    return <Widget>[
      AppSummaryCard(
        entries: <AppSummaryEntry>[
          AppSummaryEntry(
            label: l10n.dataCurrentValue,
            value: field.format(context, widget.current) ?? l10n.dataNotSet,
          ),
        ],
      ),
      AppSpacing.gapLg,
      if (_isDate) ...<Widget>[
        AppDateField(
          label: l10n.dataNewValue,
          value: _date,
          firstDate: DateTime(1950),
          lastDate: DateTime(DateTime.now().year + 1, 12, 31),
          requiredField: false,
          onChanged: (DateTime d) => setState(() {
            _date = d;
            _unchangedDate = false;
          }),
        ),
        if (_unchangedDate) ...<Widget>[
          AppSpacing.gapSm,
          AppBanner(tone: AppTone.error, message: l10n.validationUnchanged),
        ],
        if (_date != null && widget.current != null)
          AppButton(
            variant: AppButtonVariant.tertiary,
            label: l10n.dataClearDate,
            onPressed: () => setState(() {
              _date = null;
              _unchangedDate = false;
            }),
          ),
      ] else ...<Widget>[
        AppTextField(
          label: l10n.dataNewValue,
          controller: _value,
          keyboardType: switch (field) {
            FileField.workEmail => TextInputType.emailAddress,
            FileField.workPhone => TextInputType.phone,
            _ => TextInputType.text,
          },
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(field.maxLength),
          ],
          validator: Validators.compose(<Validator>[
            if (!field.clearable) Validators.required,
            if (field == FileField.workEmail) Validators.email,
            if (field == FileField.workPhone) Validators.phone,
            _changed,
          ]),
        ),
        if (field.clearable && widget.current != null) ...<Widget>[
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.dataClearHint),
        ],
      ],
      AppSpacing.gapLg,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final FileField? field = widget.field;
    final AsyncValue<void> action = ref.watch(dataRequestControllerProvider);
    return AppFormPage(
      onBack: _leave,
      title: field?.label(l10n) ?? l10n.dataFieldOther,
      subtitle: field == null ? l10n.dataOtherIntro : null,
      bottom: AppButton(
        label: l10n.dataSend,
        isLoading: action.isLoading,
        onPressed: _send,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (field != null) ..._valueFields(field),
              AppTextField(
                label: field == null
                    ? l10n.dataMessageLabel
                    : l10n.dataMessageOptional,
                controller: _message,
                maxLines: field == null ? 6 : 3,
                validator: field == null ? Validators.required : null,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(_messageMaxLength),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
