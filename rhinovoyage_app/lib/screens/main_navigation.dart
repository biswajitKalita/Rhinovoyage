import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'fleet_screen.dart';
import 'explore_screen.dart';
import 'custom_trip_screen.dart';
import 'bookings_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({super.key, this.initialIndex = 0});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index.clamp(0, 4));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(onSelectTab: _switchTab),
      const FleetScreen(),
      const ExploreScreen(),
      const CustomTripScreen(),
      BookingsScreen(onSelectTab: _switchTab),
    ];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppTheme.borderCream, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Explore'),
                _navItem(1, Icons.directions_car_outlined, Icons.directions_car_rounded, 'Fleet'),
                _navItem(2, Icons.map_outlined, Icons.map_rounded, 'Packages'),
                _navItem(3, Icons.explore_outlined, Icons.explore_rounded, 'Custom'),
                _navItem(4, Icons.luggage_outlined, Icons.luggage_rounded, 'My Trips'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final selected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppTheme.peachActive : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: selected ? AppTheme.primaryGreen : AppTheme.textMuted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.nunito(
                  10,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.primaryGreen : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
