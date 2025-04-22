class Property {
  final String id;
  final String title;
  final String imageUrl;
  final int bedrooms;
  final int sleeps;
  final int bathrooms;
  final double price;
  final double rating;
  final String location;

  Property({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.bedrooms,
    required this.sleeps,
    required this.bathrooms,
    required this.price,
    required this.rating,
    required this.location,
  });

  factory Property.fromMap(Map<String, dynamic> map) {
    return Property(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      bedrooms: map['bedrooms'] ?? 0,
      sleeps: map['sleeps'] ?? 0,
      bathrooms: map['bathrooms'] ?? 0,
      price: map['price'] ?? 0.0,
      rating: map['rating'] ?? 0.0,
      location: map['location'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'bedrooms': bedrooms,
      'sleeps': sleeps,
      'bathrooms': bathrooms,
      'price': price,
      'rating': rating,
      'location': location,
    };
  }
}
