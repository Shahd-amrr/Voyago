class NotificationPreferences {
  final String notificationTypeId;
  final String userId;
  final bool isOn;

  NotificationPreferences({
    required this.notificationTypeId,
    required this.userId,
    required this.isOn,
  });

  factory NotificationPreferences.fromMap(Map<String, dynamic> map) {
    return NotificationPreferences(
      notificationTypeId: map['NotificationTypeID'],
      userId: map['UserID'],
      isOn: map['IsOn'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'NotificationTypeID': notificationTypeId,
      'UserID': userId,
      'IsOn': isOn,
    };
  }
}
