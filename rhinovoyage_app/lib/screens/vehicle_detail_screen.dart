import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/catalog_service.dart';
import 'booking_engine_screen.dart';
import 'support_screen.dart';

class VehicleDetailScreen extends StatelessWidget {
  final FleetCategory vehicle;

  const VehicleDetailScreen({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final avail = vehicle.isAvailable;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Our Fleet'),
              const SizedBox(height: 10),
              Text(
                'Comfort for every mile',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 18),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    height: 210,
                    color: Colors.white,
                    padding: const EdgeInsets.all(14),
                    child: Image.asset(vehicle.localAsset, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                vehicle.displayName,
                style: AppTheme.playfair(28, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                vehicle.subtitle,
                style: AppTheme.nunito(15, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),

              // Availability & Rate Card (#ECF3ED or #FEECEB)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: avail ? AppTheme.forestTint : AppTheme.errorBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      avail
                          ? '● Available · Custom Executive Quote'
                          : '⛔ Temporarily Unavailable',
                      style: AppTheme.playfair(
                        20,
                        color: avail ? AppTheme.primaryGreen : AppTheme.errorText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${vehicle.seats} · Air-conditioned\nProfessional local chauffeur included',
                      style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'Room for the whole journey',
                style: AppTheme.playfair(24, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'Ideal for outstation travel, heritage tours and corporate commutes. Luggage capacity depends on the confirmed model and group size.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 14),
              ...vehicle.features.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          f,
                          style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 14),
              Text(
                'Your final fare covers the agreed route and inclusions. Any extra distance, waiting or applicable taxes are confirmed before settlement.',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 22),

              RhinoPrimaryButton(
                label: avail ? 'Rent this vehicle' : 'Currently Unavailable',
                onPressed: avail
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingEngineScreen(
                              selectedServiceType: 'car_rental',
                              initialVehicle: vehicle.name,
                            ),
                          ),
                        )
                    : null,
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Contact the local team',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SupportScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
