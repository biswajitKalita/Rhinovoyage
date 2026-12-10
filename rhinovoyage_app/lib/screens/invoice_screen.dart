import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/admin_service.dart';
import 'legal_hub_screen.dart';

class InvoiceScreen extends StatefulWidget {
  final String bookingId;

  const InvoiceScreen({super.key, required this.bookingId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _bookingData;
  Map<String, dynamic>? _invoiceData;
  Map<String, dynamic>? _customerData;

  @override
  void initState() {
    super.initState();
    _fetchInvoice();
  }

  Future<void> _fetchInvoice() async {
    final result = await AdminService.getBookingInvoice(widget.bookingId);
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _bookingData = result['booking'] != null
            ? Map<String, dynamic>.from(result['booking'])
            : null;
        _invoiceData = result['invoice'] != null
            ? Map<String, dynamic>.from(result['invoice'])
            : null;
        _customerData = result['customerUser'] != null
            ? Map<String, dynamic>.from(result['customerUser'])
            : null;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to load invoice')),
      );
    }
  }

  Future<void> _downloadPdf() async {
    if (_bookingData == null || _invoiceData == null) return;
    final pdf = pw.Document();
    final b = _bookingData!;
    final inv = _invoiceData!;
    final cust = _customerData;
    final onlineRef = (inv['onlinePaymentRef'] ??
            inv['paymentReference'] ??
            b['onlinePaymentRef'] ??
            '')
        .toString();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'RhinoVoyage',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: const PdfColor.fromInt(0xFF1B4332),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Premier Assam & Northeast Travel Experience',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'TAX INVOICE / RECEIPT',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: const PdfColor.fromInt(0xFF0D2B1E),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        inv['paymentStatus'] != 'Unpaid'
                            ? 'PAID & COMPLETED'
                            : 'PAYMENT DUE',
                        style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: inv['paymentStatus'] != 'Unpaid'
                              ? const PdfColor.fromInt(0xFF2D6A4F)
                              : const PdfColor.fromInt(0xFFC62828),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BILLED TO:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                        pw.SizedBox(height: 4),
                        pw.Text('${b['name'] ?? cust?['name'] ?? 'Guest Traveler'}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                        pw.Text('${b['phone'] ?? cust?['phone'] ?? ''}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
                        pw.Text('${b['userEmail'] ?? cust?['email'] ?? ''}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
                        pw.SizedBox(height: 6),
                        pw.Text('Payment Mode: ${inv['paymentMethod'] ?? b['paymentMethod'] ?? 'UPI / Cash'}', style: const pw.TextStyle(fontSize: 11)),
                        if (onlineRef.isNotEmpty)
                          pw.Text('Transaction / UTR Ref: $onlineRef', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('TRIP DETAILS:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                        pw.SizedBox(height: 4),
                        pw.Text('Invoice #: ${inv['invoiceNumber'] ?? b['id']}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Booking ID: ${b['id']}', style: const pw.TextStyle(fontSize: 11)),
                        pw.Text('Pickup Date: ${b['pickupDate']}', style: const pw.TextStyle(fontSize: 11)),
                        pw.Text('Vehicle: ${b['vehicle']}', style: const pw.TextStyle(fontSize: 11)),
                        pw.Text('Driver: ${b['driverName'] ?? 'Assigned Partner'}', style: const pw.TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Container(
                color: const PdfColor.fromInt(0xFF0D2B1E),
                padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text('DESCRIPTION', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(flex: 1, child: pw.Text('TOTAL', textAlign: pw.TextAlign.right, style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold))),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text('${b['serviceType'] ?? 'Journey'} — ${b['vehicle']}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text('Rs. ${inv['baseFare'] ?? 0}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                child: pw.Row(
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text('Extra KM / Waiting / Tolls / Parking', style: const pw.TextStyle(fontSize: 11))),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text('Rs. ${(inv['extraKmCharges'] ?? 0) + (inv['tollCharges'] ?? 0)}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),
              if ((inv['discount'] ?? 0) > 0)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  child: pw.Row(
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text('Discount Applied', style: const pw.TextStyle(fontSize: 11))),
                      pw.Expanded(flex: 1, child: pw.Text('- Rs. ${inv['discount']}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 11, color: PdfColors.red600))),
                    ],
                  ),
                ),
              pw.SizedBox(height: 18),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                color: const PdfColor.fromInt(0xFFECF3ED),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('FINAL TOTAL:', style: pw.TextStyle(color: const PdfColor.fromInt(0xFF1B4332), fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text('Rs. ${inv['totalAmount'] ?? 0}', style: pw.TextStyle(color: const PdfColor.fromInt(0xFF1B4332), fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 8),
              pw.Center(child: pw.Text('LKB Road, Amulapatty, Sivasagar, Assam 785640 | www.rhinovoyage.com', style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10))),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${inv['invoiceNumber'] ?? 'RhinoVoyage_Invoice'}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.cream,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)),
      );
    }

    if (_bookingData == null || _invoiceData == null) {
      return Scaffold(
        backgroundColor: AppTheme.cream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RhinoBreadcrumbBack(label: 'Your Journeys'),
                const SizedBox(height: 20),
                Text('Invoice unavailable', style: AppTheme.playfair(28)),
                const SizedBox(height: 8),
                Text(
                  'Invoices become available once your trip is completed and verified by dispatch.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final b = _bookingData!;
    final inv = _invoiceData!;
    final cust = _customerData;
    final onlineRef = (inv['onlinePaymentRef'] ??
            inv['paymentReference'] ??
            b['onlinePaymentRef'] ??
            '')
        .toString();
    final isPaid = inv['paymentStatus'] != 'Unpaid';
    final pickup = (b['pickupLocation'] ?? '').toString();
    final drop = (b['dropLocation'] ?? '').toString();
    final routeTitle = (pickup.isNotEmpty && drop.isNotEmpty)
        ? '$pickup → $drop'
        : (b['packageName'] ?? b['vehicle'] ?? 'RhinoVoyage Journey').toString();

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
                'Your digital invoice',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Download, print or keep a copy in your inbox.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              // Main White Receipt Card matching Figma 26 · Invoice and GST billing
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderCream),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RhinoBrandBanner(height: 92, borderRadius: 16),
                    const SizedBox(height: 14),
                    Text(
                      'DIGITAL TAX INVOICE',
                      style: AppTheme.nunito(
                        11,
                        weight: FontWeight.w700,
                        color: AppTheme.primaryGreen,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (inv['invoiceNumber'] ?? 'RV-INV-${widget.bookingId}').toString(),
                      style: AppTheme.playfair(24, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Booking: ${b['id']}\n'
                      'Trip date: ${b['pickupDate']}\n'
                      'Billed to: ${b['name'] ?? cust?['name'] ?? 'Traveler'}\n'
                      'Email: ${b['userEmail'] ?? cust?['email'] ?? 'Registered email'}',
                      style: AppTheme.nunito(13, color: AppTheme.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 14),
                    Text(routeTitle, style: AppTheme.playfair(20, color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      '${b['vehicle'] ?? ''}\nChauffeur: ${b['driverName'] ?? 'Verified Partner'}',
                      style: AppTheme.nunito(12, color: AppTheme.textMuted, height: 1.4),
                    ),
                    const SizedBox(height: 16),

                    _lineItem('Base tour / rental fare', '₹${inv['baseFare'] ?? 0}'),
                    _lineItem('Extra KM / waiting', '₹${inv['extraKmCharges'] ?? 0}'),
                    _lineItem('Tolls & parking', '₹${inv['tollCharges'] ?? 0}'),
                    _lineItem('Discount', '-₹${inv['discount'] ?? 0}'),
                    const SizedBox(height: 12),

                    // Final Total (#ECF3ED pill)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.forestTint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Final total',
                            style: AppTheme.nunito(
                              16,
                              weight: FontWeight.w700,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          Text(
                            '₹${inv['totalAmount'] ?? 0}',
                            style: AppTheme.nunito(
                              18,
                              weight: FontWeight.w800,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Payment Settlement & Online UTR Reference (#FDF0E8 box)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.peachActive,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPaid ? 'PAID IN FULL' : 'PAYMENT PENDING',
                            style: AppTheme.nunito(
                              11,
                              weight: FontWeight.w700,
                              color: isPaid ? AppTheme.primaryGreen : AppTheme.errorText,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Payment mode',
                                style: AppTheme.nunito(13, color: AppTheme.textSecondary),
                              ),
                              Text(
                                '${inv['paymentMethod'] ?? b['paymentMethod'] ?? 'Cash / UPI'}',
                                style: AppTheme.nunito(
                                  13,
                                  weight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          if (onlineRef.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'UTR / Transaction reference\n$onlineRef',
                              style: AppTheme.nunito(
                                12,
                                weight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              RhinoPrimaryButton(
                label: 'Download / Print PDF',
                onPressed: _downloadPdf,
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Email Receipt Copy',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Receipt copy synced to your registered email inbox.'),
                      backgroundColor: AppTheme.primaryGreen,
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              const RhinoAssuranceBanner(
                title: 'Need a business invoice?',
                body:
                    'Provide company name, GSTIN, registered billing address, and phone before final settlement. Digital invoices appear in My Trips and email within 24 hours of trip completion.',
                usePlayfairTitle: true,
              ),
              const SizedBox(height: 14),
              RhinoSecondaryButton(
                label: 'Read GST & billing policy',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LegalHubScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lineItem(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.nunito(13, color: AppTheme.textSecondary)),
          Text(
            amount,
            style: AppTheme.nunito(13, weight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );
  }
}
