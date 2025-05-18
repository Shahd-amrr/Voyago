class NotificationType {
  final String id;
  final String type;

  NotificationType({
    required this.id,
    required this.type,
  });

  factory NotificationType.fromMap(Map<String, dynamic> map) {
    return NotificationType(
      id: map['NotificationTypeID'],
      type: map['Type'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'NotificationTypeID': id,
      'Type': type,
    };
  }
} 