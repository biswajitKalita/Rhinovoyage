import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import 'itinerary_screen.dart';
import 'booking_engine_screen.dart';
import 'custom_trip_screen.dart';
import 'support_screen.dart';

class PackageDetailScreen extends StatefulWidget {
  final TourPackage package;

  const PackageDetailScreen({super.key, required this.package});

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadFav();
  }

  Future<void> _loadFav() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('rv_favorite_packages') ?? [];
    if (!mounted) return;
    setState(() {
      _isFavorite = favs.contains(widget.package.id) || favs.contains(widget.package.title);
    });
  }

  Future<void> _toggleFav() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('rv_favorite_packages') ?? [];
    setState(() {
      if (_isFavorite) {
        favs.remove(widget.package.id);
        favs.remove(widget.package.title);
        _isFavorite = false;
      } else {
        if (!favs.contains(widget.package.id)) favs.add(widget.package.id);
        _isFavorite = true;
      }
    });
    await prefs.setStringList('rv_favorite_packages', favs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorite ? 'Saved to your Favorites!' : 'Removed from Favorites.',
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;
    final avail = pkg.isAvailable;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RhinoBreadcrumbBack(label: 'Explore Northeast India'),
                    const SizedBox(height: 10),
                    Text(
                      pkg.title,
                      style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${pkg.duration} · ${pkg.region} · ${pkg.badge}',
                      style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 16),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        pkg.imageAsset,
                        width: double.infinity,
                        height: 215,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: _toggleFav,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  _isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: _isFavorite
                                      ? AppTheme.errorRed
                                      : AppTheme.primaryGreen,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _isFavorite ? 'Saved' : 'Save package',
                                  style: AppTheme.nunito(
                                    13,
                                    weight: FontWeight.w600,
                                    color: AppTheme.primaryGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${pkg.title} (${pkg.duration}) — RhinoVoyage Curated Circuit',
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Text(
                                'Share',
                                style: AppTheme.nunito(
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.ios_share_rounded,
                                size: 16,
                                color: AppTheme.primaryGreen,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Starting Rate Card
                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            avail
                                ? 'Custom Executive Quote'
                                : 'Currently Unavailable',
                            style: AppTheme.playfair(
                              22,
                              color: avail ? AppTheme.primaryGreen : AppTheme.errorText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Vehicle included: ${pkg.vehicle}',
                            style: AppTheme.nunito(
                              14,
                              weight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No upfront payment required. Our executive will call you after booking to discuss itinerary options and confirm your trip price.',
                            style: AppTheme.nunito(12, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // A journey thoughtfully planned (#ECF3ED)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.forestTint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A journey, thoughtfully planned',
                            style: AppTheme.playfair(21, color: AppTheme.primaryGreen),
                          ),
                          const SizedBox(height: 10),
                          ...pkg.days.take(2).map((d) {
                            final dayMap = d as Map;
                            final listItems = (dayMap['list'] as List?)?.take(3).join(' · ') ?? '';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '${dayMap['day']} · ${dayMap['title']}\n$listItems',
                                style: AppTheme.nunito(13, color: AppTheme.textSecondary),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    RhinoSecondaryButton(
                      label: 'View day-by-day itinerary',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ItineraryScreen(package: pkg),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What\'s included',
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          ...pkg.includes.map((inc) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '• $inc',
                                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                                ),
                              )),
                          const SizedBox(height: 4),
                          Text(
                            'Private vehicle, professional local driver, fuel, parking and tolls for the agreed circuit.',
                            style: AppTheme.nunito(13, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Not included',
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Monument entry tickets, personal meals and tips.',
                            style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stay & vehicle choices',
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ask for Standard, Deluxe or Premium accommodation. Stay costs and meal plans depend on your confirmed quote.',
                            style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Before you go',
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Carry a valid photo ID. Check visiting hours and any permits with your local team. October–March is a comfortable season to explore.',
                            style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cancellation & refunds',
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '7+ days before departure: full deposit refund · 3–7 days: 50% refund · Within 72 hours: non-refundable.',
                            style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      '★★★★★  Warm welcomes. Lasting memories.',
                      style: AppTheme.nunito(
                        14,
                        weight: FontWeight.w700,
                        color: AppTheme.goldText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '“A smooth and pleasant experience.”\nArup Jyoti Lahkar · Tezpur, Assam',
                      style: AppTheme.nunito(13, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 18),

                    RhinoSecondaryButton(
                      label: 'Customize this trip',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomTripScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    RhinoSecondaryButton(
                      label: 'Ask the local team',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SupportScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky bottom action bar matching Figma 09 · Package detail
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppTheme.borderCream)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Custom quote finalized on executive call',
                    style: AppTheme.nunito(
                      12,
                      weight: FontWeight.w700,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RhinoPrimaryButton(
                    label: avail ? 'Book this package' : 'Currently Unavailable',
                    onPressed: avail
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingEngineScreen(
                                  selectedServiceType: 'tour_package',
                                  initialPackage: pkg.title,
                                ),
                              ),
                            )
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderCream),
      ),
      child: child,
    );
  }
}
