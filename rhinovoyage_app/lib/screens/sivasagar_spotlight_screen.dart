import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import 'package_detail_screen.dart';

class SivasagarSpotlightScreen extends StatelessWidget {
  const SivasagarSpotlightScreen({super.key});

  static const List<Map<String, String>> _monuments = [
    {
      'title': 'Rang Ghar',
      'desc': 'Rang Ghar, Asia’s oldest amphitheatre, tells the story of the Ahom royal court.',
    },
    {
      'title': 'Talatal Ghar',
      'desc': 'Explore the multi-storied palace and its underground legacy.',
    },
    {
      'title': 'Shiva Dol',
      'desc': 'Shiva Dol, India’s tallest Shiva temple, stands beside the tranquil Sivasagar Tank.',
    },
    {
      'title': 'Burial Maidams',
      'desc': 'Encounter the royal burial mounds at Charaideo.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final sivasagarPkg = allPackages.firstWhere(
      (p) => p.title.toLowerCase().contains('sivasagar'),
      orElse: () => allPackages.first,
    );

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Heritage Spotlight'),
              const SizedBox(height: 10),
              Text(
                'Sivasagar, the Ahom capital',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'A royal past. A living culture.',
                style: AppTheme.nunito(14, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/figma/hero_sivadol.png',
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Walk through six centuries of history',
                style: AppTheme.playfair(24, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'Explore the monuments, sacred spaces and enduring traditions of Assam’s Ahom capital with a local driver who knows the stories behind the stone.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),
              ..._monuments.map((m) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderCream),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              m['title']!,
                              style: AppTheme.playfair(21, color: AppTheme.primaryGreen),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: AppTheme.primaryGreen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          m['desc']!,
                          style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 10),
              RhinoPrimaryButton(
                label: 'Explore Sivasagar Heritage Trail',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PackageDetailScreen(package: sivasagarPkg),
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
