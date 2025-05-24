class Amenity {
  final String amenityID;
  final String amenityName;
  final String amenityDescription;
  final String amenityIcon;

  Amenity({
    required this.amenityID,
    required this.amenityName,
    required this.amenityDescription,
    required this.amenityIcon,
  });

  factory Amenity.fromMap(Map<String, dynamic> map) {
    return Amenity(
      amenityID: map['AmenityID'] ?? '',
      amenityName: map['AmenityName'] ?? '',
      amenityDescription: map['AmenityDescription'] ?? '',
      amenityIcon: map['AmenityIcon'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'Amenity ID': amenityID,
      'AmenityName': amenityName,
      'Amenity Description': amenityDescription,
      'Amenity Icon': amenityIcon,
    };
  }
}
