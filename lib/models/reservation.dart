class Reservation {
  final String Date; // w2t 2l 7gz fyh
  final String startDate;
  final String endDate;
  final String itemID;
  final String from;
  final String to;
  final int rooms;
  final int adults;
  final int children;
  final String status;
  String notes;

  Reservation({
    required this.Date,
    required this.startDate,
    required this.endDate,
    required this.itemID,
    required this.from,
    required this.to,
    required this.rooms,
    required this.adults,
    required this.children,
    this.status = "Active",
    this.notes = "",
  });
}
