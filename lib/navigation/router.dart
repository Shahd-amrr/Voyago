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
        // Home section with nested tabs
        ShellRoute(
          builder: (context, state, child) {
            return HomeScreen(child: child);
          },
          routes: [
            GoRoute(
              path: '/home/hot-deals',
              builder: (context, state) => const HotDeals(tabName: 'Hot Deals'),
            ),
            GoRoute(
              path: '/home/packages',
              builder: (context, state) => const PackagesScreen(),
            ),
            GoRoute(
              path: '/home/hotels',
              builder: (context, state) => const HotelsScreen(),
            ),
            GoRoute(
              path: '/home/rental',
              builder: (context, state) => RentalScreen(),
            ),
            GoRoute(
              path: '/home/transportation',
              builder: (context, state) => const TransportationScreen(),
            ),
          ],
        ),
        // Other bottom nav sections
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
