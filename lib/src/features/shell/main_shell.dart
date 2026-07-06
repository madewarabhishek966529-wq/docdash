import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../state/notification_provider.dart';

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
    '/notifications',
    '/messages',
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

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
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
                  label: 'Appoint.',
                  isSelected: routeIndex == 2,
                  onTap: () => _onDestinationSelected(2),
                ),
                Consumer<NotificationProvider>(
                  builder: (_, notifProvider, __) => _NavItem(
                    icon: Icons.notifications_rounded,
                    outlineIcon: Icons.notifications_outlined,
                    label: 'Notify',
                    isSelected: routeIndex == 3,
                    badge: notifProvider.unreadCount,
                    onTap: () => _onDestinationSelected(3),
                  ),
                ),
                _NavItem(
                  icon: Icons.message_rounded,
                  outlineIcon: Icons.message_outlined,
                  label: 'Messages',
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
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outlineIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.blue.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? icon : outlineIcon,
                  color: isSelected ? AppColors.blue : AppColors.textLight,
                  size: 24,
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          badge > 9 ? '9+' : '$badge',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTextStyles.captionText.copyWith(
                color: isSelected ? AppColors.blue : AppColors.textLight,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
