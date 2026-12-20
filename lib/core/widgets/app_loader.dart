import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: message ?? context.l10n.commonLoading,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(),
            if (message != null) ...<Widget>[
              AppSpacing.gapLg,
              Text(message!, style: context.textStyles.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
