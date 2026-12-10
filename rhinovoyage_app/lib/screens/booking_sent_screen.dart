import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'main_navigation.dart';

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
    final bookingId = (booking['id'] ?? booking['_id'] ?? 'RV-PENDING').toString();
    final refCode = bookingId.length > 10
        ? bookingId.substring(0, 10).toUpperCase()
        : bookingId.toUpperCase();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBrandBanner(height: 120, borderRadius: 24),
              const SizedBox(height: 20),
              Text(
                'Request sent.\nOur executive will call you shortly.',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary, height: 1.25),
              ),
              const SizedBox(height: 12),
              Text(
                'Track updates in your App Dashboard & email.',
                style: AppTheme.nunito(
                  17,
                  weight: FontWeight.w600,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 18),

              const RhinoAssuranceBanner(
                title: 'Price discussed on call with our executive',
                body:
                    'Our local executive will call you shortly to discuss your requirements and finalize the fare. Once confirmed, the agreed price will appear in your My Trips dashboard and email.',
                usePlayfairTitle: true,
              ),
              const SizedBox(height: 18),

              // Pending request summary card (No upfront price shown)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderCream),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$refCode · PENDING EXECUTIVE CALL',
                      style: AppTheme.nunito(
                        12,
                        weight: FontWeight.w700,
                        color: AppTheme.primaryGreen,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      summaryTitle,
                      style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$dateRange · $travelersText\nTrip Price: Pending discussion with executive (appears in My Trips once confirmed)',
                      style: AppTheme.nunito(
                        14,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              RhinoPrimaryButton(
                label: 'View My Trips',
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainNavigation(initialIndex: 4),
                  ),
                  (route) => false,
                ),
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Back to Explore',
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
