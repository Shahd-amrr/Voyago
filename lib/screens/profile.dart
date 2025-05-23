import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/detailItem.dart';
import '../models/package.dart';
import '../models/hotel.dart';
import '../models/RentalProperty.dart';
import '../models/user.dart';
import '../cards/packageCard.dart';
import '../cards/hotelCard.dart';
import '../cards/propertyCard.dart';
import '../database/auth_provider.dart';
import '../database/supabase_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  TravelUser? _userData;
  List<DetailItem> _recentTrips = [];
  Map<String, dynamic> _rewards = {'totalTrips': 0, 'totalPoints': 0};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        setState(() {
          _error = 'User not logged in';
          _isLoading = false;
        });
        return;
      }

      final userData = await _supabaseService.getUserData(userId);
      final recentTrips = await _supabaseService.getRecentTrips(userId);
      final rewards = await _supabaseService.getUserRewards(userId);

      setState(() {
        _userData = userData;
        _recentTrips = recentTrips;
        _rewards = rewards;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading user data: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: Colors.black),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 50, left: 24, right: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/settings'),
                    child: Icon(
                      Icons.settings,
                      color: Colors.purple[200],
                      size: 36,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Avatar
              Center(
                child: CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.grey[200],
                  backgroundImage:
                      _userData?.profilePic != null &&
                              _userData!.profilePic.isNotEmpty
                          ? NetworkImage(_userData!.profilePic)
                          : null,
                  child:
                      _userData?.profilePic == null ||
                              _userData!.profilePic.isEmpty
                          ? Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.grey[400],
                          )
                          : null,
                ),
              ),
              const SizedBox(height: 24),
              // User Name
              Center(
                child: Text(
                  _userData?.name ?? 'User',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // User Email
              Center(
                child: Text(
                  _userData?.email ?? '',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
              const SizedBox(height: 24),
              // Rent & Edit Profile
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => context.push('/myRents'),
                    child: Column(
                      children: [
                        Icon(Icons.storefront, color: Colors.purple[300]),
                        const SizedBox(height: 4),
                        Text(
                          'Rent',
                          style: TextStyle(color: Colors.purple[300]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 32,
                    width: 1,
                    color: Colors.grey[300],
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/editProfile'),
                    child: Column(
                      children: [
                        Icon(Icons.edit, color: Colors.purple[300]),
                        const SizedBox(height: 4),
                        Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.purple[300]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Divider(thickness: 1, color: Colors.grey[300]),
              const SizedBox(height: 16),
              // Recent Trips
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Trips',
                      style: TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_recentTrips.isEmpty)
                      const Center(
                        child: Text(
                          'No recent trips found',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      )
                    else
                      ..._recentTrips.map(
                        (trip) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Builder(
                            builder: (context) {
                              if (trip is Package) {
                                return PackageCard(
                                  id: trip.id,
                                  image: trip.mainImage,
                                  title: trip.middle,
                                  top: trip.top,
                                  buttom: trip.buttom,
                                  onTap: () {
                                    context.push('/details/${trip.id}/Package');
                                  },
                                );
                              } else if (trip is Hotel) {
                                return HotelCard(
                                  id: trip.id,
                                  image: trip.mainImage,
                                  title: trip.name,
                                  subTitle: trip.address,
                                  rating: trip.rating,
                                  onTap: () {
                                    context.push('/details/${trip.id}/Hotel');
                                  },
                                );
                              } else if (trip is Property) {
                                return PropertyCard(
                                  id: trip.id,
                                  mainImage: trip.mainImage,
                                  name: trip.name,
                                  locationLink: trip.locationLink,
                                  price: trip.price,
                                  bathrooms: trip.bathrooms,
                                  bedrooms: trip.bedrooms,
                                  sleeps: trip.sleeps,
                                  rating: trip.rating,
                                  onTap: () {
                                    context.push(
                                      '/details/${trip.id}/Property',
                                    );
                                  },
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Rewards
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Rewards',
                      style: TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Trips completed: ${_rewards['totalTrips']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Points earned: ${_rewards['totalPoints']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
