import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/admin_service.dart';

class CancelBookingScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  const CancelBookingScreen({super.key, required this.booking});

  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  String _selectedReason = 'My travel dates have changed';
  final _noteController = TextEditingController();
  bool _submitting = false;

  static const List<String> _reasons = [
    'My travel dates have changed',
    'I’m no longer travelling',
    'I booked by mistake',
    'Other reason',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _confirmCancel() async {
    setState(() => _submitting = true);
    final id = (widget.booking['id'] ?? widget.booking['_id'] ?? '').toString();
    final res = await AdminService.updateBookingStatus(id, 'Cancelled');
    if (!mounted) return;
    setState(() => _submitting = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking cancelled. Updated in My Trips & email.'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ??
                'Cancellation request noted. Our team will update My Trips & email shortly.',
          ),
        ),
      );
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = (widget.booking['id'] ?? 'RV-BOOKING').toString().toUpperCase();
    final title = (widget.booking['packageName'] ?? widget.booking['vehicle'] ?? 'Trip').toString();
    final date = (widget.booking['pickupDate'] ?? '').toString();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RhinoBreadcrumbBack(label: 'Booking $id'),
              const SizedBox(height: 10),
              Text(
                'Need to change your plans?',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                '$title · $date',
                style: AppTheme.nunito(14, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),

              Text(
                'Tell us why you’re cancelling',
                style: AppTheme.playfair(22, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 12),

              ..._reasons.map((r) {
                final selected = _selectedReason == r;
                return GestureDetector(
                  onTap: () => setState(() => _selectedReason = r),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.forestTint : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppTheme.primaryGreen : AppTheme.borderCream,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            r,
                            style: AppTheme.nunito(
                              14,
                              weight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 12),
              RhinoLabeledField(
                label: 'ANYTHING ELSE? · OPTIONAL',
                controller: _noteController,
                hint: 'Add a note for the local team',
                maxLines: 3,
              ),
              const SizedBox(height: 18),

              const RhinoAssuranceBanner(
                title: 'Know before you cancel',
                body:
                    '7+ days before: full deposit refund\n'
                    '3–7 days before: 50% deposit refund\n'
                    'Within 72 hours: deposit non-refundable\n\n'
                    'Your applicable refund is calculated from your trip date and payment record.',
                usePlayfairTitle: true,
              ),
              const SizedBox(height: 20),

              RhinoPrimaryButton(
                label: 'Confirm cancellation',
                isLoading: _submitting,
                onPressed: _confirmCancel,
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Keep my booking',
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
