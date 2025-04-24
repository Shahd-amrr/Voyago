import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'home.dart';
import '../screens/hotDeals.dart';
import '../screens/packages.dart';
import '../screens/hotels.dart';
import '../screens/rental.dart';
import '../screens/transportation.dart';
import '../screens/saved.dart';
import '../screens/weather.dart';
import '../screens/profile.dart';
import '../screens/packageDetails.dart';
import 'homeNavigation.dart';
import '../models/package.dart';

List<Package> dummyPackages = [
  Package(
    id: "p1",
    destination: "Bali",
    country: "Indonesia",
    imageUrl:
        "https://whitedeserttour.com/wp-content/uploads/2021/12/IMG_20211201_144023.jpg",
    days: 7,
    nights: 6,
    price: 1599.99,
    agencyName: "Paradise Travels",
    inclusions: ["Flights", "5-star Hotel", "Daily Breakfast"],
    itinerary: ["Day 1: Arrival", "Day 2: Beach Tour"],
  ),
  Package(
    id: "p2",
    destination: "Paris",
    country: "France",
    imageUrl:
        "https://ma.visamiddleeast.com/dam/VCOM/regional/cemea/generic-cemea/travel-with-visa/destinations/paris/marquee-travel-paris-800x450.jpg",
    days: 5,
    nights: 4,
    price: 2299.50,
    agencyName: "GoTripseg",
    inclusions: ["Cruise Tour", "Luxury Villa", "Airport Transfers"],
  ),
];

final GoRouter router = GoRouter(
  initialLocation: '/home/hot-deals',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return HomeNavigation(child: child);
      },
      routes: [
        // Home with its tab bar
        GoRoute(
          path: '/home',
          builder:
              (context, state) =>
                  HomeScreen(child: const HotDeals(tabName: 'Hot Deals')),
          routes: [
            GoRoute(
              path: 'hot-deals',
              builder:
                  (context, state) =>
                      HomeScreen(child: const HotDeals(tabName: 'Hot Deals')),
            ),
            GoRoute(
              path: 'packages',
              builder:
                  (context, state) => HomeScreen(child: const PackagesScreen()),
            ),
            GoRoute(
              path: 'hotels',
              builder:
                  (context, state) => HomeScreen(child: const HotelsScreen()),
            ),
            GoRoute(
              path: 'rental',
              builder:
                  (context, state) => HomeScreen(child: const RentalScreen()),
            ),
            GoRoute(
              path: 'transportation',
              builder:
                  (context, state) =>
                      HomeScreen(child: const TransportationScreen()),
            ),
          ],
        ),

        // Other bottom nav sections - direct routes
        GoRoute(
          path: '/saved',
          builder: (context, state) => const SavedScreen(),
        ),
        GoRoute(
          path: '/weather',
          builder: (context, state) => const WeatherScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/packageDetails/:packageId',
          builder: (context, state) {
            final packageId = state.pathParameters['packageId']!;
            final package = dummyPackages.firstWhere(
              (p) => p.id == packageId,
              orElse:
                  () => Package(
                    id: 'invalid',
                    destination: '',
                    country: '',
                    imageUrl: '',
                    days: 0,
                    nights: 0,
                    price: 0,
                    agencyName: '',
                  ), // Fallback invalid package
            );

            return PackageDetailScreen(
              package: package.id != 'invalid' ? package : null,
            );
          },
        ),
      ],
    ),
  ],
);
