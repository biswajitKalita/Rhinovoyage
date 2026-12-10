import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'main_navigation.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  void _copyNotice(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: AppTheme.primaryGreen),
    );
  }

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
              const RhinoBreadcrumbBack(label: 'RhinoVoyage'),
              const SizedBox(height: 10),
              Text(
                'A real team, right here',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Local people. Thoughtful support. 24/7 booking assistance.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              // Looking for a booking update (#ECF3ED)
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
                      'Looking for a booking update?',
                      style: AppTheme.playfair(20, color: AppTheme.primaryGreen),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check My Trips and your registered email. Our team reviews requests and confirms within 30 minutes.',
                      style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    RhinoSecondaryButton(
                      label: 'Open My Trips',
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MainNavigation(initialIndex: 4),
                        ),
                        (route) => false,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _card(
                title: 'Send us a note',
                body: 'info@rhinovoyage.com',
                action: RhinoPrimaryButton(
                  label: 'Email RhinoVoyage',
                  onPressed: () => _copyNotice(context, 'Official email: info@rhinovoyage.com'),
                ),
              ),
              const SizedBox(height: 14),

              _card(
                title: 'Call our local team',
                body: '+91 9864820229\n+91 9954253585',
              ),
              const SizedBox(height: 14),

              _card(
                title: 'Visit us in Sivasagar',
                body: 'LKB Road, Amulapatty\nSivasagar, Assam 785640',
                action: RhinoSecondaryButton(
                  label: 'Sivasagar Heritage Office',
                  onPressed: () => _copyNotice(context, 'LKB Road, Amulapatty, Sivasagar, Assam 785640'),
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Other ways to connect',
                style: AppTheme.playfair(22, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 10),
              RhinoSecondaryButton(
                label: 'WhatsApp support · +91 9864820229',
                onPressed: () => _copyNotice(context, 'Support desk: +91 9864820229'),
              ),
              const SizedBox(height: 8),
              Text(
                'WhatsApp is a support channel. Booking updates and invoices arrive in My Trips and email.',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Instagram · @rhinovoyage',
                onPressed: () => _copyNotice(context, 'Follow @rhinovoyage on Instagram'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required String title, required String body, Widget? action}) {
    return Container(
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
          Text(title, style: AppTheme.playfair(20, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(body, style: AppTheme.nunito(14, color: AppTheme.primaryGreen, height: 1.5)),
          if (action != null) ...[
            const SizedBox(height: 14),
            action,
          ],
        ],
      ),
    );
  }
}
