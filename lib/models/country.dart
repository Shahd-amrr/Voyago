// country.dart
class Country {
  final String countryID;
  final String countryName;
  final String countryCode;

  Country({
    required this.countryID,
    required this.countryName,
    required this.countryCode,
  });

  factory Country.fromMap(Map<String, dynamic> map) {
    return Country(
      countryID: map['CountryID'] ?? '',
      countryName: map['CountryName'] ?? '',
      countryCode: map['CountryCode'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'CountryID': countryID,
      'CountryName': countryName,
      'CountryCode': countryCode,
    };
  }
}
