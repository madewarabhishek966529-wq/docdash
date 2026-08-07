import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _routes = [
    '/home',
    '/search',
    '/appointments',
    '/records',
    '/profile',
  ];

  void _onDestinationSelected(int index) {
    context.go(_routes[index]);
  }

  String get _currentRoute => GoRouterState.of(context).matchedLocation;

  int _indexFromRoute(String route) {
    for (int i = 0; i < _routes.length; i++) {
      if (route.startsWith(_routes[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final routeIndex = _indexFromRoute(_currentRoute);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black45 : AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  outlineIcon: Icons.home_outlined,
                  label: 'Home',
                  isSelected: routeIndex == 0,
                  onTap: () => _onDestinationSelected(0),
                ),
                _NavItem(
                  icon: Icons.search_rounded,
                  outlineIcon: Icons.search_outlined,
                  label: 'Search',
                  isSelected: routeIndex == 1,
                  onTap: () => _onDestinationSelected(1),
                ),
                _NavItem(
                  icon: Icons.calendar_month_rounded,
                  outlineIcon: Icons.calendar_month_outlined,
                  label: 'Appts',
                  isSelected: routeIndex == 2,
                  onTap: () => _onDestinationSelected(2),
                ),
                _NavItem(
                  icon: Icons.folder_shared_rounded,
                  outlineIcon: Icons.folder_shared_outlined,
                  label: 'Records',
                  isSelected: routeIndex == 3,
                  onTap: () => _onDestinationSelected(3),
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  outlineIcon: Icons.person_outlined,
                  label: 'Profile',
                  isSelected: routeIndex == 4,
                  onTap: () => _onDestinationSelected(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlineIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outlineIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final inactiveColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : outlineIcon,
              color: isSelected ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
