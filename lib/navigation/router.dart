import 'package:auto_route/auto_route.dart';
import '../screens/home.dart';
import 'homeNavigation.dart';
import '../screens/profile.dart';
import '../screens/saved.dart';
import '../screens/weather.dart';
import '../screens/packageOfferDetails.dart';

part 'router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter  {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      initial: true,
      path: '/',
      page: HomeNavigationRoute.page,
      children: [
            AutoRoute(path: 'home', page: HomeRoute.page, initial: true),
            AutoRoute(path: 'weather', page: WeatherRoute.page),
            AutoRoute(path: 'saved', page: SavedRoute.page),
            AutoRoute(path: 'profile', page: ProfileRoute.page),
          ],
    ),
    AutoRoute(path: '/packageOfferDetails', page: PackageOfferDetailsRoute.page),
  ];
}