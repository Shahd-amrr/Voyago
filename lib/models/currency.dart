// currency.dart
class Currency {
  final String id;
  final String name;
  final String symbol;
  final String code;

  Currency({
    required this.id,
    required this.name,
    required this.symbol,
    required this.code,
  });

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      id: map['CurrenyID'],
      name: map['CurrencyName'],
      symbol: map['CurrencySymbol'],
      code: map['CurrencyCode'],
    );
  }
}
