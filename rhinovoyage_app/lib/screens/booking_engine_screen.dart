import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../data/packages_data.dart';
import '../services/catalog_service.dart';
import '../services/booking_service.dart';
import '../services/auth_service.dart';
import 'booking_sent_screen.dart';
import 'login_screen.dart';

class BookingEngineScreen extends StatefulWidget {
  final String? initialPackage;
  final String? initialVehicle;
  final String? selectedServiceType;
  final String? initialPickupLocation;
  final String? initialDropLocation;
  final DateTime? initialPickupDate;
  final DateTime? initialReturnDate;
  final int? initialTravelers;
  final String? initialTime;
  final String? initialNotes;

  const BookingEngineScreen({
    super.key,
    this.initialPackage,
    this.initialVehicle,
    this.selectedServiceType,
    this.initialPickupLocation,
    this.initialDropLocation,
    this.initialPickupDate,
    this.initialReturnDate,
    this.initialTravelers,
    this.initialTime,
    this.initialNotes,
  });

  @override
  State<BookingEngineScreen> createState() => _BookingEngineScreenState();
}

class _BookingEngineScreenState extends State<BookingEngineScreen> {
  int _step = 1;
  late String _serviceType; // 'car_rental', 'tour_package', 'both'

  final _pickupController = TextEditingController();
  final _dropController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _pickupDate = DateTime.now().add(const Duration(days: 2));
  DateTime _returnDate = DateTime.now().add(const Duration(days: 3));
  String _pickupTime = '08:00 AM';
  int _travelers = 2;

  List<TourPackage> _packages = allPackages;
  List<FleetCategory> _fleet = CatalogService.defaultFleet;

  TourPackage? _selectedPackage;
  FleetCategory? _selectedVehicle;

  bool _agreePolicies = true;
  bool _isSubmitting = false;

  static const List<String> _suggestedCities = [
    'Guwahati',
    'Kaziranga',
    'Sivasagar',
    'Jorhat',
    'Dibrugarh',
    'Shillong',
  ];

