import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/input_formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/subscriptions/presentation/providers/subscription_providers.dart';
import 'package:flutter/material.dart';

/// Écran 12 · Paiement par carte.
///
/// Les données de carte restent dans cet écran, sont transmises une seule fois
/// au prestataire de paiement puis détruites avec les contrôleurs.
class CardPaymentPage extends ConsumerStatefulWidget {
  const CardPaymentPage({super.key});

  @override
  ConsumerState<CardPaymentPage> createState() => _CardPaymentPageState();
}

class _CardPaymentPageState extends ConsumerState<CardPaymentPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _number = TextEditingController();
  final TextEditingController _holder = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _security = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _holder.dispose();
    _expiry.dispose();
    _security.dispose();
    super.dispose();
  }

  void _submit(CheckoutQuote quote) {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(paymentControllerProvider.notifier)
        .pay(
          PaymentRequest(
            quoteId: quote.id,
            method: PaymentMethodType.card,
            card: CardInput(
              number: _number.text.replaceAll(' ', ''),
              holderName: _holder.text.trim(),
              expiry: _expiry.text,
              securityCode: _security.text,
            ),
          ),
        );
    context.go(AppRoutes.paymentProcessingPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final CheckoutQuote? quote = ref.watch(checkoutQuoteProvider).value;
    if (quote == null) return const Scaffold(body: AppLoader());

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.paymentMethodPath),
      title: l10n.paymentCardTitle,
      bottom: AppButton(
        label: l10n.paymentPayButton(context.formatMoney(quote.amount)),
        onPressed: () => _submit(quote),
      ),
      children: <Widget>[
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  label: l10n.cardNumberLabel,
                  hint: l10n.cardNumberHint,
                  controller: _number,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.creditCardNumber],
                  inputFormatters: const <TextInputFormatter>[
                    CardNumberFormatter(),
                  ],
                  validator: Validators.compose(<Validator>[
                    Validators.required,
                    Validators.cardNumber,
                  ]),
                ),
                AppSpacing.gapLg,
                AppTextField(
                  label: l10n.cardHolderLabel,
                  hint: l10n.cardHolderHint,
                  controller: _holder,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.creditCardName],
                  validator: Validators.required,
                ),
                AppSpacing.gapLg,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        label: l10n.cardExpiryLabel,
                        hint: l10n.cardExpiryHint,
                        controller: _expiry,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.creditCardExpirationDate,
                        ],
                        inputFormatters: const <TextInputFormatter>[
                          CardExpiryFormatter(),
                        ],
                        validator: Validators.compose(<Validator>[
                          Validators.required,
                          Validators.cardExpiry,
                        ]),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: AppTextField(
                        label: l10n.cardSecurityLabel,
                        hint: l10n.cardSecurityHint,
                        controller: _security,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        obscureText: true,
                        autofillHints: const <String>[
                          AutofillHints.creditCardSecurityCode,
                        ],
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: Validators.compose(<Validator>[
                          Validators.required,
                          Validators.cardSecurityCode,
                        ]),
                        onSubmitted: (_) => _submit(quote),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        AppSpacing.gapMd,
        Text(
          l10n.cardSecureNotice,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
