import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/booking_service.dart';
import '../services/auth_service.dart';
import 'booking_detail_screen.dart';
import 'invoice_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class BookingsScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;

  const BookingsScreen({super.key, this.onSelectTab});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  bool _isLoading = true;
  List<dynamic> _bookings = [];
  Map<String, dynamic>? _currentUser;
  int _filterTab = 0; // 0: Active/Upcoming, 1: Completed, 2: Cancelled

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await AuthService.getCurrentUser();
    if (user != null) {
      final result = await BookingService.getMyBookings();
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _bookings = (result['success'] == true) ? (result['bookings'] as List) : [];
        _isLoading = false;
      });
    } else {
      if (!mounted) return;
      setState(() {
        _currentUser = null;
        _bookings = [];
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredTrips {
    return _bookings
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((b) {
          final status = (b['status'] ?? 'Pending').toString().toLowerCase();
          if (_filterTab == 1) return status == 'completed';
          if (_filterTab == 2) return status == 'cancelled';
          return status != 'completed' && status != 'cancelled';
        })
        .toList();
  }

  List<Map<String, dynamic>> get _completedReceipts {
    return _bookings
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((b) => (b['status'] ?? '').toString().toLowerCase() == 'completed')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.cream,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGreen),
        ),
      );
    }

    if (_currentUser == null) {
      return Scaffold(
        backgroundColor: AppTheme.cream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR JOURNEYS',
                  style: AppTheme.nunito(
                    11,
                    weight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your trips, all together',
                  style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to track confirmations, chauffeur assignments, and receipts.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 28),
                const RhinoAssuranceBanner(
                  title: 'Track bookings in App + Email',
                  body:
                      'Once you sign in and submit a booking request, live confirmations and driver details appear right here first.',
                  usePlayfairTitle: true,
                ),
                const SizedBox(height: 24),
                RhinoPrimaryButton(
                  label: 'Sign in or create account',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ).then((_) => _loadData()),
                ),
                const SizedBox(height: 12),
                RhinoSecondaryButton(
                  label: 'Explore packages',
                  onPressed: () => widget.onSelectTab?.call(2),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final trips = _filteredTrips;
    final receipts = _completedReceipts;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR JOURNEYS',
                  style: AppTheme.nunito(
                    11,
                    weight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your trips, all together',
                  style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bookings, receipts and account details in one place.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),

                // Status Filter Pill (#FDF0E8)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.peachActive,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      _tab('Active / Upcoming', 0),
                      _tab('Completed', 1),
                      _tab('Cancelled', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                if (trips.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderCream),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _filterTab == 0
                              ? 'No active trips yet'
                              : _filterTab == 1
                                  ? 'No completed trips yet'
                                  : 'No cancelled requests',
                          style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Browse our fleet or Northeast packages to plan your next journey.',
                          textAlign: TextAlign.center,
                          style: AppTheme.nunito(13, color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 14),
                        RhinoPrimaryButton(
                          label: 'Explore packages',
                          onPressed: () => widget.onSelectTab?.call(2),
                        ),
                      ],
                    ),
                  )
                else
                  ...trips.map(_buildTripCard),

                if (receipts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Recent receipts',
                    style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  ...receipts.take(3).map(_buildReceiptCard),
                ],

                const SizedBox(height: 14),
                Text(
                  'Your account',
                  style: AppTheme.playfair(23, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 12),
                RhinoSecondaryButton(
                  label: 'Profile, settings & saved addresses',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ).then((_) => _loadData()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, int idx) {
    final active = _filterTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filterTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.nunito(
              11,
              weight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppTheme.primaryGreen : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> b) {
    final id = (b['id'] ?? b['_id'] ?? '').toString();
    final ref = id.length > 10 ? id.substring(0, 10).toUpperCase() : id.toUpperCase();
    final status = (b['status'] ?? 'Pending').toString();
    final title = (b['packageName'] ?? b['vehicle'] ?? 'Trip').toString();
    final date = (b['pickupDate'] ?? '').toString();
    final pickup = (b['pickupLocation'] ?? '').toString();
    final drop = (b['dropLocation'] ?? '').toString();

    final isCancelled = status.toLowerCase() == 'cancelled';
    final isPending = status.toLowerCase() == 'pending';
    final rawPrice = b['confirmedPrice'] ?? b['totalAmount'] ?? b['invoice']?['totalAmount'];
    final numPrice = rawPrice is num ? rawPrice.toDouble() : double.tryParse('$rawPrice') ?? 0;
    final hasPrice = numPrice > 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderCream),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCancelled
                  ? AppTheme.errorBg
                  : (isPending ? AppTheme.forestTint : AppTheme.forestSelected),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isPending
                  ? 'PENDING · Awaiting team approval'
                  : status.toUpperCase(),
              style: AppTheme.nunito(
                11,
                weight: FontWeight.w700,
                color: isCancelled ? AppTheme.errorText : AppTheme.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: AppTheme.playfair(22, color: AppTheme.textPrimary)),
          const SizedBox(height: 6),
          Text(
            '$ref · $date\n'
            '${pickup.isNotEmpty || drop.isNotEmpty ? '$pickup → $drop\n' : ''}'
            '${b['vehicle'] ?? ''}',
            style: AppTheme.nunito(13, color: AppTheme.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: hasPrice ? AppTheme.forestTint : AppTheme.creamInput,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasPrice ? AppTheme.primaryGreen.withValues(alpha: 0.25) : AppTheme.borderCream,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasPrice ? 'Confirmed Trip Price' : 'Trip Price',
                  style: AppTheme.nunito(
                    12,
                    weight: FontWeight.w600,
                    color: hasPrice ? AppTheme.primaryGreen : AppTheme.textMuted,
                  ),
                ),
                Text(
                  hasPrice
                      ? '₹${numPrice.toStringAsFixed(0)}'
                      : 'Pending executive call',
                  style: AppTheme.nunito(
                    14,
                    weight: FontWeight.w700,
                    color: hasPrice ? AppTheme.primaryGreen : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RhinoPrimaryButton(
            label: 'View booking',
            onPressed: () async {
              final refreshed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingDetailScreen(booking: b),
                ),
              );
              if (refreshed == true) _loadData();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(Map<String, dynamic> b) {
    final id = (b['id'] ?? b['_id'] ?? '').toString();
    final ref = id.length > 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();
    final pickup = (b['pickupLocation'] ?? '').toString();
    final drop = (b['dropLocation'] ?? '').toString();
    final routeTitle = (pickup.isNotEmpty && drop.isNotEmpty)
        ? '$pickup → $drop'
        : (b['packageName'] ?? b['vehicle'] ?? 'Completed Trip').toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderCream),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.forestTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'COMPLETED · ${b['pickupDate'] ?? ''}',
              style: AppTheme.nunito(
                11,
                weight: FontWeight.w700,
                color: AppTheme.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(routeTitle, style: AppTheme.playfair(20, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          Text(
            '$ref · ${b['vehicle'] ?? ''}',
            style: AppTheme.nunito(12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 12),
          RhinoSecondaryButton(
            label: 'View invoice',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => InvoiceScreen(bookingId: id)),
            ),
          ),
        ],
      ),
    );
  }
}
