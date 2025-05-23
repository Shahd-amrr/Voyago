import 'package:intl/intl.dart';
import 'city.dart';

class Reservation {
  final DateTime date = DateTime.now();
  final DateTime startDate;
  final DateTime endDate;
  final String itemID;
  final City from;
  final City to;
  final int rooms;
  final int adults;
  final int children;
  final String status;
  final String type;
  String notes;

  Reservation({
    required this.startDate,
    required this.endDate,
    required this.itemID,
    required this.from,
    required this.to,
    required this.rooms,
    required this.adults,
    required this.children,
    required this.type,
    this.status = "Active",
    this.notes = "",
  });

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      startDate: map['StartDate'],
      endDate: map['EndDate'],
      itemID: map['ItemID'],
      from: City.fromMap(map['From']),
      to: City.fromMap(map['To']),
      rooms: map['Rooms'],
      adults: map['Adults'],
      children: map['Children'],
      status: map['Status'] ?? "Active",
      notes: map['Notes'] ?? "",
      type: map['EntityType']?['Name'] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'StartDate': startDate,
      'EndDate': endDate,
      'ItemID': itemID,
      'From': from.toMap(),
      'To': to.toMap(),
      'Rooms': rooms,
      'Adults': adults,
      'Children': children,
      'Status': status,
      'Notes': notes,
    };
  }
}
