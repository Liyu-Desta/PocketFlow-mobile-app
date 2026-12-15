import 'package:flutter/material.dart';

class Currency {
  const Currency(this.code, this.symbol, this.name);

  final String code;
  final String symbol;
  final String name;
}

const currencies = [
  Currency('ETB', 'Br', 'Ethiopian Birr'),
  Currency('USD', r'$', 'US Dollar'),
  Currency('EUR', '€', 'Euro'),
  Currency('GBP', '£', 'British Pound'),
  Currency('KES', 'KSh', 'Kenyan Shilling'),
];

Currency currencyByCode(String code) => currencies.firstWhere((c) => c.code == code, orElse: () => currencies.first);

class AppSettings {
  const AppSettings({this.name = '', this.currency = 'ETB', this.themeMode = ThemeMode.system, this.openingBalance = 0});

  final String name;
  final String currency;
  final ThemeMode themeMode;

  /// Money the user had before the transactions in the app. It is set from
  /// the balance card, so the total balance matches the user's real money,
  /// and it is not counted as income.
  final double openingBalance;

  AppSettings copyWith({String? name, String? currency, ThemeMode? themeMode, double? openingBalance}) => AppSettings(
    name: name ?? this.name,
    currency: currency ?? this.currency,
    themeMode: themeMode ?? this.themeMode,
    openingBalance: openingBalance ?? this.openingBalance,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'currency': currency,
    'themeMode': themeMode.name,
    'openingBalance': openingBalance,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    name: json['name'] as String? ?? '',
    currency: json['currency'] as String? ?? 'ETB',
    themeMode: ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system,
    openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0,
  );
}
