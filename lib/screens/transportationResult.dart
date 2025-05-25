import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../database/supabase_service.dart';
import '../database/auth_provider.dart';
import '../models/currency.dart';
import 'package:intl/intl.dart';

class TransportationResultScreen extends StatefulWidget {
  final List<String> selectedTransport;
  final String locationCityId;
  final String destinationCityId;
  final String minPrice;
  final String maxPrice;
  final DateTime? departureDate;
  final DateTime? arrivalDate;
  final String tripType;

  const TransportationResultScreen({
    super.key,
    required this.selectedTransport,
    required this.locationCityId,
    required this.destinationCityId,
    this.minPrice = '0',
    this.maxPrice = '',
    this.departureDate,
    this.arrivalDate,
    required this.tripType,
  });

  @override
  State<TransportationResultScreen> createState() =>
      _TransportationResultScreenState();
}

class _TransportationResultScreenState
    extends State<TransportationResultScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _schedules = [];
  Currency? _userCurrency;
  String? _error;
  late SharedPreferences prefs;
  
  // Expose methods that TransportCard needs to access
  String? get userCurrencyId => _userCurrency?.currencyID;
  
  Future<void> createReservation(Map<String, dynamic> reservationData) {
    return _supabaseService.createReservation(reservationData);
  }

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    prefs = await SharedPreferences.getInstance();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    try {
      setState(() => _isLoading = true);

      // Get user's currency preference
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId != null) {
        _userCurrency = await _supabaseService.getUserCurrency(userId);
      } else {
        final currencies = await _supabaseService.getCurrencies();

        _userCurrency = currencies.firstWhere(
          (c) => c.currencyID == prefs.getString('CurrencyID'),
          orElse: () => currencies.first,
        );
      }

      // Fetch schedules
      final schedules = await _supabaseService.getTransportationSchedules(
        locationCityId: widget.locationCityId,
        destinationCityId: widget.destinationCityId,
        transportTypes: widget.selectedTransport,
        minPrice: widget.minPrice,
        maxPrice: widget.maxPrice,
        departureDate: widget.departureDate,
        arrivalDate: widget.arrivalDate,
        tripType: widget.tripType,
      );

      setState(() {
        _schedules = schedules;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatPrice(double priceInLE) {
    if (_userCurrency == null) {
      return '${priceInLE.toStringAsFixed(2)} LE';
    }

    final convertedPrice = _supabaseService.convertPrice(
      priceInLE,
      _userCurrency!.currencyCode,
    );
    return '${convertedPrice.toStringAsFixed(2)}${_userCurrency!.currencySymbol}';
  }

  String _formatDuration(String duration) {
    final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
    final match = regex.firstMatch(duration);

    if (match == null) return '';

    final hours = match.group(1);
    final minutes = match.group(2);
    final seconds = match.group(3);

    final parts = <String>[];
    if (hours != null) parts.add('${int.parse(hours)}h');
    if (minutes != null) parts.add('${int.parse(minutes)}m');
    if (seconds != null) parts.add('${int.parse(seconds)}s');

    return parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Transportation"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(child: Text('Error: $_error')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Transportation",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          _schedules.isEmpty
              ? const Center(child: Text('No transportation options found'))
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var transportType in widget.selectedTransport) ...[
                      if (_schedules
                          .where(
                            (schedule) =>
                                schedule['Transportation']['Name'] ==
                                transportType,
                          )
                          .isNotEmpty)
                        SectionTitle(title: transportType),
                      ..._schedules
                          .where(
                            (schedule) =>
                                schedule['Transportation']['Name'] ==
                                transportType,
                          )
                          .map((schedule) {
                            final departureTime = DateTime.parse(
                              schedule['DepartureTime'],
                            );
                            final destinationTime = DateTime.parse(
                              schedule['DestinationTime'],
                            );

                            return TransportCard(
                              title: schedule['Reservable']['EntityName'],
                              time:
                                  '${DateFormat('h:mm a').format(departureTime.toLocal())} - ${DateFormat('h:mm a').format(destinationTime.toLocal())}',
                              route:
                                  '${schedule['OriginCity']['CityCode']} - ${schedule['DestinationCity']['CityCode']}',
                              duration: _formatDuration(
                                schedule['TripDuration'],
                              ),
                              stops: schedule['TripType'],
                              price: _formatPrice(
                                schedule['Reservable']['Price'] ?? 0.0,
                              ),
                              logo: schedule['Reservable']['MainImage'],
                              schedule: schedule,
                              userCurrencyId: _userCurrency?.currencyID,
                              onCreateReservation: _supabaseService.createReservation,
                            );
                          }),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xffB57DB0),
      ),
    );
  }
}

class TransportCard extends StatelessWidget {
  final String title;
  final String time;
  final String route;
  final String duration;
  final String stops;
  final String price;
  final String? logo;
  final IconData? icon;
  final Map<String, dynamic> schedule;
  final String? userCurrencyId;
  final Future<void> Function(Map<String, dynamic>)? onCreateReservation;

  const TransportCard({
    super.key,
    required this.title,
    required this.time,
    required this.route,
    required this.duration,
    required this.stops,
    required this.price,
    required this.schedule,
    this.logo,
    this.icon,
    this.userCurrencyId,
    this.onCreateReservation,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (logo != null)
              SvgPicture.asset(
                'assets/${logo!.toLowerCase()}.svg',
                height: 60,
                width: 60,
                fit: BoxFit.contain,
              )
            else if (icon != null)
              Icon(icon, size: 40, color: Colors.black87)
            else
              const Icon(Icons.directions_bus, size: 40, color: Colors.black87),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(route),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(duration),
                      const SizedBox(width: 10),
                      Text(stops, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  price,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffB57DB0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    final authProvider = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    // Handle booking
                    final reservationData = {
                      'ReservationID': const Uuid().v4(),
                      'UserID': authProvider.user!.userID,
                      'EntityID': schedule['Reservable']['EntityID'],
                      'From': schedule['OriginCity']['CityID'],
                      'To': schedule['DestinationCity']['CityID'],
                      'EntityTypeID': 'Transportation',
                      'StartDate': schedule['DepartureTime'],
                      'EndDate': schedule['DestinationTime'],
                      'Status':
                          schedule['Reservable']['Price'] == 0
                              ? 'Confirmed'
                              : 'Pending',
                      'Rooms': 0,
                      'Adults': 1,
                      'Children': 0,
                      'Date': DateTime.now().toIso8601String(),
                      'TotalPrice': schedule['Reservable']['Price'] ?? 0.0,
                      'CurrencyID': userCurrencyId,
                    };
                    
                    if (onCreateReservation != null) {
                      onCreateReservation!(reservationData);
                    }

                    if (schedule['Reservable']['Price'] == 0) {
                      context.push(
                        '/done/Booked!/All Set!, You will receive email shortly.',
                      );
                    } else {
                      context.push('/payment', extra: reservationData);
                    }
                  },
                  child: const Text(
                    "Book",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
