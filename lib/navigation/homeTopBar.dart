import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeTabBar extends StatelessWidget {
  HomeTabBar({Key? key}) : super(key: key);

  final List<(String path, String label)> _tabs = [
    ('/home/hot-deals', 'Hot Deals'),
    ('/home/packages', 'Packages'),
    ('/home/hotels', 'Hotels'),
    ('/home/rental', 'Rental'),
    ('/home/transportation', 'Transportation'),
  ];

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            _tabs.map((tab) {
              final isSelected = currentPath == tab.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 24.0),
                child: GestureDetector(
                  onTap: () => context.go(tab.$1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tab.$2,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color:
                              isSelected
                                  ? primaryColor
                                  : primaryColor.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isSelected)
                        Container(
                          height: 3,
                          width: 24,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
