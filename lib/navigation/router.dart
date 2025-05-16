import 'package:go_router/go_router.dart';
import 'home.dart';
import '../screens/allScreens.dart';
import '../screens/packages.dart';
import 'homeNavigation.dart';
import '../models/user.dart';

final GoRouter router = GoRouter(
  initialLocation: '/home/hot-deals',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return HomeNavigation(child: child);
      },
      routes: [
        GoRoute(
          path: '/welcome',
          builder: (context, state) => const WelcomeScreen(),
        ),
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
          builder: (context, state) => const ProfileOrSignIn(),
        ),
        GoRoute(
          path: '/addRent',
          builder: (context, state) => const AddRentScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: '/filters',
          builder: (context, state) => const FiltersScreen(),
        ),
        GoRoute(
          path: '/customize',
          builder: (context, state) => const CustomizationScreen(),
        ),
        GoRoute(
          path: '/suggestion',
          builder: (context, state) => const SuggestionScreen(),
        ),
        GoRoute(
          path: '/details/:id/:type',
          builder: (context, state) {
            return DetailScreen(
              itemID: state.pathParameters['id']!,
              type: state.pathParameters['type']!,
            );
          },
        ),
        GoRoute(
          path: '/booking/:id/:type',
          builder: (context, state) {
            return BookingScreen(
              itemID: state.pathParameters['id']!,
              type: state.pathParameters['type']!,
            );
          },
        ),
        GoRoute(
          path: '/confirmation/:id/:type',
          builder: (context, state) {
            return ConfirmationScreen(
              itemID: state.pathParameters['id']!,
              type: state.pathParameters['type']!,
              // user: state.extra as User,
            );
          },
        ),
        GoRoute(
          path: '/payment',
          builder: (context, state) => const PaymentScreen(),
        ),
        GoRoute(
          path: '/done/:title/:subtitle',
          builder: (context, state) {
            return DoneScreen(
              title: state.pathParameters['title']!,
              subtitle: state.pathParameters['subtitle']!,
            );
          },
        ),
        GoRoute(
          path: '/transportationResult',
          builder:
              (context, state) => TransportationResultScreen(
                selectedTransport: state.extra as List<String>,
              ),
        ),
      ],
    ),
  ],
);
