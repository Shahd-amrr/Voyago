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
          builder: (context, state) => HomeScreen(
            child: const HotDeals(tabName: 'Hot Deals'),
          ),
          routes: [
            GoRoute(
              path: 'hot-deals',
              builder: (context, state) => HomeScreen(
                child: const HotDeals(tabName: 'Hot Deals'),
              ),
            ),
            GoRoute(
              path: 'packages',
              builder: (context, state) => HomeScreen(
                child: const PackagesScreen(),
              ),
            ),
            GoRoute(
              path: 'hotels',
              builder: (context, state) => HomeScreen(
                child: const HotelsScreen(),
              ),
            ),
            GoRoute(
              path: 'rental',
              builder: (context, state) => HomeScreen(
                child: RentalScreen(),
              ),
            ),
            GoRoute(
              path: 'transportation',
              builder: (context, state) => HomeScreen(
                child: const TransportationScreen(),
              ),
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
          path: '/packageDetails',
          builder: (context, state) => PackageDetailsScreen(),
        ),
      ],
    ),
  ],
);