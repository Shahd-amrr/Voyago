class Review {
  final String id;
  final String reviweText;
  final double rating;
  final String date;
  final String createdAt;
  final List<String> images;

  Review({
    required this.id,
    required this.rating,
    required this.reviweText,
    required this.createdAt,
    this.images = const [],
    required this.date,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] ?? '',
      reviweText: map['reviweText'] ?? '',
      rating: map['rating']?.toDouble() ?? 0.0,
      createdAt: map['createdAt'],
      images: List<String>.from(map['images'] ?? []),
      date: map['date'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'comment': reviweText,
      'rating': rating,
      'createdAt': createdAt,
      'images': images,
      'date': date,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Review && other.id == id && other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        reviweText.hashCode ^
        rating.hashCode ^
        createdAt.hashCode ^
        images.hashCode;
    date.hashCode;
  }
}
