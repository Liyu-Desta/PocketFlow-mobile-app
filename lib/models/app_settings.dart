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
  const AppSettings({this.name = '', this.currency = 'ETB', this.themeMode = ThemeMode.system});

  final String name;
  final String currency;
  final ThemeMode themeMode;

  AppSettings copyWith({String? name, String? currency, ThemeMode? themeMode}) =>
      AppSettings(name: name ?? this.name, currency: currency ?? this.currency, themeMode: themeMode ?? this.themeMode);

  Map<String, dynamic> toJson() => {'name': name, 'currency': currency, 'themeMode': themeMode.name};

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    name: json['name'] as String? ?? '',
    currency: json['currency'] as String? ?? 'ETB',
    themeMode: ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system,
  );
}
