import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class HomeNavigation extends StatefulWidget {
  final Widget child;

  const HomeNavigation({Key? key, required this.child}) : super(key: key);

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int _currentIndex = 0;

  static final List<(String path, String label, IconData icon)> _tabs = [
    ('/home/hot-deals', 'Home', Icons.home),
    ('/saved', 'Saved', Icons.favorite_border),
    ('/weather', 'Weather', Icons.cloud),
    ('/profile', 'Profile', Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Theme.of(context).appBarTheme.actionsIconTheme?.color,
        //type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          _currentIndex = index;
          context.go(_tabs[index].$1);
        },
        items:
            _tabs
                .map(
                  (tab) => BottomNavigationBarItem(
                    icon: Icon(tab.$3),
                    label: tab.$2,
                  ),
                )
                .toList(),
      ),
    );
  }
}
