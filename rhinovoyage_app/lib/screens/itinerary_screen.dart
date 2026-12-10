import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import 'booking_engine_screen.dart';

class ItineraryScreen extends StatelessWidget {
  final TourPackage package;

  const ItineraryScreen({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Explore Northeast India'),
              const SizedBox(height: 10),
              Text(
                'Day-by-day journey.',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                '${package.title} · ${package.duration}',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              // Schematic route banner (#ECF3ED)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.forestTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.includes.join('  →  '),
                      style: AppTheme.nunito(
                        14,
                        weight: FontWeight.w600,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Curated route · ${package.vehicle} · Local chauffeur',
                      style: AppTheme.nunito(12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Day cards matching Figma 10 · Itinerary
              ...package.days.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final dayMap = entry.value as Map;
                final listItems = (dayMap['list'] as List?) ?? [];
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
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
                        'DAY ${idx.toString().padLeft(2, '0')}',
                        style: AppTheme.nunito(
                          11,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        (dayMap['title'] ?? '').toString(),
                        style: AppTheme.playfair(22, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      ...listItems.map((step) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              step.toString(),
                              style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                            ),
                          )),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 6),
              Text(
                'Timings are indicative. Meal stops are shown for planning; meal and accommodation costs depend on your confirmed package.',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),
              RhinoPrimaryButton(
                label: 'Book this package',
                onPressed: package.isAvailable
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingEngineScreen(
                              selectedServiceType: 'tour_package',
                              initialPackage: package.title,
                            ),
                          ),
                        )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