  @override
  void initState() {
    super.initState();
    _serviceType = widget.selectedServiceType ??
        (widget.initialPackage != null ? 'tour_package' : 'car_rental');

    _pickupController.text = widget.initialPickupLocation ?? 'Sivasagar, Assam';
    _dropController.text = widget.initialDropLocation ?? 'Kaziranga / Sivasagar';
    if (widget.initialPickupDate != null) _pickupDate = widget.initialPickupDate!;
    if (widget.initialReturnDate != null) {
      _returnDate = widget.initialReturnDate!;
    } else {
      _returnDate = _pickupDate.add(const Duration(days: 1));
    }
    if (widget.initialTravelers != null) _travelers = widget.initialTravelers!;
    if (widget.initialTime != null) _pickupTime = widget.initialTime!;
    if (widget.initialNotes != null) _notesController.text = widget.initialNotes!;

    if (widget.initialPackage != null) {
      _selectedPackage = _packages.firstWhere(
        (p) => p.title.toLowerCase() == widget.initialPackage!.toLowerCase(),
        orElse: () => _packages.first,
      );
    } else {
      _selectedPackage = _packages.first;
    }

    if (widget.initialVehicle != null) {
      _selectedVehicle = _fleet.firstWhere(
        (v) =>
            v.name.toLowerCase().contains(widget.initialVehicle!.toLowerCase()) ||
            v.key.toLowerCase().contains(widget.initialVehicle!.toLowerCase()),
        orElse: () => _fleet.firstWhere((v) => v.isAvailable, orElse: () => _fleet.first),
      );
    } else {
      _selectedVehicle = _fleet.firstWhere((v) => v.isAvailable, orElse: () => _fleet.first);
    }

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final user = await AuthService.getCurrentUser();
    final results = await Future.wait([
      CatalogService.getFleetCategories(),
      CatalogService.getPackages(),
    ]);
    if (!mounted) return;
    setState(() {
      if (user != null) {
        if (_nameController.text.isEmpty) _nameController.text = (user['name'] ?? '').toString();
        if (_phoneController.text.isEmpty) _phoneController.text = (user['phone'] ?? '').toString();
        if (_emailController.text.isEmpty) _emailController.text = (user['email'] ?? '').toString();
      }
      _fleet = results[0] as List<FleetCategory>;
      _packages = results[1] as List<TourPackage>;
      if (_selectedVehicle != null && !_selectedVehicle!.isAvailable) {
        _selectedVehicle = _fleet.firstWhere(
          (v) => v.isAvailable,
          orElse: () => _fleet.first,
        );
      }
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  String _isoDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String get _serviceLabel {
    if (_serviceType == 'tour_package') return 'Tour Package';
    if (_serviceType == 'both') return 'Custom Trip';
    return 'Car Rental';
  }

  Future<void> _submitBooking() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      _toast('Please enter your name, phone, and required email address.');
      return;
    }
    if (!_agreePolicies) {
      _toast('Please agree to the booking and cancellation policies.');
      return;
    }
    if (_selectedVehicle != null && !_selectedVehicle!.isAvailable && _serviceType != 'tour_package') {
      _toast('${_selectedVehicle!.displayName} is NOT AVAILABLE. Choose an available vehicle.');
      return;
    }

    // Require authentication cleanly while preserving form state
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      if (!mounted) return;
      final loggedIn = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(returnOnSuccess: true),
        ),
      );
      if (loggedIn != true) return;
      await _loadInitialData();
    }

    setState(() => _isSubmitting = true);

    final pickupLoc = _pickupController.text.trim();
    final dropLoc = _dropController.text.trim();
    final pkgTitle = _selectedPackage?.title ?? '';
    final vehicleName = _serviceType == 'tour_package'
        ? (_selectedPackage?.vehicle ?? 'SUV / MUV Rental')
        : (_selectedVehicle?.name ?? 'Sedan Rental');

    String finalDetails = _notesController.text.trim();
    if (_serviceType == 'tour_package') {
      finalDetails = 'Tour Package: $pkgTitle. $finalDetails';
    } else if (_serviceType == 'both') {
      finalDetails =
          'Custom Tour: ${_isoDate(_pickupDate)} to ${_isoDate(_returnDate)} | Start Time: $_pickupTime | Travelers: $_travelers | Route: From [$pickupLoc] To [$dropLoc]. Notes: $finalDetails';
    } else {
      finalDetails = 'Route: From [$pickupLoc] To [$dropLoc]. $finalDetails';
    }

    final res = await BookingService.createBooking(
      serviceType: _serviceType,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      pickupDate: _isoDate(_pickupDate),
      vehicle: vehicleName,
      pickupLocation: pickupLoc,
      dropLocation: dropLoc,
      returnDate: _isoDate(_returnDate),
      pickupTime: _pickupTime,
      travelers: '$_travelers',
      packageName: _serviceType == 'tour_package' ? pkgTitle : '',
      paymentMethod: 'executive_quote',
      details: finalDetails,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSentScreen(
            booking: Map<String, dynamic>.from(res['booking'] ?? {}),
            summaryTitle: _serviceType == 'tour_package' ? pkgTitle : vehicleName,
            dateRange: '${_formatDate(_pickupDate)} – ${_formatDate(_returnDate)}',
            travelersText: '$_travelers travelers',
          ),
        ),
      );
    } else {
      _toast(res['message'] ?? 'Could not submit booking.');
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RhinoBreadcrumbBack(
                label: 'Your Northeast Journey',
                onTap: () {
                  if (_step > 1) {
                    setState(() => _step--);
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 12),

              // Top Executive Call + App & Email Assurance Banner
              const RhinoAssuranceBanner(
                title: 'Updates in My Trips + email',
                body:
                    'Submit your trip request with no upfront payment. Our executive will call you to discuss and confirm the price, which then appears in your App Dashboard.',
              ),
              const SizedBox(height: 16),

              // White 3-Step Sheet Card (Payment/Price Step 4 removed per business workflow)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderCream),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.borderCream,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'STEP $_step OF 3 · DRAFT SAVED',
                      style: AppTheme.nunito(
                        11,
                        weight: FontWeight.w700,
                        color: AppTheme.primaryGreen,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // 3-segment progress indicator
                    Row(
                      children: List.generate(3, (i) {
                        final filled = (i + 1) <= _step;
                        return Expanded(
                          child: Container(
                            height: 4,
                            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                            decoration: BoxDecoration(
                              color: filled
                                  ? AppTheme.primaryOrange
                                  : const Color(0xFFEDE5D6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),

                    if (_step == 1) _buildStep1(),
                    if (_step == 2) _buildStep2(),
                    if (_step == 3) _buildStep3(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Where are you headed?',
          style: AppTheme.playfair(26, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 16),

        Text(
          'Service',
          style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.creamInput,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderCream),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _serviceLabel,
                style: AppTheme.nunito(15, weight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (_serviceType == 'tour_package') {
                      _serviceType = 'car_rental';
                    } else if (_serviceType == 'car_rental') {
                      _serviceType = 'both';
                    } else {
                      _serviceType = 'tour_package';
                    }
                  });
                },
                child: Text(
                  'Change',
                  style: AppTheme.nunito(14, weight: FontWeight.w700, color: AppTheme.primaryGreen),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        RhinoLabeledField(
          label: 'Pickup location',
          controller: _pickupController,
          hint: 'Sivasagar, Assam',
          fillColor: AppTheme.creamInput,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _suggestedCities.map((city) {
            return GestureDetector(
              onTap: () => setState(() => _pickupController.text = city),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.cream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderCream),
                ),
                child: Text(
                  city,
                  style: AppTheme.nunito(11, color: AppTheme.textMuted),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        RhinoLabeledField(
          label: 'Drop location',
          controller: _dropController,
          hint: 'Kaziranga / Guwahati / Shillong',
          fillColor: AppTheme.creamInput,
        ),
        const SizedBox(height: 14),

        _pickerBox('Pickup date', _formatDate(_pickupDate), () async {
          final d = await showDatePicker(
            context: context,
            initialDate: _pickupDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (d != null) {
            setState(() {
              _pickupDate = d;
              if (_returnDate.isBefore(d)) {
                _returnDate = d.add(const Duration(days: 1));
              }
            });
          }
        }),
        const SizedBox(height: 14),

        _pickerBox('Pickup time', _pickupTime, () async {
          final t = await showTimePicker(
            context: context,
            initialTime: const TimeOfDay(hour: 8, minute: 0),
          );
          if (t != null && mounted) {
            setState(() => _pickupTime = t.format(context));
          }
        }),
        const SizedBox(height: 14),

        _pickerBox('Return date', _formatDate(_returnDate), () async {
          final d = await showDatePicker(
            context: context,
            initialDate: _returnDate.isBefore(_pickupDate) ? _pickupDate : _returnDate,
            firstDate: _pickupDate,
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (d != null) setState(() => _returnDate = d);
        }),
        const SizedBox(height: 20),

        RhinoPrimaryButton(
          label: _serviceType == 'tour_package'
              ? 'Continue to packages'
              : 'Continue to vehicle selection',
          onPressed: () {
            if (_pickupController.text.trim().isEmpty || _dropController.text.trim().isEmpty) {
              _toast('Please enter pickup and drop locations.');
              return;
            }
            setState(() => _step = 2);
          },
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose your journey',
          style: AppTheme.playfair(26, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          '$_serviceLabel selected · Price finalized by executive call',
          style: AppTheme.nunito(13, color: AppTheme.primaryGreen),
        ),
        const SizedBox(height: 16),

        if (_serviceType == 'tour_package') ...[
          ..._packages.take(5).map((pkg) {
            final selected = _selectedPackage?.id == pkg.id;
            return GestureDetector(
              onTap: pkg.isAvailable
                  ? () => setState(() => _selectedPackage = pkg)
                  : () => _toast('${pkg.title} is temporarily unavailable.'),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.peachActive : AppTheme.creamInput,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppTheme.primaryOrange : AppTheme.borderCream,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            pkg.title,
                            style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                          ),
                        ),
                        if (selected)
                          const Icon(Icons.check, size: 20, color: AppTheme.textPrimary),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pkg.duration} · ${pkg.region} · ${pkg.status}',
                      style: AppTheme.nunito(12, color: AppTheme.primaryGreen, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],

        const SizedBox(height: 6),
        Text(
          'Car Rental vehicle options',
          style: AppTheme.playfair(20, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 12),

        ..._fleet.map((cat) {
          final avail = cat.isAvailable;
          final selected = _selectedVehicle?.key == cat.key;
          return GestureDetector(
            onTap: avail
                ? () => setState(() => _selectedVehicle = cat)
                : () => _toast(
                      '${cat.displayName} is NOT AVAILABLE right now. Selection disabled.',
                    ),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: !avail
                    ? AppTheme.errorBg
                    : (selected ? AppTheme.peachActive : AppTheme.creamInput),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: !avail
                      ? AppTheme.errorBg
                      : (selected ? AppTheme.primaryOrange : AppTheme.borderCream),
                  width: selected && avail ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          avail
                              ? '${cat.displayName} · ${cat.seats}'
                              : '${cat.displayName} · NOT AVAILABLE',
                          style: AppTheme.nunito(
                            14,
                            weight: FontWeight.w700,
                            color: avail ? AppTheme.textPrimary : AppTheme.errorText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          avail
                              ? '${cat.subtitle} · Available'
                              : 'Temporarily unavailable · Selection disabled',
                          style: AppTheme.nunito(
                            12,
                            color: avail ? AppTheme.primaryGreen : AppTheme.errorText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected && avail)
                    const Icon(Icons.check_circle, color: AppTheme.primaryOrange),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),
        RhinoPrimaryButton(
          label: 'Continue to traveler details',
          onPressed: () {
            if (_serviceType != 'tour_package' &&
                (_selectedVehicle == null || !_selectedVehicle!.isAvailable)) {
              _toast('Please select an available vehicle.');
              return;
            }
            setState(() => _step = 3);
          },
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Who’s coming along?',
          style: AppTheme.playfair(26, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 16),

        RhinoLabeledField(
          label: 'Full name',
          controller: _nameController,
          hint: 'Your full name',
          fillColor: AppTheme.creamInput,
        ),
        const SizedBox(height: 14),

        RhinoLabeledField(
          label: 'Contact phone',
          controller: _phoneController,
          hint: '+91 98765 43210',
          keyboardType: TextInputType.phone,
          fillColor: AppTheme.creamInput,
          helperText: 'Our executive will call this number to confirm details and fare.',
        ),
        const SizedBox(height: 14),

        RhinoLabeledField(
          label: 'Email address · Required',
          controller: _emailController,
          hint: 'you@gmail.com',
          keyboardType: TextInputType.emailAddress,
          fillColor: AppTheme.creamInput,
          helperText: 'Booking confirmations and invoices arrive here.',
        ),
        const SizedBox(height: 14),

        Text(
          'Number of travelers',
          style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.creamInput,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderCream),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: () {
                  if (_travelers > 1) setState(() => _travelers--);
                },
              ),
              Text(
                '$_travelers adults',
                style: AppTheme.nunito(15, weight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () => setState(() => _travelers++),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        RhinoLabeledField(
          label: 'Special notes · Optional',
          controller: _notesController,
          hint: 'A relaxed pace with time for photography.',
          fillColor: AppTheme.creamInput,
          maxLines: 3,
        ),
        const SizedBox(height: 16),

        // Direct Executive Call & Post-Discussion Price Notice (Replaces Step 4 Payment/Price page)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.forestTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'No upfront payment required. Once you send this request, our executive will call you to discuss the trip price, and your confirmed fare will appear in your My Trips dashboard.',
            style: AppTheme.nunito(12, color: AppTheme.primaryGreen, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 10),

        CheckboxListTile(
          value: _agreePolicies,
          onChanged: (v) => setState(() => _agreePolicies = v ?? true),
          activeColor: AppTheme.primaryGreen,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            'I agree to the booking and cancellation policies.',
            style: AppTheme.nunito(13, color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 10),

        RhinoPrimaryButton(
          label: 'Send Booking Request',
          isLoading: _isSubmitting,
          onPressed: _submitBooking,
        ),
      ],
    );
  }

  Widget _pickerBox(String label, String text, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: AppTheme.creamInput,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderCream),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  text,
                  style: AppTheme.nunito(15, weight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const Icon(Icons.arrow_drop_down, color: AppTheme.textPrimary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
