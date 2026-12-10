import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import '../services/catalog_service.dart';
import 'package_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<TourPackage> _packages = allPackages;
  String _selectedRegion = 'All Regions';
  bool _loading = true;

  static const List<String> _regions = [
    'All Regions',
    'Assam',
    'Meghalaya',
    'Arunachal',
    'Nagaland',
    'Sikkim',
    'Mizoram',
    'Manipur',
    'Tripura',
  ];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPackages() async {
    setState(() => _loading = true);
    final items = await CatalogService.getPackages();
    if (!mounted) return;
    setState(() {
      _packages = items;
      _loading = false;
    });
  }

  List<TourPackage> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    return _packages.where((p) {
      final matchesRegion = _selectedRegion == 'All Regions' ||
          p.region.toLowerCase() == _selectedRegion.toLowerCase();
      final matchesSearch = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.region.toLowerCase().contains(q) ||
          p.badge.toLowerCase().contains(q) ||
          p.includes.any((inc) => inc.toLowerCase().contains(q));
      return matchesRegion && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final topFeatured = items.take(3).toList();
    final moreCircuits = items.length > 3 ? items.sublist(3) : <TourPackage>[];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: _loadPackages,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXPLORE NORTHEAST INDIA',
                  style: AppTheme.nunito(
                    11,
                    weight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find your next escape',
                  style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nine curated circuits. Local stories, extraordinary places.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: AppTheme.nunito(14, color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search destinations or experiences',
                    hintStyle: AppTheme.nunito(14, color: AppTheme.textMuted),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.primaryGreen,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.borderCream),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.borderCream),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primaryGreen),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Peach Region Filter Strip matching Figma 07 · Explore packages
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.peachActive,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _regions.map((r) {
                      final active = _selectedRegion == r;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedRegion = r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: active ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            r,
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
                const SizedBox(height: 20),

                if (_loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                    ),
                  )
                else if (items.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderCream),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'No matching packages found',
                          style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Try clearing your search or selecting All Regions.',
                          style: AppTheme.nunito(13, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  )
                else ...[
                  ...topFeatured.map(_buildFeaturedPackageCard),
                  if (moreCircuits.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'More Northeast circuits',
                      style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 14),
                    ...moreCircuits.map(_buildCompactCircuitCard),
                  ],
                ],

                const SizedBox(height: 12),
                Text(
                  'Submit a booking request without upfront payment. Our executive will call you to discuss and confirm your trip price.',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedPackageCard(TourPackage pkg) {
    final avail = pkg.isAvailable;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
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
              height: 170,
              width: double.infinity,
              child: Image.asset(pkg.imageAsset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${pkg.duration} · ${pkg.region} · ${pkg.vehicle}',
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
            avail ? 'Price finalized on executive call' : 'Temporarily Unavailable',
            style: AppTheme.nunito(
              14,
              weight: FontWeight.w600,
              color: avail ? AppTheme.primaryGreen : AppTheme.errorText,
            ),
          ),
          const SizedBox(height: 12),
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

  Widget _buildCompactCircuitCard(TourPackage pkg) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PackageDetailScreen(package: pkg)),
      ),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderCream),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${pkg.duration} · ${pkg.region}',
              style: AppTheme.nunito(11, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 4),
            Text(
              pkg.title,
              style: AppTheme.playfair(20, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Quote discussed on executive call',
              style: AppTheme.nunito(
                13,
                weight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'View itinerary →',
              style: AppTheme.nunito(
                13,
                weight: FontWeight.w700,
                color: AppTheme.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
