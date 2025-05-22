import 'package:intl/intl.dart';

class TravelUser {
  final String userID;
  final String name;
  final String mobileNumber;
  final String address;
  final String email;
  final String gender;
  final DateTime? dateOfBirth;
  final String username;
  final String password;
  final String profilePic;
  final DateTime? signedUpAt;
  final bool isBlocked;
  final bool isVerified;

  TravelUser({
    required this.userID,
    required this.name,
    required this.email,
    required this.password,
    this.mobileNumber = '',
    this.address = '',
    this.gender = '',
    this.dateOfBirth,
    this.username = '',
    this.profilePic = '',
    this.signedUpAt,
    this.isBlocked = false,
    this.isVerified = false,
  });

  factory TravelUser.fromMap(Map<String, dynamic> map) {
    return TravelUser(
      userID: map['UserID'] ?? '',
      name: map['Name'] ?? '',
      mobileNumber: map['MobileNum'] ?? '',
      address: map['Address'] ?? '',
      email: map['Email'] ?? '',
      gender: map['Gender'] ?? '',
      dateOfBirth:
          map['DateOfBirth'] != null
              ? DateTime.parse(map['DateOfBirth'])
              : DateTime.now(),
      username: map['Username'] ?? '',
      password: map['Password'] ?? '',
      profilePic: map['ProfilePic'] ?? '',
      signedUpAt:
          map['SignedUpAt'] != null
              ? DateTime.parse(map['SignedUpAt'])
              : DateTime.now(),
      isBlocked: map['IsBlocked'] ?? false,
      isVerified: map['IsVerfied'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'UserID': userID,
      'Name': name,
      'MobileNum': mobileNumber,
      'Address': address,
      'Email': email,
      'Gender': gender,
      'DateOfBirth': dateOfBirth,
      'Username': username,
      'Password': password,
      'ProfilePic': profilePic,
      'SignedUpAt': signedUpAt,
      'IsBlocked': isBlocked,
      'IsVerfied': isVerified,
    };
  }
}
