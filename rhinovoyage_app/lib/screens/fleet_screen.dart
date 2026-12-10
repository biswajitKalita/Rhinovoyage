import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/catalog_service.dart';
import 'vehicle_detail_screen.dart';
import 'airport_transfer_screen.dart';

class FleetScreen extends StatefulWidget {
  const FleetScreen({super.key});

  @override
  State<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends State<FleetScreen> {
  List<FleetCategory> _fleet = CatalogService.defaultFleet;
  String _selectedFilter = 'All vehicles';
  bool _loading = true;

  static const List<String> _filters = ['All vehicles', 'Sedan', 'SUV', 'Bus'];

  @override
  void initState() {
    super.initState();
    _loadFleet();
  }

  Future<void> _loadFleet() async {
    setState(() => _loading = true);
    final items = await CatalogService.getFleetCategories();
    if (!mounted) return;
    setState(() {
      _fleet = items;
      _loading = false;
    });
  }

  List<FleetCategory> get _filteredFleet {
    if (_selectedFilter == 'All vehicles') return _fleet;
    return _fleet.where((c) {
      final f = _selectedFilter.toLowerCase();
      return c.key.toLowerCase().contains(f) ||
          c.displayName.toLowerCase().contains(f);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: _loadFleet,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OUR FLEET',
                  style: AppTheme.nunito(
                    11,
                    weight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your ride. Your pace.',
                  style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Professional local chauffeurs. Comfortable journeys across Northeast India.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),

                // Peach filter strip matching Figma 15 · Fleet list
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.peachActive,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters.map((f) {
                        final active = _selectedFilter == f;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = f),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: active ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              f,
                              style: AppTheme.nunito(
                                12,
                                weight: active ? FontWeight.w700 : FontWeight.w500,
                                color: active
                                    ? AppTheme.primaryGreen
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Availability and starting rates sync live with our dispatch desk.',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 18),

                if (_loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                    ),
                  )
                else
                  ..._filteredFleet.map(_buildFleetCard),

                const SizedBox(height: 8),
                // Airport Transfers Banner Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.forestTint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need a City or Airport Transfer?',
                        style: AppTheme.playfair(20, color: AppTheme.primaryGreen),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Direct executive pickups from Guwahati (GAU), Dibrugarh & Jorhat airports.',
                        style: AppTheme.nunito(13, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      RhinoSecondaryButton(
                        label: 'Book Airport Transfer',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AirportTransferScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'No hidden fees. Review the agreed inclusions, any extras and applicable taxes before confirming.',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFleetCard(FleetCategory cat) {
    final avail = cat.isAvailable;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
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
            cat.key.toUpperCase(),
            style: AppTheme.nunito(
              11,
              weight: FontWeight.w700,
              color: avail ? AppTheme.primaryGreen : AppTheme.textGray,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 145,
                child: ColorFiltered(
                  colorFilter: avail
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                      : const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0, 0, 0, 0.5, 0,
                        ]),
                  child: Image.asset(cat.localAsset, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            cat.displayName,
            style: AppTheme.playfair(
              24,
              color: avail ? AppTheme.textPrimary : AppTheme.textGray,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            cat.subtitle,
            style: AppTheme.nunito(
              13,
              color: avail ? AppTheme.textSecondary : AppTheme.textGray,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${cat.seats} · Local chauffeur · AC',
            style: AppTheme.nunito(
              12,
              color: avail ? AppTheme.textMuted : AppTheme.textGray,
            ),
          ),
          const SizedBox(height: 12),

          // Status Pill (#EAF1E8 Available or #FEECEB Temporarily Unavailable)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: avail ? AppTheme.forestSelected : AppTheme.errorBg,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              avail ? '●  Available' : 'Temporarily Unavailable',
              style: AppTheme.nunito(
                12,
                weight: FontWeight.w700,
                color: avail ? AppTheme.kitGreen : AppTheme.errorText,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            avail ? 'Custom fare · Discussed on executive call' : 'Quote unavailable',
            style: AppTheme.nunito(
              13,
              weight: FontWeight.w600,
              color: avail ? AppTheme.textSecondary : AppTheme.textGray,
            ),
          ),
          const SizedBox(height: 12),

          if (avail)
            RhinoPrimaryButton(
              label: 'View vehicle',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VehicleDetailScreen(vehicle: cat),
                ),
              ),
            )
          else
            Text(
              'NOT AVAILABLE · Booking disabled',
              style: AppTheme.nunito(
                12,
                weight: FontWeight.w700,
                color: AppTheme.errorText,
              ),
            ),
        ],
      ),
    );
  }
}
