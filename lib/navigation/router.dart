import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'home.dart';
import '../screens/allScreens.dart';
import '../screens/packages.dart';
import '../models/rentalProperty.dart';
import 'homeNavigation.dart';

final GoRouter router = GoRouter(
  initialLocation: '/home/hot-deals',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return HomeNavigation(child: child);
      },
      routes: [
        GoRoute(path: '/', redirect: (_, __) => '/home/hot-deals'),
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
          builder: (context, state) {
            final extraData = state.extra as Map<String, dynamic>?;
            if (extraData == null) {
              return ProfileOrSignIn();
            }
            return ProfileOrSignIn(
              reservation: extraData['reservation'] as Map<String, Object?>?,
              extra: extraData['extra'] as Map<String, dynamic>?,
            );
          },
        ),
      ],
    ),
    // Authentication routes outside ShellRoute
    GoRoute(
      path: '/signIn',
      builder: (context, state) {
        final extraData = state.extra as Map<String, dynamic>?;
        return SignInScreen(
          reservation: extraData!['reservation'] as Map<String, Object?>?,
          extra: extraData!['extra'] as Map<String, dynamic>?,
        );
      },
    ),
    GoRoute(path: '/signUp', builder: (context, state) => SignUpScreen()),
    GoRoute(
      path: '/resetPassword',
      builder: (context, state) => ResetPasswordScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) {
        final token = state.uri.queryParameters['token'];
        return VerifyEmailScreen(token: token ?? '');
      },
    ),
    // Other routes
    GoRoute(
      path: '/search',
      builder:
          (context, state) =>
              SearchScreen(filters: state.extra as Map<String, dynamic>?),
    ),
    GoRoute(
      path: '/filters',
      builder:
          (context, state) => FiltersScreen(
            initialFilters: state.extra as Map<String, dynamic>?,
          ),
    ),
    GoRoute(
      path: '/customize',
      builder: (context, state) => const CustomizationScreen(),
    ),
    GoRoute(
      path: '/suggestion',
      builder: (context, state) {
        final selections = state.extra as Map<String, dynamic>;
        return SuggestionScreen(selections: selections);
      },
    ),
    GoRoute(
      path: '/details/:id/:type',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final type = state.pathParameters['type']!;
        return ChangeNotifierProvider(
          create: (_) => DetailScreenNotifier()..updateDetails(id, type),
          child: DetailScreen(itemID: id, type: type),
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
      path: '/confirmation',
      builder: (context, state) {
        final extraData = state.extra as Map<String, dynamic>;
        return ConfirmationScreen(
          reservation: extraData['reservation'] as Map<String, Object?>,
          extra: extraData['extra'] as Map<String, dynamic>,
        );
      },
    ),
    GoRoute(
      path: '/payment',
      builder:
          (context, state) =>
              PaymentScreen(reservation: state.extra as Map<String, Object?>),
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
      builder: (context, state) {
        final params = state.extra as Map<String, dynamic>;
        return TransportationResultScreen(
          selectedTransport: params['selectedTransport'] as List<String>,
          locationCityId: params['locationCityId'] as String,
          destinationCityId: params['destinationCityId'] as String,
          minPrice: params['minPrice'] as String,
          maxPrice: params['maxPrice'] as String,
          departureDate: params['departureDate'] as DateTime?,
          arrivalDate: params['arrivalDate'] as DateTime?,
          tripType: params['tripType'] as String,
        );
      },
    ),
    GoRoute(path: '/addRent', builder: (context, state) => AddRentScreen(property: state.extra as Property?)),
    GoRoute(
      path: '/editProfile',
      builder: (context, state) => EditProfileScreen(),
    ),
    GoRoute(path: '/myRents', builder: (context, state) => MyRentsScreen()),
    GoRoute(path: '/newPassword', builder: (context, state) => NewPasswordScreen()),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => NotificationsScreen(),
    ),
    GoRoute(
      path: '/passwordSecurity',
      builder: (context, state) => PasswordSecurityScreen(),
    ),
    GoRoute(
      path: '/preferences',
      builder: (context, state) => PreferencesScreen(),
    ),
    GoRoute(path: '/settings', builder: (context, state) => SettingsScreen()),
    GoRoute(path: '/verify', builder: (context, state) => VerificationScreen()),
  ],
);
