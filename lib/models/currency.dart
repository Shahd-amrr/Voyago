// currency.dart
class Currency {
  final String currencyID;
  final String countryID;
  final String currencyName;
  final String currencySymbol;
  final String currencyCode;

  Currency({
    required this.currencyID,
    required this.countryID,
    required this.currencyName,
    required this.currencySymbol,
    required this.currencyCode,
  });

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      currencyID: map['CurrencyID'],
      countryID: map['CountryID'],
      currencyName: map['CurrencyName'],
      currencySymbol: map['CurrencySymbol'],
      currencyCode: map['CurrencyCode'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'CurrencyID': currencyID,
      'CountryID': countryID,
      'CurrencyName': currencyName,
      'CurrencySymbol': currencySymbol,
      'CurrencyCode': currencyCode,
    };
  }
}
