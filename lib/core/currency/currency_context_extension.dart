import 'package:flutter/widgets.dart';
import '../value_objects/money.dart';
import 'currency.dart';
import 'currency_formatter.dart';
import 'currency_scope.dart';

extension CurrencyContextExtension on BuildContext {
  /// Watches the active Primary Currency from [CurrencyScope], safely falling
  /// back to [SupportedCurrencies.usd] in isolated tests without a scope.
  Currency get primaryCurrency => CurrencyScope.of(this);

  /// Reads the active Primary Currency without subscribing to rebuilds.
  /// Use this inside callbacks (`onPressed`, dialogs, snackbars).
  Currency get primaryCurrencyRead => CurrencyScope.read(this);

  /// Formats [amount] using the watched Primary Currency without converting minor units.
  String formatMoney(Money amount, {bool showSign = false}) {
    return CurrencyFormatter.formatMoney(
      amount,
      currency: primaryCurrency,
      showSign: showSign,
    );
  }

  /// Formats [amount] using a non-listening read of the Primary Currency (safe in callbacks).
  String formatMoneyRead(Money amount, {bool showSign = false}) {
    return CurrencyFormatter.formatMoney(
      amount,
      currency: primaryCurrencyRead,
      showSign: showSign,
    );
  }

  /// Formats a major-unit double [amount] using the watched Primary Currency.
  String formatMajorCurrency(double amount, {bool showSign = false}) {
    return CurrencyFormatter.formatMajor(
      amount,
      currency: primaryCurrency,
      showSign: showSign,
    );
  }

  /// Formats a compact major-unit label (e.g. chart axes) using the watched Primary Currency.
  String formatCompactCurrency(double majorValue) {
    return CurrencyFormatter.formatCompact(
      majorValue,
      currency: primaryCurrency,
    );
  }
}
