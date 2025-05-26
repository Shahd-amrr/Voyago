class TravelUser {
  final String userID;
  final String cityID;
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
    this.cityID = '',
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
      userID: map['UserID'] as String? ?? '',
      cityID: map['CityID'] ?? '',
      name: map['Name'] as String? ?? '',
      email: map['Email'] as String? ?? '',
      password: map['Password'] as String? ?? '',
      mobileNumber: map['MobileNumber'] as String? ?? '',
      address: map['Address'] as String? ?? '',
      gender: map['Gender'] as String? ?? '',
      dateOfBirth:
          map['DateOfBirth'] != null
              ? DateTime.parse(map['DateOfBirth'] as String)
              : DateTime.now(),
      username: map['Username'] as String? ?? '',
      profilePic: map['ProfilePic'] as String? ?? '',
      isBlocked: map['IsBlocked'] as bool? ?? false,
      isVerified: map['IsVerified'] as bool? ?? false,
      signedUpAt:
          map['SignedUpAt'] != null
              ? DateTime.parse(map['SignedUpAt'] as String)
              : DateTime.now(),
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
