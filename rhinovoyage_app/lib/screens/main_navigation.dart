import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'v3_screens.dart';

/// V3 · Pro Travel App 4-tab navigation shell matching Figma Tab bar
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
    _currentIndex = widget.initialIndex.clamp(0, 3);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index.clamp(0, 3));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onSelectTab: _switchTab),
      const V3ToursScreen(),
      const V3ActivityScreen(),
      const V3AccountScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.v3White,
          border: Border(
            top: BorderSide(color: AppTheme.v3Divider, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _tabItem(0, '⌂', 'Home'),
                _tabItem(1, '▦', 'Trips'),
                _tabItem(2, '≡', 'Activity'),
                _tabItem(3, '○', 'Account'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabItem(int index, String glyph, String label) {
    final active = _currentIndex == index;
    final color = active ? AppTheme.v3Black : AppTheme.v3TextMuted;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              glyph,
              style: AppTheme.inter(
                22,
                weight: FontWeight.w700,
                color: color,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.inter(
                12,
                weight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
