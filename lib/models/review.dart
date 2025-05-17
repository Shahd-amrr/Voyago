class Review {
  final String reviewID;
  final String userID;
  final String entityID;
  final String reviewText;
  final double rating;
  List<String> imagesUrl;
  final DateTime date;

  Review({
    required this.reviewID,
    required this.userID,
    required this.entityID,
    required this.reviewText,
    required this.rating,
    required this.date,
    this.imagesUrl = const [],
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      reviewID: map['ReviewID'],
      userID: map['UserID'],
      entityID: map['EntityID'],
      reviewText: map['ReviewText'],
      rating: double.parse(map['Rating'].toString()),
      date: DateTime.parse(map['Date']),
      imagesUrl:
          (map['Images'] as List<dynamic>? ?? [])
              .map((e) => e['ImageURL'] as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ReviewID': reviewID,
      'UserID': userID,
      'EntityID': entityID,
      'ReviewText': reviewText,
      'Rating': rating,
      'Date': date.toIso8601String(),
      'ImagesUrl': imagesUrl,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Review && other.reviewID == reviewID && other.date == date;
  }

  @override
  int get hashCode {
    return reviewID.hashCode ^
        userID.hashCode ^
        entityID.hashCode ^
        reviewText.hashCode ^
        rating.hashCode ^
        date.hashCode;
  }
}
