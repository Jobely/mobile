import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';

/// Case à cocher validable dans un `Form`.
class AppCheckboxField extends FormField<bool> {
  AppCheckboxField({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String requiredMessage,
    super.key,
    bool enabled = true,
  }) : super(
         initialValue: value,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         validator: (bool? v) => (v ?? false) ? null : requiredMessage,
         builder: (FormFieldState<bool> state) {
           final BuildContext context = state.context;
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: <Widget>[
               InkWell(
                 onTap: enabled
                     ? () {
                         state.didChange(!(state.value ?? false));
                         onChanged(state.value ?? false);
                       }
                     : null,
                 child: Row(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: <Widget>[
                     Checkbox(
                       value: state.value ?? false,
                       onChanged: enabled
                           ? (bool? v) {
                               state.didChange(v ?? false);
                               onChanged(v ?? false);
                             }
                           : null,
                     ),
                     Expanded(
                       child: Padding(
                         padding: const EdgeInsets.only(top: AppSpacing.md),
                         child: Text(
                           label,
                           style: context.textStyles.bodyMedium,
                         ),
                       ),
                     ),
                   ],
                 ),
               ),
               if (state.hasError)
                 Padding(
                   padding: const EdgeInsets.only(left: AppSpacing.md),
                   child: Text(
                     state.errorText!,
                     style: context.textStyles.bodySmall?.copyWith(
                       color: context.colors.error,
                     ),
                   ),
                 ),
             ],
           );
         },
       );
}
