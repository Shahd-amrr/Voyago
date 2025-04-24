class Package {
  final String id;
  final String destination;
  final String country;
  final String imageUrl;
  final int days;
  final int nights;
  final double price;
  final String description;
  final String agencyName;
  final List<String> inclusions;
  final List<String> itinerary;

  Package({
    required this.id,
    required this.destination,
    required this.country,
    required this.imageUrl,
    required this.days,
    required this.nights,
    required this.price,
    this.description = '',
    required this.agencyName,
    this.inclusions = const [],
    this.itinerary = const [],
  });

  factory Package.fromMap(Map<String, dynamic> map) {
    return Package(
      id: map['id'] ?? '',
      destination: map['destination'] ?? '',
      country: map['country'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      days: map['days'] ?? 0,
      nights: map['nights'] ?? 0,
      price: (map['price'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      agencyName: map['agencyName'] ?? '',
      inclusions: List<String>.from(map['inclusions'] ?? []),
      itinerary: List<String>.from(map['itinerary'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'destination': destination,
      'country': country,
      'imageUrl': imageUrl,
      'days': days,
      'nights': nights,
      'price': price,
      'description': description,
      'agencyName': agencyName,
      'inclusions': inclusions,
      'itinerary': itinerary,
    };
  }

  String get fullDestination => '$destination, $country';
  String get duration => '$days days/$nights nights';
}
