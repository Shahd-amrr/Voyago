class City {
  final String cityID;
  final String countryID;
  final String cityName;
  final String cityCode;

  City({
    required this.cityID,
    required this.countryID,
    required this.cityName,
    required this.cityCode,
  });

  factory City.fromMap(Map<String, dynamic> map) {
    return City(
      cityID: map['CityID'] ?? '',
      countryID: map['CountryID'] ?? '',
      cityName: map['CityName'] ?? '',
      cityCode: map['CityCode'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'CityID': cityID,
      'CountryID': countryID,
      'CityName': cityName,
      'CityCode': cityCode,
    };
  }
}
