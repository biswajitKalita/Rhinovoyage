import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'onboarding_screen.dart';
import 'login_screen.dart';
import 'main_navigation.dart';
import 'admin_dashboard_screen.dart';
import 'driver_dashboard_screen.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _checkingSession = false;

  Future<void> _onExplorePressed() async {
    if (_checkingSession) return;
    setState(() => _checkingSession = true);

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
    final user = await AuthService.getCurrentUser();

    if (!mounted) return;
    setState(() => _checkingSession = false);

    if (user != null) {
      final role = user['role'];
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
        return;
      }
      if (role == 'driver') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DriverDashboardScreen()),
        );
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
      return;
    }

    if (!hasSeenOnboarding) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryGreen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background photographic canvas
          Image.asset(
            'assets/images/figma/splash_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: AppTheme.deepForest),
          ),
          // Forest gradient shade matching Figma
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0D2117).withValues(alpha: 0.14),
                  const Color(0xFF0D2117).withValues(alpha: 0.96),
                ],
              ),
            ),
          ),
          // Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),
                  const RhinoBrandBanner(height: 144, borderRadius: 24),
                  const SizedBox(height: 24),
                  Text(
                    'Discover Northeast India’s Majestic Beauty',
                    style: AppTheme.playfair(
                      33,
                      weight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Assam’s premier luxury fleet & heritage journeys',
                    style: AppTheme.nunito(
                      16,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 28),
                  RhinoPrimaryButton(
                    label: 'Explore RhinoVoyage',
                    isLoading: _checkingSession,
                    onPressed: _onExplorePressed,
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
