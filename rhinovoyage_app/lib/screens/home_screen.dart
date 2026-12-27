import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'v3_screens.dart';
import 'rhino_ai_screen.dart';

/// V3 · Pro Travel App Home screen matching Figma frame "02 Home"
class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onSelectTab;

  const HomeScreen({super.key, this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RhinoAiScreen()),
        ),
        backgroundColor: AppTheme.v3SplashGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: Text(
          'Rhino AI',
          style: AppTheme.inter(
            13.5,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search pill: "⌕  Where to?"
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const V3WhereToScreen()),
                ),
                child: Container(
                  width: double.infinity,
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppTheme.v3Surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '⌕  Where to?',
                    style: AppTheme.inter(
                      18,
                      weight: FontWeight.w600,
                      color: AppTheme.v3Black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4 quick service tiles: Car, Tours, Custom, School & office
              Row(
                children: [
                  Expanded(
                    child: _ServiceTile(
                      label: 'Car',
                      assetPath: 'assets/images/figma/fleet_suv.png',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const V3WhereToScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ServiceTile(
                      label: 'Tours',
                      assetPath: 'assets/images/figma/dest_assam.png',
                      onTap: () => onSelectTab?.call(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ServiceTile(
                      label: 'Custom',
                      assetPath: 'assets/images/packages/meghalaya.jpg',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const V3CustomTourScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ServiceTile(
                      label: 'School & office',
                      assetPath: 'assets/images/figma/fleet_bus.png',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const V3SchoolOfficeScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Featured Sivasagar Spotlight Banner (editorial luxury style)
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const V3SivasagarScreen()),
                ),
                child: Container(
                  width: double.infinity,
                  height: 215,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x260D2B1E),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/sivadol.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Container(color: AppTheme.v3MapTint),
                        ),
                        // Smooth cinematic gradient scrim
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.42, 1.0],
                              colors: [
                                Color(0x18000000),
                                Color(0x10000000),
                                Color(0xD60C1A13),
                              ],
                            ),
                          ),
                        ),
                        // Top-left frosted badge
                        Positioned(
                          left: 16,
                          top: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x66111111),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'HERITAGE SPOTLIGHT',
                              style: AppTheme.inter(
                                10,
                                weight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                        // Bottom editorial title + circular CTA button
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Sivasagar, the Ahom capital',
                                      style: AppTheme.inter(
                                        19,
                                        weight: FontWeight.w700,
                                        color: Colors.white,
                                        height: 1.18,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rang Ghar · Shiva Dol · Talatal Ghar',
                                      style: AppTheme.inter(
                                        12,
                                        weight: FontWeight.w500,
                                        color: Colors.white.withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                  color: AppTheme.v3Black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Popular trips header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Popular trips',
                    style: AppTheme.inter(20, weight: FontWeight.w700),
                  ),
                  GestureDetector(
                    onTap: () => onSelectTab?.call(1),
                    child: Text(
                      'See all →',
                      style: AppTheme.inter(
                        13,
                        weight: FontWeight.w600,
                        color: AppTheme.v3Green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Rich 2-column grid of all 8 Northeast India popular trips
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kV3Packages.length - 1, // Assam through Tripura
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (ctx, i) {
                  final pkg = kV3Packages[i + 1];
                  return _PopularTripCard(
                    label: pkg.state,
                    subtitle: '${pkg.duration} · from ${pkg.price}',
                    assetPath: pkg.image,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => V3TourDetailScreen(package: pkg),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Trust footer
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const V3ReviewsScreen()),
                ),
                child: Text(
                  '★★★★★  Verified local drivers · 24/7 support',
                  style: AppTheme.inter(
                    13,
                    color: AppTheme.v3TextSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final String label;
  final String assetPath;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.label,
    required this.assetPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 98,
        padding: const EdgeInsets.fromLTRB(7, 8, 7, 6),
        decoration: BoxDecoration(
          color: AppTheme.v3Surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 54,
                width: double.infinity,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: AppTheme.v3MapTint),
                ),
              ),
            ),
            const Spacer(),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.inter(
                10.5,
                weight: FontWeight.w600,
                color: AppTheme.v3Black,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularTripCard extends StatelessWidget {
  final String label;
  final String? subtitle;
  final String assetPath;
  final VoidCallback onTap;

  const _PopularTripCard({
    required this.label,
    this.subtitle,
    required this.assetPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: double.infinity,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: AppTheme.v3MapTint),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.inter(
              15,
              weight: FontWeight.w700,
              color: AppTheme.v3Black,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.inter(
                11.5,
                color: AppTheme.v3TextSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
