import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/v3_components.dart';
import 'main_navigation.dart';

/// V3 · Pro Travel App confirmation screen matching Figma frame "07 Sent"
class BookingSentScreen extends StatelessWidget {
  final Map<String, dynamic> booking;
  final String summaryTitle;
  final String dateRange;
  final String travelersText;

  const BookingSentScreen({
    super.key,
    required this.booking,
    required this.summaryTitle,
    required this.dateRange,
    required this.travelersText,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Text(
                '✓',
                textAlign: TextAlign.center,
                style: AppTheme.inter(
                  88,
                  weight: FontWeight.w700,
                  color: AppTheme.v3Green,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Request sent',
                textAlign: TextAlign.center,
                style: AppTheme.inter(
                  28,
                  weight: FontWeight.w700,
                  color: AppTheme.v3Black,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'We’ll confirm within 30 minutes.',
                textAlign: TextAlign.center,
                style: AppTheme.inter(
                  16,
                  color: AppTheme.v3TextSecondary,
                ),
              ),
              const Spacer(flex: 3),
              V3PrimaryButton(
                label: 'Track booking',
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainNavigation(initialIndex: 2),
                  ),
                  (route) => false,
                ),
              ),
              const SizedBox(height: 12),
              V3SecondaryButton(
                label: 'Back to home',
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainNavigation(initialIndex: 0),
                  ),
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
