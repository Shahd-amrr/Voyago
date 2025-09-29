import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeNavigation extends StatefulWidget {
  final Widget child;

  const HomeNavigation({super.key, required this.child});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int _currentIndex = 0;

  static final List<
    ({String path, String label, IconData icon, IconData selectedIcon})
  >
  _tabs = [
    (
      path: '/home/hot-deals',
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    (
      path: '/saved',
      label: 'Wish list',
      icon: Icons.favorite_border,
      selectedIcon: Icons.favorite,
    ),
    // (
    //   path: '/weather',
    //   label: 'Weather',
    //   icon: Icons.cloud_outlined,
    //   selectedIcon: Icons.cloud,
    // ),
    (
      path: '/profile',
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor:
            Theme.of(context).appBarTheme.actionsIconTheme?.color,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          context.go(_tabs[index].path);
        },
        items:
            _tabs
                .asMap()
                .entries
                .map(
                  (entry) => BottomNavigationBarItem(
                    icon: Icon(
                      _currentIndex == entry.key
                          ? entry.value.selectedIcon
                          : entry.value.icon,
                    ),
                    label: entry.value.label,
                  ),
                )
                .toList(),
      ),
    );
  }
}
