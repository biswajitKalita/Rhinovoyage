import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'v3_screens.dart';
import 'rhino_ai_screen.dart';

/// V3 · Pro Travel App navigation shell with centered glowing "Ask Rhino AI" orb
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

  void _openRhinoAi() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RhinoAiScreen()),
    );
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
            height: 70,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    _tabItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                    _tabItem(1, Icons.grid_view_outlined, Icons.grid_view_rounded, 'Trips'),
                    const SizedBox(width: 74), // center space for Ask Rhino orb
                    _tabItem(2, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Activity'),
                    _tabItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Account'),
                  ],
                ),
                // Center elevated glowing AI orb (like "Ask Myra")
                Positioned(
                  top: -14,
                  child: GestureDetector(
                    onTap: _openRhinoAi,
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(0.35, -0.35),
                          radius: 0.95,
                          colors: [
                            Color(0xFF1ED189),
                            Color(0xFF0A7A4B),
                            Color(0xFF081F18),
                          ],
                          stops: [0.0, 0.52, 1.0],
                        ),
                        border: Border.all(
                          color: Colors.white,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x550A7A4B),
                            blurRadius: 16,
                            spreadRadius: 1,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Ask',
                            style: AppTheme.inter(
                              10,
                              weight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.92),
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rhino',
                                style: AppTheme.inter(
                                  13.5,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.05,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const Text(
                                '✦',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.white,
                                  height: 0.9,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabItem(int index, IconData icon, IconData activeIcon, String label) {
    final active = _currentIndex == index;
    final color = active ? AppTheme.v3Black : AppTheme.v3TextMuted;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? activeIcon : icon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.inter(
                11.5,
                weight: active ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
