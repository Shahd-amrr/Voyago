import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:voyago/screens/hotDeals.dart';
import 'package:voyago/screens/packages.dart';
import 'home.dart';
import '../screens/profile.dart';
import '../screens/saved.dart';
import '../screens/weather.dart';
import '../screens/packageOfferDetails.dart';
import '../screens/rental.dart';
import 'homeNavigation.dart';
import 'homeTopBar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _buttomNavigatorKey = GlobalKey<NavigatorState>();
final _topNavigatorKey = GlobalKey<NavigatorState>();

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
                builder: (context, state) => const HotDeals(tabName: 'Packages'),
              ),
              GoRoute(
                path: '/home/hotels',
                builder: (context, state) => const HotDeals(tabName: 'Hotels'),
              ),
              GoRoute(
                path: '/home/rental',
                builder: (context, state) => const HotDeals(tabName: 'Rental'),
              ),
              GoRoute(
                path: '/home/transportations',
                builder: (context, state) => const HotDeals(tabName: 'Transportations'),
              ),
            ],
          ),
          // Other bottom nav sections
          GoRoute(
            path: '/saved',
            builder: (context, state) => const SavedScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/rental',
            builder: (context, state) => RentalScreen(),
          ),
        ],
      ),
    ],
  );
