import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'router.dart';
import '../theme.dart';
// Your theme colors here

class HomeNavigationScreen extends StatelessWidget {
  const HomeNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        HomeRoute(),
        WeatherRoute(),
        SavedRoute(),
        ProfileRoute(),
      ],
      transitionBuilder: (context, child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);

        return Scaffold(
          body: child,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: tabsRouter.activeIndex,
            onTap: tabsRouter.setActiveIndex,
            selectedItemColor:  Theme.of(context).colorScheme.primary,
            unselectedItemColor: const Color(0xFF9B59B6).withOpacity(0.4),
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Weather'),
              BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Saved'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}
