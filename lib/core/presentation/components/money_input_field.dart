import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../currency/currency_context_extension.dart';
import '../../theme/app_radius.dart';
import '../../value_objects/money.dart';

class MoneyInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? currencySymbol;
  final bool autofocus;
  final bool allowZero;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const MoneyInputField({
    super.key,
    required this.controller,
    this.label = 'Amount',
    this.currencySymbol,
    this.autofocus = false,
    this.allowZero = false,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveSymbol = currencySymbol ?? context.primaryCurrency.symbol;

    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      textAlign: TextAlign.center,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixText: '$effectiveSymbol ',
        prefixStyle: theme.textTheme.headlineSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdBorder,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      onChanged: onChanged,
      validator: validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter an amount';
            }
            final parsed = Money.tryParse(value);
            if (parsed == null) {
              return 'Invalid amount';
            }
            if (allowZero ? parsed.isNegative : !parsed.isPositive) {
              return allowZero
                  ? 'Amount cannot be negative'
                  : 'Amount must be greater than 0';
            }
            return null;
          },
    );
  }
}
