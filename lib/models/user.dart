import 'package:intl/intl.dart';

class TravelUser {
  final String id;
  final String name;
  final String email;
  final String mobileNumber;
  final String address;
  final String gender;
  final DateTime dateOfBirth;
  final String username;
  final String profilePic;
  final bool isBlocked;
  final bool isVerified;
  final DateTime signedUpAt;

  TravelUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mobileNumber,
    required this.address,
    required this.gender,
    required this.dateOfBirth,
    required this.username,
    required this.profilePic,
    required this.isBlocked,
    required this.isVerified,
    DateTime? signedUpAt,
  }) : signedUpAt = signedUpAt ?? DateTime.now();

  factory TravelUser.fromMap(Map<String, dynamic> map) {
    return TravelUser(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      mobileNumber: map['mobileNumber'] ?? '',
      address: map['address'] ?? '',
      gender: map['gender'] ?? '',
      dateOfBirth: DateTime.parse(map['dateOfBirth']),
      username: map['username'] ?? '',
      profilePic: map['profilePic'] ?? '',
      isBlocked: map['isBlocked'] ?? false,
      isVerified: map['isVerified'] ?? false,
      signedUpAt:
          map['signedUpAt'] != null ? DateTime.parse(map['signedUpAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobileNumber': mobileNumber,
      'address': address,
      'gender': gender,
      'dateOfBirth': DateFormat(
        'dd/MM/yyyy',
      ).parse(dateOfBirth.toIso8601String()),
      'username': username,
      'profilePic': profilePic,
      'isBlocked': isBlocked,
      'isVerified': isVerified,
      'signedUpAt': DateFormat(
        'dd/MM/yyyy',
      ).parse(signedUpAt.toIso8601String()),
    };
  }

  TravelUser copyWith({
    String? id,
    String? name,
    String? email,
    String? mobileNumber,
    String? address,
    String? gender,
    DateTime? dateOfBirth,
    String? username,
    String? profilePic,
    bool? isBlocked,
    bool? isVerified,
    DateTime? signedUpAt,
  }) {
    return TravelUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      username: username ?? this.username,
      profilePic: profilePic ?? this.profilePic,
      isBlocked: isBlocked ?? this.isBlocked,
      isVerified: isVerified ?? this.isVerified,
      signedUpAt: signedUpAt ?? this.signedUpAt,
    );
  }
}
