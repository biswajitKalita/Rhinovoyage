import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import '../services/catalog_service.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'package_detail_screen.dart';
import 'vehicle_detail_screen.dart';
import 'sivasagar_spotlight_screen.dart';
import 'airport_transfer_screen.dart';
import 'booking_engine_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;

  const HomeScreen({super.key, this.onSelectTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FleetCategory> _fleet = CatalogService.defaultFleet;
  List<TourPackage> _packages = allPackages;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadLive();
  }

  Future<void> _loadLive() async {
    final results = await Future.wait([
      CatalogService.getFleetCategories(),
      CatalogService.getPackages(),
      NotificationService.getNotifications(),
    ]);
    if (!mounted) return;
    setState(() {
      _fleet = results[0] as List<FleetCategory>;
      _packages = results[1] as List<TourPackage>;
      final notifRes = results[2] as Map<String, dynamic>;
      _unreadCount = (notifRes['unreadCount'] ?? 0) is int
          ? notifRes['unreadCount'] as int
          : int.tryParse('${notifRes['unreadCount']}') ?? 0;
    });
  }

  Future<void> _openProfileOrLogin() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;
    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      ).then((_) => _loadLive());
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      ).then((_) => _loadLive());
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewFleet = _fleet.take(2).toList();
    final featuredPkgs = _packages.take(2).toList();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: _loadLive,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Brand logo + Sivasagar, Assam + Bell + Profile
                _buildTopBar(),
                const SizedBox(height: 22),

                // 2. Hero card (Sivadol sunset background)
                _buildHeroCard(),
                const SizedBox(height: 24),

                // 3. How will you explore? (4 services 2x2 grid)
                Text(
                  'How will you explore?',
                  style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _serviceTile(
                      Icons.directions_car_outlined,
                      'Car Rental →',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookingEngineScreen(
                            selectedServiceType: 'car_rental',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _serviceTile(
                      Icons.map_outlined,
                      'Tour Packages →',
                      () => widget.onSelectTab?.call(2),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _serviceTile(
                      Icons.explore_outlined,
                      'Custom Trip →',
                      () => widget.onSelectTab?.call(3),
                    ),
                    const SizedBox(width: 12),
                    _serviceTile(
                      Icons.flight_takeoff_rounded,
                      'Airport Transfer →',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AirportTransferScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 4. Travel Assurance Strip (#ECF3ED)
                _buildTravelAssurance(),
                const SizedBox(height: 24),

                // 5. Find your perfect ride (live Fleet preview)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Find your perfect ride',
                        style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => widget.onSelectTab?.call(1),
                      child: Text(
                        'View all →',
                        style: AppTheme.nunito(
                          12,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (int i = 0; i < previewFleet.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: _fleetPreviewCard(previewFleet[i])),
                    ],
                  ],
                ),
                const SizedBox(height: 26),

                // 6. Curated Northeast journeys
                Text(
                  'Curated Northeast journeys',
                  style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 14),
                ...featuredPkgs.map(_buildPackageCard),
                const SizedBox(height: 12),

                // 7. Heritage Spotlight (#1B4332)
                _buildHeritageSpotlight(),
                const SizedBox(height: 24),

                // 8. Why travel with RhinoVoyage? + Verified testimonial
                Text(
                  'Why travel with RhinoVoyage?',
                  style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sanitized premium fleet · Expert local drivers\nCustomized tours · 24/7 roadside assistance',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                Text(
                  '★★★★★  “A smooth and pleasant experience.”',
                  style: AppTheme.nunito(
                    15,
                    weight: FontWeight.w600,
                    color: AppTheme.goldText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Arup Jyoti Lahkar · Tezpur, Assam',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 148,
          height: 68,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.asset(
            'assets/images/figma/logo_brand.png',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Image.asset('assets/images/logo.png'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sivasagar, Assam',
                style: AppTheme.nunito(12, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      ).then((_) => _loadLive()),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 22,
                              color: AppTheme.primaryGreen,
                            ),
                            if (_unreadCount > 0) ...[
                              const SizedBox(width: 4),
                              Text(
                                '$_unreadCount',
                                style: AppTheme.nunito(
                                  12,
                                  weight: FontWeight.w700,
                                  color: AppTheme.errorRed,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _openProfileOrLogin,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 22,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/figma/hero_sivadol.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: const Color(0xFF08170F).withValues(alpha: 0.54),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXPLORE THE UNEXPLORED',
                  style: AppTheme.nunito(
                    10,
                    weight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Discover Northeast India’s Majestic Beauty',
                  style: AppTheme.playfair(
                    28,
                    color: Colors.white,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Assam’s premier travel partner',
                  style: AppTheme.nunito(14, color: Colors.white),
                ),
                const SizedBox(height: 14),
                RhinoPrimaryButton(
                  label: 'Explore your next journey',
                  onPressed: () => widget.onSelectTab?.call(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceTile(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderCream),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 24, color: AppTheme.primaryGreen),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppTheme.nunito(
                  15,
                  weight: FontWeight.w600,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTravelAssurance() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.forestTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _assuranceStat('100%', 'Happy Customers'),
          _assuranceStat('Verified', 'Local Drivers'),
          _assuranceStat('24/7', 'Booking Support'),
        ],
      ),
    );
  }

  Widget _assuranceStat(String numText, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            numText,
            style: AppTheme.nunito(
              15,
              weight: FontWeight.w700,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTheme.nunito(10, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _fleetPreviewCard(FleetCategory cat) {
    final avail = cat.isAvailable;
    return GestureDetector(
      onTap: () {
        if (!avail) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${cat.displayName} is temporarily unavailable. Please choose Sedan or SUV.',
              ),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VehicleDetailScreen(vehicle: cat)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderCream),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 95,
                width: double.infinity,
                child: ColorFiltered(
                  colorFilter: avail
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                      : const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0, 0, 0, 0.65, 0,
                        ]),
                  child: Image.asset(cat.localAsset, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cat.displayName,
              style: AppTheme.nunito(
                16,
                weight: FontWeight.w700,
                color: avail ? AppTheme.primaryGreen : AppTheme.textGray,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              cat.seats,
              style: AppTheme.nunito(12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              avail ? '● Available' : '● Not Available',
              style: AppTheme.nunito(
                11,
                weight: FontWeight.w700,
                color: avail ? AppTheme.primaryGreen : AppTheme.errorText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(TourPackage pkg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderCream),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: Image.asset(pkg.imageAsset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${pkg.duration} · Local driver included',
            style: AppTheme.nunito(
              12,
              weight: FontWeight.w600,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pkg.title,
            style: AppTheme.playfair(22, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            'Price finalized on executive call',
            style: AppTheme.nunito(
              14,
              weight: FontWeight.w600,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: 10),
          RhinoSecondaryButton(
            label: 'View itinerary',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PackageDetailScreen(package: pkg),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeritageSpotlight() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stories of the Ahom capital',
            style: AppTheme.playfair(24, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Discover Sivasagar’s monuments, culture and living heritage.',
            style: AppTheme.nunito(14, color: Colors.white.withValues(alpha: 0.92)),
          ),
          const SizedBox(height: 14),
          RhinoPrimaryButton(
            label: 'Explore Sivasagar',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SivasagarSpotlightScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
