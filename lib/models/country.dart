// country.dart
class Country {
  final String id;
  final String name;
  final String code;

  Country({required this.id, required this.name, required this.code});

  factory Country.fromMap(Map<String, dynamic> map) {
    return Country(
      id: map['CountryID'],
      name: map['CountryName'],
      code: map['CountryCode'],
    );
  }
}
