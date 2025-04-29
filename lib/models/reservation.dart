class Reservation {
  final String fullName;
  final String email;
  final String mobileNumber;
  final String departureDate;
  final String arrivalDate;
  final String tourismCompany;
  final String hotel;
  final String from;
  final String to;
  final int rooms;
  final int adults;
  final int children;

  Reservation({
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.departureDate,
    required this.arrivalDate,
    required this.tourismCompany,
    required this.hotel,
    required this.from,
    required this.to,
    required this.rooms,
    required this.adults,
    required this.children,
  });
}
