import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'terms_screen.dart';
import 'privacy_screen.dart';
import 'support_screen.dart';

class LegalHubScreen extends StatelessWidget {
  const LegalHubScreen({super.key});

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
                'Travel with confidence',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Clear policies for every step of your journey.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              _policyCard(
                context,
                'Cancellation Policy',
                'Understand cancellation windows and rescheduling.',
                () => _openDoc(
                  context,
                  'Cancellation Policy',
                  '• 7+ days before departure: 100% full deposit refund.\n'
                      '• 3 to 7 days before departure: 50% deposit refund.\n'
                      '• Within 72 hours of trip start: deposit non-refundable.\n\n'
                      'To request cancellation or rescheduling, use Cancel Booking inside My Trips or email info@rhinovoyage.com.',
                ),
              ),
              _policyCard(
                context,
                'Privacy Policy',
                'How your account and travel details are handled.',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                ),
              ),
              _policyCard(
                context,
                'Terms of Service',
                'Booking approval, travel responsibilities and payments.',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TermsScreen()),
                ),
              ),
              _policyCard(
                context,
                'Refund Policy',
                'Eligibility, processing times and support.',
                () => _openDoc(
                  context,
                  'Refund Policy',
                  'Approved refunds are processed back to your original payment method (UPI / Bank Transfer) within 5–7 business days after verification.',
                ),
              ),
              _policyCard(
                context,
                'GST / Billing',
                'Business details, invoices and payment settlement.',
                () => _openDoc(
                  context,
                  'GST & Billing Policy',
                  'RhinoVoyage generates digital tax invoices for every completed trip. Receipt copies are sent to your registered email address and available inside My Trips within 24 hours of trip completion and payment settlement.',
                ),
              ),

              const SizedBox(height: 8),
              Text(
                'Policies updated Dec 2026',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 14),
              RhinoSecondaryButton(
                label: 'Ask our support team',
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

  Widget _policyCard(
    BuildContext context,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  title,
                  style: AppTheme.playfair(21, color: AppTheme.primaryGreen),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16, color: AppTheme.primaryGreen),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AppTheme.nunito(14, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _openDoc(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTheme.playfair(24, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),
            Text(content, style: AppTheme.nunito(14, color: AppTheme.textSecondary, height: 1.5)),
            const SizedBox(height: 18),
            RhinoPrimaryButton(
              label: 'Close',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
