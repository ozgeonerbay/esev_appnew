import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavBar({super.key, required this.currentIndex});

  static const _destinations = [
    _NavDestination(label: 'Ana Sayfa', icon: Icons.home_outlined, route: '/'),
    _NavDestination(
      label: 'Kurslar',
      icon: Icons.school_outlined,
      route: '/courses',
    ),
    _NavDestination(
      label: 'Etkinlikler',
      icon: Icons.event_outlined,
      route: '/events',
    ),
    _NavDestination(
      label: 'Profil',
      icon: Icons.person_outline,
      route: '/profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        if (index != currentIndex) {
          context.go(_destinations[index].route);
        }
      },
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryOrange.withValues(alpha: 0.15),
      destinations: _destinations
          .map(
            (dest) => NavigationDestination(
              icon: Icon(dest.icon),
              selectedIcon: Icon(
                dest.icon,
                color: AppColors.primaryOrange,
              ),
              label: dest.label,
            ),
          )
          .toList(),
    );
  }
}

class _NavDestination {
  final String label;
  final IconData icon;
  final String route;

  const _NavDestination({
    required this.label,
    required this.icon,
    required this.route,
  });
}
