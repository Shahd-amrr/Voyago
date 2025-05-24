import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/supabase_service.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import '../models/currency.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, Object?> reservation;

  const PaymentScreen({super.key, required this.reservation});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedPaymentMethod = 'Cash';
  final SupabaseService _supabaseService = SupabaseService();
  List<Map<String, dynamic>> paymentMethods = [];
  bool isLoading = false;
  Currency? _userCurrency;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
    _loadUserCurrency();
  }

  Future<void> _loadUserCurrency() async {
    _userCurrency = await _getCurrency(context);
    setState(() {});
  }

  Future<Currency?> _getCurrency(BuildContext context) async {
    final supabaseService = SupabaseService();
    final prefs = await SharedPreferences.getInstance();
    final userId =
        Provider.of<AuthProvider>(context, listen: false).user?.userID;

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

  Future<void> _loadPaymentMethods() async {
    try {
      final methods = await _supabaseService.getPaymentMethods();
      setState(() {
        paymentMethods = methods;
      });
    } catch (e) {
      print('Error loading payment methods: $e');
    }
  }

  void _showPaymentMethodDescription(String methodName, String description) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(methodName),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processPayment() async {
    setState(() {
      isLoading = true;
    });

    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) throw Exception('User not authenticated');

      final selectedMethod = paymentMethods.firstWhere(
        (method) => method['PaymentName'] == selectedPaymentMethod,
        orElse: () => paymentMethods.first,
      );

      await _supabaseService.createPayment(
        userId: userId,
        reservationId: widget.reservation['ReservationID'] as String,
        currencyId: widget.reservation['CurrencyID'] as String,
        paymentMethodId: selectedMethod['PaymentMethodID'] as String,
        amount: (widget.reservation['TotalPrice'] as num).toDouble(),
      );

      if (!mounted) return;

      // Navigate to done screen
      context.push('/done/Booked!/All Set!, You will receive email shortly.');
    } catch (e) {
      print('Error processing payment: $e');
      if (!mounted) return;

      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Payment Error'),
            content: Text('Failed to process payment: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const Text(
                    'Payment',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      size: 28,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Choose Payment Method Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose Payment Method',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Payment Method Options
                    ...paymentMethods.map((method) {
                      final methodName = method['PaymentName'] as String;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedPaymentMethod = methodName;
                            });
                            if (methodName == 'InstaPay') {
                              _showPaymentMethodDescription(
                                methodName,
                                method['Description'] as String,
                              );
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  selectedPaymentMethod == methodName
                                      ? const Color(0xFFB794F6)
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: const Color(0xFFB794F6),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        selectedPaymentMethod == methodName
                                            ? Colors.white
                                            : Colors.transparent,
                                    border: Border.all(
                                      color:
                                          selectedPaymentMethod == methodName
                                              ? Colors.white
                                              : const Color(0xFFB794F6),
                                      width: 2,
                                    ),
                                  ),
                                  child:
                                      selectedPaymentMethod == methodName
                                          ? const Icon(
                                            Icons.circle,
                                            size: 12,
                                            color: Color(0xFFB794F6),
                                          )
                                          : null,
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  methodName,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color:
                                        selectedPaymentMethod == methodName
                                            ? Colors.white
                                            : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),

            // Pay Button
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB794F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child:
                      isLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : Text(
                            'Pay ${_getPaymentAmount()}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPaymentAmount() {
    if (widget.reservation.containsKey('totalPrice')) {
      return '${NumberFormat.decimalPattern().format(_supabaseService.convertPrice(widget.reservation['totalPrice'] as double, _userCurrency?.currencyCode ?? ''))} ${_userCurrency?.currencySymbol ?? "E"}';
    }
    return '0 E';
  }
}
