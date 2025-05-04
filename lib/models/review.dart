class Review {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String comment;
  final double rating;
  final String createdAt;
  final List<String> images;

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.images = const [],
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      comment: map['comment'] ?? '',
      rating: map['rating']?.toDouble() ?? 0.0,
      createdAt: map['createdAt'],
      images: List<String>.from(map['images'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'comment': comment,
      'rating': rating,
      'createdAt': createdAt,
      'images': images,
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
        userId.hashCode ^
        userName.hashCode ^
        userAvatar.hashCode ^
        comment.hashCode ^
        rating.hashCode ^
        createdAt.hashCode ^
        images.hashCode;
  }
}
