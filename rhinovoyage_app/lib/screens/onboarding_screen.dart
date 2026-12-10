import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'login_screen.dart';

class _OnboardingSlide {
  final String image;
  final String photoOverline;
  final String photoCaption;
  final String stepEyebrow;
  final String titleLine1;
  final String titleLine2;
  final String subtitleLine1;
  final String subtitleLine2;
  final String ctaLabel;

  const _OnboardingSlide({
    required this.image,
    required this.photoOverline,
    required this.photoCaption,
    required this.stepEyebrow,
    required this.titleLine1,
    required this.titleLine2,
    required this.subtitleLine1,
    required this.subtitleLine2,
    required this.ctaLabel,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      image: 'assets/images/figma/onboarding_1_majuli.png',
      photoOverline: '26.95° N, 94.17° E',
      photoCaption: 'Majuli · Where time flows gently',
      stepEyebrow: '01 / 03   THE NORTHEAST IS CALLING',
      titleLine1: 'Explore the',
      titleLine2: 'Unexplored',
      subtitleLine1: 'Wild grasslands, river islands and stories',
      subtitleLine2: 'you’ll carry home. Find your Northeast.',
      ctaLabel: 'Next',
    ),
    _OnboardingSlide(
      image: 'assets/images/figma/onboarding_2_drivers.png',
      photoOverline: 'YOUR JOURNEY. THEIR HOMELAND.',
      photoCaption: 'Local knowledge · Northeast warmth',
      stepEyebrow: '02 / 03   JOURNEYS WITH A LOCAL SOUL',
      titleLine1: 'Local Drivers Who',
      titleLine2: 'Are Your Guides',
      subtitleLine1: 'More than a ride. Travel with people who',
      subtitleLine2: 'know the roads, and the stories behind them.',
      ctaLabel: 'Next',
    ),
    _OnboardingSlide(
      image: 'assets/images/figma/onboarding_3_updates.png',
      photoOverline: 'PERSONAL TRAVEL, JUST A TAP AWAY.',
      photoCaption: 'Real people · Thoughtful journeys',
      stepEyebrow: '03 / 03   LESS PLANNING. MORE LIVING.',
      titleLine1: 'Book in minutes.',
      titleLine2: 'Stay in the know.',
      subtitleLine1: 'Get confirmation in My Trips and email.',
      subtitleLine2: 'A local team. Every detail, taken care of.',
      ctaLabel: 'Let’s explore',
    ),
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _handleNext() {
    if (_pageIndex < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_pageIndex];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                itemBuilder: (context, index) {
                  final s = _slides[index];
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Full bleed top photograph with shade + Skip pill
                        SizedBox(
                          width: double.infinity,
                          height: 410,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(s.image, fit: BoxFit.cover),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      const Color(0xFF082414).withValues(alpha: 0.68),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: MediaQuery.of(context).padding.top + 12,
                                right: 20,
                                child: GestureDetector(
                                  onTap: _finishOnboarding,
                                  child: Container(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Skip',
                                      style: AppTheme.nunito(
                                        12,
                                        weight: FontWeight.w700,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 24,
                                right: 24,
                                bottom: 20,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.photoOverline,
                                      style: AppTheme.nunito(
                                        10,
                                        weight: FontWeight.w600,
                                        color: Colors.white.withValues(alpha: 0.9),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.photoCaption,
                                      style: AppTheme.nunito(
                                        13,
                                        weight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.stepEyebrow,
                                style: AppTheme.nunito(
                                  10,
                                  weight: FontWeight.w700,
                                  color: AppTheme.primaryGreen,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${s.titleLine1}\n${s.titleLine2}',
                                style: AppTheme.playfair(
                                  index == 0 ? 34 : 30,
                                  weight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                  height: 1.28,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '${s.subtitleLine1}\n${s.subtitleLine2}',
                                style: AppTheme.nunito(
                                  14,
                                  color: AppTheme.textMuted,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Progress indicators + Primary CTA button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(_slides.length, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppTheme.primaryGreen
                              : const Color(0xFFCDD5C8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  RhinoPrimaryButton(
                    label: slide.ctaLabel,
                    onPressed: _handleNext,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
