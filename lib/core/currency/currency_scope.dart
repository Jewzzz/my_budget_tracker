import 'package:flutter/widgets.dart';
import 'currency.dart';

/// InheritedWidget that exposes the active Primary [Currency] to the widget tree
/// without coupling `core/` to `features/settings/`.
class CurrencyScope extends InheritedWidget {
  final Currency currency;

  const CurrencyScope({
    super.key,
    required this.currency,
    required super.child,
  });

  /// Watches the active [Currency], registering a build dependency.
  /// Defaults to [SupportedCurrencies.usd] if no [CurrencyScope] is mounted.
  static Currency of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CurrencyScope>();
    return scope?.currency ?? SupportedCurrencies.usd;
  }

  /// Reads the active [Currency] without registering a build dependency.
  /// Safe to call inside event handlers (`onPressed`, dialogs, callbacks).
  static Currency read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CurrencyScope>();
    return scope?.currency ?? SupportedCurrencies.usd;
  }

  @override
  bool updateShouldNotify(CurrencyScope oldWidget) =>
      currency != oldWidget.currency;
}
