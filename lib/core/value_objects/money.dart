import 'package:equatable/equatable.dart';
import '../currency/currency.dart';
import '../currency/currency_formatter.dart';

/// Immutable domain Value Object representing money stored as integer minor units (e.g. cents).
class Money extends Equatable implements Comparable<Money> {
  final int minorUnits;

  const Money(this.minorUnits);

  static const Money zero = Money(0);

  bool get isZero => minorUnits == 0;
  bool get isPositive => minorUnits > 0;
  bool get isNegative => minorUnits < 0;

  Money operator +(Money other) => Money(minorUnits + other.minorUnits);
  Money operator -(Money other) => Money(minorUnits - other.minorUnits);
  Money operator *(int factor) => Money(minorUnits * factor);
  Money operator -() => Money(-minorUnits);
  Money abs() => Money(minorUnits.abs());

  bool operator >(Money other) => minorUnits > other.minorUnits;
  bool operator <(Money other) => minorUnits < other.minorUnits;
  bool operator >=(Money other) => minorUnits >= other.minorUnits;
  bool operator <=(Money other) => minorUnits <= other.minorUnits;

  @override
  int compareTo(Money other) => minorUnits.compareTo(other.minorUnits);

  /// Converts integer minor units to a major-unit double (e.g., for chart axes).
  double get majorUnits => minorUnits / 100.0;

  /// Formats the absolute amount as a plain decimal input string (e.g., `12.50`)
  /// using exact integer arithmetic without floating-point conversion.
  String toInputString() {
    final absUnits = minorUnits.abs();
    final whole = absUnits ~/ 100;
    final frac = (absUnits % 100).toString().padLeft(2, '0');
    return '$whole.$frac';
  }

  /// Parses a user-entered decimal currency string (e.g. `"12.50"`, `".50"`, `"1,200"`)
  /// into an exact [Money] value using integer arithmetic only (no floating-point).
  /// Returns `null` if [input] is empty or malformed.
  static Money? tryParse(String? input) {
    if (input == null) return null;
    final sanitized = input.replaceAll(',', '').trim();
    if (sanitized.isEmpty) return null;

    final isNegative = sanitized.startsWith('-');
    final unsigned = isNegative ? sanitized.substring(1) : sanitized;
    if (unsigned.isEmpty || unsigned == '.') return null;

    final parts = unsigned.split('.');
    if (parts.length > 2) return null;

    final wholeStr = parts[0].isEmpty ? '0' : parts[0];
    if (!RegExp(r'^\d+$').hasMatch(wholeStr)) return null;
    final whole = int.tryParse(wholeStr);
    if (whole == null) return null;

    int frac = 0;
    if (parts.length == 2 && parts[1].isNotEmpty) {
      if (!RegExp(r'^\d+$').hasMatch(parts[1])) return null;
      final fracStr = parts[1].padRight(2, '0').substring(0, 2);
      final parsedFrac = int.tryParse(fracStr);
      if (parsedFrac == null) return null;
      frac = parsedFrac;
    }

    final totalMinor = whole * 100 + frac;
    return Money(isNegative ? -totalMinor : totalMinor);
  }

  /// Formats the money using the centralized [CurrencyFormatter] without converting [minorUnits].
  String format({
    Currency? currency,
    String? currencyCode,
    String locale = 'en_US',
    bool showSign = false,
  }) {
    final resolvedCurrency = currency ??
        (currencyCode != null
            ? SupportedCurrencies.fromCode(currencyCode)
            : SupportedCurrencies.usd);
    return CurrencyFormatter.formatMoney(
      this,
      currency: resolvedCurrency,
      locale: locale,
      showSign: showSign,
    );
  }

  @override
  List<Object?> get props => [minorUnits];

  @override
  String toString() => 'Money($minorUnits minor units)';
}
