import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/detailItem.dart';
import '../models/hotel.dart';
import '../models/package.dart';
import '../models/currency.dart';
import '../database/auth_provider.dart';
import '../database/supabase_service.dart';
import 'package:voyago/theme.dart';


class BookingScreen extends StatefulWidget {
  final String itemID;
  final String type;

  const BookingScreen({super.key, required this.itemID, required this.type});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  Currency? _userCurrency;

  final SupabaseService _supabaseService = SupabaseService();

  // Calendar state
  DateTime _focusedDay = DateTime.now();
  DateTime _checkInDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _checkOutDate;
  late int days;

  // Other state variables
  int _selectedHotelIndex = 0;
  int _rooms = 1;
  int _adults = 2;
  int _children = 1;
  List<Hotel> _hotelOptions = [];
  DetailItem? _item;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItemDetails();
  }

  Future<void> _loadItemDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    Future<Currency?> getCurrency(BuildContext context) async {
      final supabaseService = SupabaseService();
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.userID;
      final prefs = await SharedPreferences.getInstance();

      if (userId != null) {
        return await supabaseService.getUserCurrency(userId);
      } else {
        final currencies = await supabaseService.getCurrencies();
        return currencies.firstWhere(
          (c) => c.currencyID == prefs.getString('CurrencyID'),
          orElse: () => currencies.first,
        );
      }
    }

    _userCurrency = await getCurrency(context);

    try {
      DetailItem? item;
      switch (widget.type) {
        case 'Package':
          item = await _supabaseService.getPackage(widget.itemID);
          if (item is Package) {
            days = item.days;
            _checkOutDate = _checkInDate.add(Duration(days: days));
            // Load hotel options specific to this package
            _hotelOptions = await _supabaseService.getPackageHotelOptions(
              widget.itemID,
            );
          }
          break;
        case 'Hotel':
          item = await _supabaseService.getHotel(widget.itemID);
          days = 1;
          _checkOutDate = null;
          break;
        case 'Property':
          item = await _supabaseService.getProperty(widget.itemID);
          days = 1;
          _checkOutDate = null;
          break;
      }

      if (mounted) {
        setState(() {
          _item = item;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load item details: $e';
          _isLoading = false;
        });
      }
    }
  }

  double get _totalPrice {
    if (_item == null) return 0.0;

    if (widget.type == 'Package') {
      if (_hotelOptions.isEmpty) {
        return _item!.price * _rooms;
      }
      final basePrice = _hotelOptions[_selectedHotelIndex].price;
      return basePrice * _rooms * days;
    } else {
      return _item!.price * _rooms * days;
    }
  }

  Future<void> _createReservation() async {
    _checkOutDate = _checkOutDate ?? DateTime.now();

    if (_item == null) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!_checkInDate.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in date must be in the future')),
      );
      return;
    }
    if (_checkOutDate != null &&
        _checkOutDate!.isBefore(_checkInDate.add(const Duration(days: 1)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-out date must be after check-in')),
      );
      return;
    }

    final reservationData = {
      'ReservationID': const Uuid().v4(),
      'UserID': '',
      'EntityID': widget.itemID,
      'From': _item!.city,
      'To':
          widget.type == "Package"
              ? (_item! as Package).destinationCity
              : _item!.city,
      'EntityTypeID': widget.type,
      'StartDate': _checkInDate,
      'EndDate': _checkOutDate,
      'Status': _totalPrice == 0 ? 'Confirmed' : 'Pending',
      'Rooms': _rooms,
      'Adults': _adults,
      'Children': _children,
      'Date': DateTime.now().toIso8601String(),
      'TotalPrice': _totalPrice,
      'CurrencyID': _userCurrency?.currencyID,
    };

    final extra = {
      if (_item is Package) 'hotel': _hotelOptions[_selectedHotelIndex].name,
      'name': _item!.name,
      'provider': _item!.provider,
    };

    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to make a reservation')),
      );
      context.push(
        '/signIn',
        extra: {'reservation': reservationData, 'extra': extra},
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (mounted) {
        context.push(
          '/confirmation',
          extra: {'reservation': reservationData, 'extra': extra},
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create reservation: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadItemDetails,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_item == null) {
      return const Scaffold(body: Center(child: Text('Item not found')));
    }
    final supabaseService = SupabaseService();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Choose the Date',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 28),
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'When do you want to travel?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime(DateTime.now().year + 2),
                focusedDay: _focusedDay,
                rangeStartDay: _checkInDate,
                rangeEndDay: _checkOutDate,
                rangeSelectionMode: RangeSelectionMode.toggledOn,
                onDaySelected: (selectedDay, focusedDay) {
                  if (_checkOutDate != null) {
                    setState(() {
                      _checkInDate = selectedDay;
                      if (widget.type == "Package") {
                        _checkOutDate = selectedDay.add(Duration(days: days));
                      } else {
                        _checkOutDate = null;
                      }
                    });
                  } else if (selectedDay.isAfter(_checkInDate)) {
                    setState(() {
                      if (widget.type == "Package") {
                        _checkInDate = selectedDay;
                        _checkOutDate = selectedDay.add(Duration(days: days));
                      } else {
                        _checkOutDate = selectedDay;
                      }
                    });
                  } else {
                    setState(() {
                      _checkInDate = selectedDay;
                      _checkOutDate = null;
                    });
                  }
                  _focusedDay = focusedDay;
                },
                calendarStyle: CalendarStyle(
                  rangeStartDecoration: BoxDecoration(
                    color:AppColors.thistle ,
                    shape: BoxShape.circle,
                  ),
                  rangeEndDecoration: BoxDecoration(
                    color: AppColors.thistle,
                    shape: BoxShape.circle,
                  ),
                  withinRangeDecoration: BoxDecoration(
                    color: AppColors.thistle,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Colors.blue[100],
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: AppColors.plum,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right,
                    color: AppColors.plum,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (widget.type == "Package" && _hotelOptions.isNotEmpty) ...[
                const Text(
                  'Which hotel do you want to stay in?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ...List.generate(_hotelOptions.length, (index) {
                  final hotel = _hotelOptions[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedHotelIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _selectedHotelIndex == index
                                ? AppColors.thistle
                                : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey[300]!, width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    _selectedHotelIndex == index
                                        ? AppColors.plum!
                                        : Colors.grey[400]!,
                                width: 2,
                              ),
                              color:
                                  _selectedHotelIndex == index
                                      ? AppColors.plum
                                      : Colors.white,
                            ),
                            child:
                                _selectedHotelIndex == index
                                    ? const Center(
                                      child: Icon(
                                        Icons.circle,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    )
                                    : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hotel.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        _selectedHotelIndex == index
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                  ),
                                ),
                                Text(
                                  '${NumberFormat.decimalPattern().format(supabaseService.convertPrice(hotel.price, _userCurrency?.currencyCode ?? ''))} ${_userCurrency?.currencySymbol ?? "E"}/night',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],

              if (widget.type != "Property") ...[
                const Text(
                  'How Many?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildQuantitySelector('Rooms', _rooms, 1, 5, (value) {
                  setState(() {
                    _rooms = value;
                  });
                }),
                const SizedBox(height: 12),
                _buildQuantitySelector('Adults', _adults, 1, _rooms * 3, (
                  value,
                ) {
                  setState(() {
                    _adults = value;
                  });
                }),
                const SizedBox(height: 12),
                _buildQuantitySelector('Children', _children, 0, _adults * 2, (
                  value,
                ) {
                  setState(() {
                    _children = value;
                  });
                }),
                const SizedBox(height: 24),
              ],

              Row(
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${NumberFormat.decimalPattern().format(supabaseService.convertPrice(_totalPrice, _userCurrency?.currencyCode ?? ''))} ${_userCurrency?.currencySymbol ?? "E"}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createReservation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.plum,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child:
                      _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Next', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantitySelector(
    String label,
    int value,
    int minValue,
    int maxValue,
    Function(int) onChanged,
  ) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.thistle!),
          ),
          child: IconButton(
            icon: Icon(Icons.add, size: 20, color:AppColors.plum),
            padding: EdgeInsets.zero,
            onPressed: value < maxValue ? () => onChanged(value + 1) : null,
          ),
        ),
        Container(
          width: 40,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            value.toString(),
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.plum!),
          ),
          child: IconButton(
            icon: Icon(Icons.remove, size: 20, color: AppColors.plum),
            padding: EdgeInsets.zero,
            onPressed: value > minValue ? () => onChanged(value - 1) : null,
          ),
        ),
      ],
    );
  }
}
