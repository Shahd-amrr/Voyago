import 'package:intl/intl.dart';

class TravelUser {
  final String userID;
  final String name;
  final String mobileNumber;
  final String address;
  final String email;
  final String gender;
  final DateTime dateOfBirth;
  final String username;
  final String password;
  final String profilePic;
  final DateTime signedUpAt;
  final bool isBlocked;
  final bool isVerified;

  TravelUser({
    required this.userID,
    required this.name,
    required this.mobileNumber,
    required this.address,
    required this.email,
    required this.gender,
    required this.dateOfBirth,
    required this.username,
    required this.password,
    required this.profilePic,
    required this.signedUpAt,
    required this.isBlocked,
    required this.isVerified,
  });

  factory TravelUser.fromMap(Map<String, dynamic> map) {
    return TravelUser(
      userID: map['UserID'],
      name: map['Name'],
      mobileNumber: map['MobileNum'],
      address: map['Address'],
      email: map['Email'],
      gender: map['Gender'],
      dateOfBirth: DateTime.parse(map['DateOfBirth']),
      username: map['Username'],
      password: map['Password'],
      profilePic: map['ProfilePic'],
      signedUpAt: DateTime.parse(map['SignedUpAt']),
      isBlocked: map['IsBlocked'],
      isVerified: map['IsVerfied'],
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
      'DateOfBirth': DateFormat('dd/MM/yyyy').format(dateOfBirth),
      'Username': username,
      'Password': password,
      'ProfilePic': profilePic,
      'SignedUpAt': DateFormat('dd/MM/yyyy').format(signedUpAt),
      'IsBlocked': isBlocked,
      'IsVerfied': isVerified,
    };
  }

  TravelUser copyWith({
    String? userID,
    String? name,
    String? mobileNumber,
    String? address,
    String? email,
    String? gender,
    DateTime? dateOfBirth,
    String? username,
    String? password,
    String? profilePic,
    DateTime? signedUpAt,
    bool? isBlocked,
    bool? isVerified,
  }) {
    return TravelUser(
      userID: userID ?? this.userID,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      address: address ?? this.address,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      username: username ?? this.username,
      password: password ?? this.password,
      profilePic: profilePic ?? this.profilePic,
      signedUpAt: signedUpAt ?? this.signedUpAt,
      isBlocked: isBlocked ?? this.isBlocked,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
