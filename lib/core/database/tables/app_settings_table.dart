import 'package:drift/drift.dart';

/// Shared key constants for the [AppSettings] key-value table.
abstract final class AppSettingsKeys {
  static const String primaryCurrencyCode = 'primary_currency_code';
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
