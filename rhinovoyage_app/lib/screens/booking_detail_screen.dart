import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import 'invoice_screen.dart';
import 'cancel_booking_screen.dart';
import 'support_screen.dart';

class BookingDetailScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final id = (booking['id'] ?? booking['_id'] ?? '').toString();
    final ref = id.length > 10 ? id.substring(0, 10).toUpperCase() : id.toUpperCase();
    final status = (booking['status'] ?? 'Pending').toString();
    final title = (booking['packageName'] ?? booking['vehicle'] ?? 'Trip Request').toString();
    final date = (booking['pickupDate'] ?? 'TBD').toString();
    final returnDate = (booking['returnDate'] ?? '').toString();
    final pickup = (booking['pickupLocation'] ?? '').toString();
    final drop = (booking['dropLocation'] ?? '').toString();
    final driver = (booking['driverName'] ?? booking['assignedDriver'] ?? '').toString();
    final driverPhone = (booking['driverPhone'] ?? '').toString();
    final carNumber = (booking['carNumber'] ?? booking['assignedCar'] ?? '').toString();

    final isApproved = status == 'Approved' || status == 'On Road' || status == 'Completed';
    final isOnRoad = status == 'On Road' || status == 'Completed';
    final isCompleted = status == 'Completed';
    final isCancelled = status == 'Cancelled';
    final rawPrice = booking['confirmedPrice'] ?? booking['totalAmount'] ?? booking['invoice']?['totalAmount'];
    final numPrice = rawPrice is num ? rawPrice.toDouble() : double.tryParse('$rawPrice') ?? 0;
    final hasPrice = numPrice > 0;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Your Journeys'),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppTheme.playfair(28, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Booking $ref · $date${returnDate.isNotEmpty ? ' to $returnDate' : ''}',
                style: AppTheme.nunito(13, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),

              // Status Banner (#ECF3ED or #FEECEB)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isCancelled ? AppTheme.errorBg : AppTheme.forestTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.toUpperCase(),
                      style: AppTheme.nunito(
                        11,
                        weight: FontWeight.w700,
                        color: isCancelled ? AppTheme.errorText : AppTheme.primaryGreen,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCompleted
                          ? 'Your journey is complete!'
                          : isCancelled
                              ? 'This booking request was cancelled'
                              : isApproved
                                  ? 'Your journey is confirmed'
                                  : 'Your request is with our local team',
                      style: AppTheme.playfair(
                        22,
                        color: isCancelled ? AppTheme.errorText : AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isCancelled
                          ? 'Contact support if you would like to rebook your trip.'
                          : 'Updates appear in My Trips first, followed by an email to your registered address.',
                      style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Live Progress Checklist
              if (!isCancelled)
                Container(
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
                      _checkRow('Request received', true),
                      const SizedBox(height: 10),
                      _checkRow('Approved / Confirmed', isApproved),
                      const SizedBox(height: 10),
                      _checkRow('On Road', isOnRoad),
                      const SizedBox(height: 10),
                      _checkRow('Completed', isCompleted),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Journey at a glance
              Container(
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
                    Text(
                      'Your journey at a glance',
                      style: AppTheme.playfair(21, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Pickup: $date${booking['pickupTime'] != null ? ' · ${booking['pickupTime']}' : ''}\n'
                      '${pickup.isNotEmpty || drop.isNotEmpty ? 'Route: $pickup → $drop\n' : ''}'
                      'Vehicle: ${booking['vehicle'] ?? 'Confirmed on dispatch'}\n'
                      'Details: ${booking['details'] ?? ''}',
                      style: AppTheme.nunito(
                        13,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Executive-Confirmed Price Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: hasPrice ? AppTheme.forestTint : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: hasPrice ? AppTheme.primaryGreen.withValues(alpha: 0.25) : AppTheme.borderCream,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPrice ? 'Confirmed Trip Price' : 'Executive Price Discussion',
                      style: AppTheme.playfair(
                        21,
                        color: hasPrice ? AppTheme.primaryGreen : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (hasPrice)
                      Text(
                        '₹${numPrice.toStringAsFixed(0)}',
                        style: AppTheme.nunito(
                          24,
                          weight: FontWeight.w800,
                          color: AppTheme.primaryGreen,
                        ),
                      )
                    else
                      Text(
                        'Our executive will call you shortly to discuss and finalize the trip price. Once confirmed, the agreed fare will appear right here.',
                        style: AppTheme.nunito(13, color: AppTheme.textSecondary, height: 1.5),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Chauffeur / Vehicle Box
              Container(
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
                    Text(
                      driver.isNotEmpty
                          ? 'Assigned Chauffeur & Vehicle'
                          : 'Chauffeur assignment pending',
                      style: AppTheme.playfair(21, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      driver.isNotEmpty
                          ? 'Chauffeur: $driver\n'
                              '${driverPhone.isNotEmpty ? 'Contact: $driverPhone\n' : ''}'
                              '${carNumber.isNotEmpty ? 'Vehicle Reg: $carNumber' : ''}'
                          : 'Your chauffeur’s name, contact phone and verified car registration will appear here once dispatched.',
                      style: AppTheme.nunito(14, color: AppTheme.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                'Invoices become available after trip completion and payment clearance, usually within 24 hours.',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 16),

              if (isCompleted) ...[
                RhinoPrimaryButton(
                  label: 'View digital invoice',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => InvoiceScreen(bookingId: id)),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              RhinoSecondaryButton(
                label: 'Contact support',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SupportScreen()),
                ),
              ),

              if (!isCompleted && !isCancelled) ...[
                const SizedBox(height: 12),
                RhinoSecondaryButton(
                  label: 'Cancel this request',
                  borderColor: AppTheme.errorBg,
                  textColor: AppTheme.errorText,
                  onPressed: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CancelBookingScreen(booking: booking),
                      ),
                    );
                    if (changed == true && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _checkRow(String label, bool done) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 18,
          color: done ? AppTheme.primaryGreen : AppTheme.textMuted,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTheme.nunito(
            14,
            weight: done ? FontWeight.w700 : FontWeight.w500,
            color: done ? AppTheme.primaryGreen : AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
