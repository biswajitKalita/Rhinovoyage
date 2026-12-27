import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/v3_components.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../services/location_service.dart';
import '../services/local_notification_service.dart';
import 'booking_sent_screen.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'rhino_ai_screen.dart';
import 'invoice_screen.dart';
import 'privacy_screen.dart';
import 'terms_screen.dart';
import 'main_navigation.dart';

class V3PackageItem {
  final String title;
  final String state;
  final String duration;
  final String price;
  final String image;
  final List<String> itinerary;

  const V3PackageItem({
    required this.title,
    required this.state,
    required this.duration,
    required this.price,
    required this.image,
    required this.itinerary,
  });
}

const List<V3PackageItem> kV3Packages = [
  V3PackageItem(
    title: 'Sivasagar Heritage Trail',
    state: 'Assam',
    duration: '2 days',
    price: '₹1,999',
    image: 'assets/images/rang-ghar.jpg',
    itinerary: [
      'Day 1: Arrival in Sivasagar, Rang Ghar, Talatal Ghar & Joysagar Tank.',
      'Day 2: Shiva Dol, Charaideo Burial Maidams & local Assamese lunch.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Assam',
    state: 'Assam',
    duration: '7 days',
    price: '₹16,500',
    image: 'assets/images/figma/dest_assam.png',
    itinerary: [
      'Day 1–2: Guwahati arrival, Kamakhya Temple & Brahmaputra cruise.',
      'Day 3–4: Kaziranga National Park elephant & jeep safaris.',
      'Day 5–7: Majuli Island monasteries & Sivasagar heritage tour.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Meghalaya',
    state: 'Meghalaya',
    duration: '6 days',
    price: '₹14,800',
    image: 'assets/images/packages/meghalaya.jpg',
    itinerary: [
      'Day 1–2: Shillong, Umiam Lake & Police Bazaar.',
      'Day 3–4: Cherrapunji, Nohkalikai Falls & Double Decker Root Bridge.',
      'Day 5–6: Mawlynnong clean village & Dawki crystal river.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Arunachal',
    state: 'Arunachal',
    duration: '8 days',
    price: '₹19,800',
    image: 'assets/images/packages/arunachal.jpg',
    itinerary: [
      'Day 1–2: Guwahati to Dirang Valley via Bhalukpong.',
      'Day 3–5: Sela Pass, Tawang Monastery & Madhuri Lake.',
      'Day 6–8: Bomdila return & transfer to Guwahati.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Nagaland',
    state: 'Nagaland',
    duration: '5 days',
    price: '₹12,500',
    image: 'assets/images/packages/nagaland.jpg',
    itinerary: [
      'Day 1–2: Dimapur to Kohima, War Cemetery & Kisama Heritage Village.',
      'Day 3–4: Dzukou Valley trek & Khonoma Green Village.',
      'Day 5: Return transfer to Dimapur.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Sikkim',
    state: 'Sikkim',
    duration: '8 days',
    price: '₹21,500',
    image: 'assets/images/packages/sikkim.jpg',
    itinerary: [
      'Day 1–3: Gangtok, Tsomgo Lake & Baba Mandir.',
      'Day 4–6: North Sikkim — Lachung, Yumthang Valley & Lachen.',
      'Day 7–8: Pelling Skywalk & departure.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Mizoram',
    state: 'Mizoram',
    duration: '6 days',
    price: '₹15,000',
    image: 'assets/images/packages/mizoram.jpg',
    itinerary: [
      'Day 1–2: Aizawl city, Solomon Temple & Durtlang Hills.',
      'Day 3–5: Reiek Heritage Village, Hmuifang & Tamdil Lake.',
      'Day 6: Departure from Lengpui Airport.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Manipur',
    state: 'Manipur',
    duration: '5 days',
    price: '₹12,800',
    image: 'assets/images/packages/manipur.jpg',
    itinerary: [
      'Day 1–2: Imphal, Kangla Fort & Ima Keithel market.',
      'Day 3–4: Loktak Lake floating phumdis & Keibul Lamjao.',
      'Day 5: Departure from Imphal.',
    ],
  ),
  V3PackageItem(
    title: 'Explore Tripura',
    state: 'Tripura',
    duration: '5 days',
    price: '₹11,800',
    image: 'assets/images/packages/tripura.jpg',
    itinerary: [
      'Day 1–2: Agartala, Ujjayanta Palace & Heritage Park.',
      'Day 3–4: Neermahal Water Palace & Unakoti rock carvings.',
      'Day 5: Departure from Agartala.',
    ],
  ),
];

// ---------------------------------------------------------------------------
// 03 Where to
// ---------------------------------------------------------------------------
class V3WhereToScreen extends StatefulWidget {
  final String? initialDrop;
  const V3WhereToScreen({super.key, this.initialDrop});

  @override
  State<V3WhereToScreen> createState() => _V3WhereToScreenState();
}

class _V3WhereToScreenState extends State<V3WhereToScreen> {
  final _pickupCtrl = TextEditingController();
  late final TextEditingController _dropCtrl;
  String _dateTime = 'Choose pickup date and time';
  bool _locating = false;

  static const _destinations = [
    'Sivasagar',
    'Kaziranga',
    'Majuli Island',
    'Guwahati',
    'Dibrugarh',
    'Haflong Hills',
  ];

  @override
  void initState() {
    super.initState();
    _dropCtrl = TextEditingController(text: widget.initialDrop ?? '');
    _detectLocation();
  }

  Future<void> _detectLocation({bool showFeedback = false}) async {
    if (_locating) return;
    final cached = LocationService.cachedLocation;
    setState(() {
      _locating = true;
      if (cached != null && !showFeedback) {
        _pickupCtrl.text = cached.label;
      } else if (_pickupCtrl.text.trim().isEmpty) {
        _pickupCtrl.text = 'Detecting precise location...';
      }
    });

    final result = await LocationService.detectCurrentLocation(
      forceFresh: showFeedback,
      onQuickResult: (quick) {
        if (!mounted) return;
        setState(() => _pickupCtrl.text = quick.label);
      },
    );
    if (!mounted) return;

    setState(() {
      _locating = false;
      if (result.success) {
        _pickupCtrl.text = result.label;
      } else if (_pickupCtrl.text == 'Detecting precise location...') {
        _pickupCtrl.text = 'Current location';
      }
    });

    if (showFeedback && !result.success && result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (!mounted) return;
    final dateStr =
        '${picked.day}/${picked.month}/${picked.year}';
    final timeStr = time != null ? time.format(context) : '9:00 AM';
    setState(() => _dateTime = '$dateStr · $timeStr');
  }

  void _openChooseCar(String drop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => V3ChooseCarScreen(
          pickup: _pickupCtrl.text.trim().isEmpty
              ? 'Current location'
              : _pickupCtrl.text.trim(),
          drop: drop,
          dateTime: _dateTime == 'Choose pickup date and time'
              ? 'Flexible date'
              : _dateTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const V3BackButton(),
                    const SizedBox(height: 12),
                    Text(
                      'Plan your ride',
                      style: AppTheme.inter(28, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 20),
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        V3InputField(
                          label: 'PICKUP',
                          hint: 'Current location',
                          controller: _pickupCtrl,
                        ),
                        Positioned(
                          right: 8,
                          child: IconButton(
                            tooltip: 'Detect current location',
                            onPressed: _locating
                                ? null
                                : () => _detectLocation(showFeedback: true),
                            icon: _locating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.v3Green,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location_rounded,
                                    size: 20,
                                    color: AppTheme.v3Green,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    V3InputField(
                      label: 'DROP',
                      hint: 'Where to?',
                      controller: _dropCtrl,
                    ),
                    const SizedBox(height: 10),
                    V3InputField(
                      label: 'DATE & TIME',
                      hint: _dateTime,
                      readOnly: true,
                      onTap: _pickDateTime,
                    ),
                    const SizedBox(height: 14),
                    ..._destinations.map(
                      (dest) => V3ListRow(
                        title: dest,
                        onTap: () {
                          _dropCtrl.text = dest;
                          _openChooseCar(dest);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: V3PrimaryButton(
                label: 'Continue',
                onPressed: () {
                  final drop = _dropCtrl.text.trim();
                  if (drop.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter or select a drop location.'),
                      ),
                    );
                    return;
                  }
                  _openChooseCar(drop);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 04 Choose car
// ---------------------------------------------------------------------------
class V3ChooseCarScreen extends StatefulWidget {
  final String pickup;
  final String drop;
  final String dateTime;

  const V3ChooseCarScreen({
    super.key,
    required this.pickup,
    required this.drop,
    required this.dateTime,
  });

  @override
  State<V3ChooseCarScreen> createState() => _V3ChooseCarScreenState();
}

class _V3ChooseCarScreenState extends State<V3ChooseCarScreen> {
  int _selected = 1; // SUV / MUV default

  static const _rides = [
    (
      name: 'Sedan',
      sub: 'Swift Dzire or similar',
      price: '₹2,800/day',
      img: 'assets/images/figma/fleet_sedan.png',
      available: true,
    ),
    (
      name: 'SUV / MUV',
      sub: 'Innova Crysta or similar',
      price: '₹4,500/day',
      img: 'assets/images/figma/fleet_suv.png',
      available: true,
    ),
    (
      name: 'Tempo / Mini Bus',
      sub: '13–26 seats',
      price: '₹12,000/day',
      img: 'assets/images/figma/fleet_bus.png',
      available: true,
    ),
    (
      name: 'Luxury',
      sub: 'Audi, BMW or similar',
      price: 'Unavailable',
      img: 'assets/images/figma/fleet_luxury.png',
      available: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final chosen = _rides[_selected];
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: Column(
        children: [
          // Minimalist route map header matching Figma frame 50:162
          SizedBox(
            height: 310,
            width: double.infinity,
            child: Stack(
              children: [
                Container(color: AppTheme.v3MapTint),
                // Horizontal roads
                Positioned(
                  left: 0,
                  right: 0,
                  top: 110,
                  child: Container(height: 14, color: Colors.white),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 225,
                  child: Container(height: 8, color: Colors.white),
                ),
                // Vertical roads
                Positioned(
                  left: 90,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 10, color: Colors.white),
                ),
                Positioned(
                  right: 96,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 14, color: Colors.white),
                ),
                // Route line + pickup/drop markers
                Positioned(
                  left: 95,
                  right: 103,
                  top: 114.5,
                  child: Container(height: 5, color: AppTheme.v3Black),
                ),
                Positioned(
                  left: 85,
                  top: 107,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppTheme.v3Green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 93,
                  top: 107,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.v3Black,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 8),
                    child: V3BackButton(
                      onTap: () => Navigator.maybePop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Choose a ride',
                      style: AppTheme.inter(22, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_rides.length, (i) {
                    final r = _rides[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: V3ListRow(
                        title: r.name,
                        subtitle: r.sub,
                        trailingText: r.price,
                        leading: V3Thumb(
                          assetPath: r.img,
                          size: 56,
                          fit: BoxFit.contain,
                        ),
                        selected: _selected == i,
                        showChevron: false,
                        onTap: r.available
                            ? () => setState(() => _selected = i)
                            : null,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: V3PrimaryButton(
                label: 'Choose ${chosen.name}',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => V3TripDetailsScreen(
                      title: chosen.name,
                      pickupDrop: '${widget.pickup} → ${widget.drop}',
                      dateTime: widget.dateTime,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 05 Trip details
// ---------------------------------------------------------------------------
class V3TripDetailsScreen extends StatefulWidget {
  final String title;
  final String pickupDrop;
  final String dateTime;

  const V3TripDetailsScreen({
    super.key,
    required this.title,
    required this.pickupDrop,
    required this.dateTime,
  });

  @override
  State<V3TripDetailsScreen> createState() => _V3TripDetailsScreenState();
}

class _V3TripDetailsScreenState extends State<V3TripDetailsScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  late final TextEditingController _routeCtrl;
  late final TextEditingController _dateCtrl;
  final _travellersCtrl = TextEditingController(text: '2');
  final _reqCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _routeCtrl = TextEditingController(text: widget.pickupDrop);
    _dateCtrl = TextEditingController(text: widget.dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const V3BackButton(),
                    const SizedBox(height: 12),
                    Text(
                      'Your details',
                      style: AppTheme.inter(28, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 20),
                    V3InputField(
                      label: 'Full name',
                      hint: 'Enter',
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Phone number',
                      hint: 'Enter',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Email address',
                      hint: 'Enter',
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Pickup & drop',
                      hint: 'Enter',
                      controller: _routeCtrl,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Pickup date · return date · time',
                      hint: 'Enter',
                      controller: _dateCtrl,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Travellers',
                      hint: 'Enter',
                      controller: _travellersCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    V3InputField(
                      label: 'Requirements (optional)',
                      hint: 'Enter',
                      controller: _reqCtrl,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: V3PrimaryButton(
                label: 'Review request',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => V3ReviewRequestScreen(
                      title: widget.title,
                      route: _routeCtrl.text.trim(),
                      dateTime: _dateCtrl.text.trim(),
                      travellers: _travellersCtrl.text.trim(),
                      name: _nameCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      notes: _reqCtrl.text.trim(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 06 Review
// ---------------------------------------------------------------------------
class V3ReviewRequestScreen extends StatefulWidget {
  final String title;
  final String route;
  final String dateTime;
  final String travellers;
  final String name;
  final String phone;
  final String email;
  final String notes;

  const V3ReviewRequestScreen({
    super.key,
    required this.title,
    required this.route,
    required this.dateTime,
    required this.travellers,
    required this.name,
    required this.phone,
    required this.email,
    required this.notes,
  });

  @override
  State<V3ReviewRequestScreen> createState() => _V3ReviewRequestScreenState();
}

class _V3ReviewRequestScreenState extends State<V3ReviewRequestScreen> {
  bool _submitting = false;

  Future<void> _submit() async {
    setState(() => _submitting = true);
    Map<String, dynamic> booking = {
      'id': 'RV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    };
    try {
      final res = await BookingService.createBooking(
        serviceType: widget.title.toLowerCase().contains('tour') ? 'tour' : 'car',
        name: widget.name.isEmpty ? 'Guest Traveller' : widget.name,
        phone: widget.phone.isEmpty ? '+91 98648 20229' : widget.phone,
        email: widget.email.isEmpty ? 'guest@rhinovoyage.com' : widget.email,
        pickupDate: widget.dateTime,
        vehicle: widget.title,
        pickupLocation: widget.route,
        travelers: widget.travellers,
        packageName: widget.title,
        details: widget.notes,
      );
      if (res['booking'] is Map<String, dynamic>) {
        booking = res['booking'];
      }
    } catch (_) {
      // Allow graceful confirmation flow even when backend server is offline
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    LocalNotificationService.showBookingSent(
      summaryTitle: widget.title,
      refCode: (booking['id'] ?? booking['_id'] ?? '').toString(),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => BookingSentScreen(
          booking: booking,
          summaryTitle: widget.title,
          dateRange: widget.dateTime,
          travelersText: '${widget.travellers} travellers',
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: V3BackButton(),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Confirm request',
                  style: AppTheme.inter(28, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 22),
              V3ListRow(
                title: widget.title,
                subtitle: 'With local driver',
                leading: const V3Thumb(
                  assetPath: 'assets/images/figma/fleet_suv.png',
                  size: 56,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 8),
              const V3ListRow(
                title: 'Fuel, toll & parking',
                subtitle: 'Included in price',
                showCheck: true,
              ),
              const SizedBox(height: 8),
              const V3ListRow(
                title: 'Confirmation',
                subtitle: 'Within 30 minutes, in app and email',
                showCheck: true,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: V3PrimaryButton(
                  label: 'Send booking request',
                  loading: _submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 08 Tours (Tab 1: Trips)
// ---------------------------------------------------------------------------
class V3ToursScreen extends StatefulWidget {
  const V3ToursScreen({super.key});

  @override
  State<V3ToursScreen> createState() => _V3ToursScreenState();
}

class _V3ToursScreenState extends State<V3ToursScreen> {
  String _filter = 'All';
  static const _filters = ['All', 'Assam', 'Meghalaya', 'Arunachal', 'More ▾'];

  @override
  Widget build(BuildContext context) {
    final items = (_filter == 'All' || _filter == 'More ▾')
        ? kV3Packages
        : kV3Packages.where((p) => p.state == _filter).toList();

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Text(
                'Tour packages',
                style: AppTheme.inter(28, weight: FontWeight.w700),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: Row(
                children: _filters.map((f) {
                  final active = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: Text(
                        f,
                        style: AppTheme.inter(
                          14,
                          weight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? AppTheme.v3Black
                              : AppTheme.v3TextSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: items.length,
                itemBuilder: (ctx, i) {
                  final pkg = items[i];
                  return V3ListRow(
                    title: pkg.title,
                    subtitle: '${pkg.duration} · from ${pkg.price}',
                    leading: V3Thumb(assetPath: pkg.image, size: 56),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => V3TourDetailScreen(package: pkg),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 09 Tour detail
// ---------------------------------------------------------------------------
class V3TourDetailScreen extends StatelessWidget {
  final V3PackageItem package;
  const V3TourDetailScreen({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 360,
                width: double.infinity,
                child: Image.asset(
                  package.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: AppTheme.v3MapTint),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, top: 8),
                  child: const V3BackButton(circular: true),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    package.title,
                    style: AppTheme.inter(26, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${package.duration} · Car & driver included',
                    style: AppTheme.inter(15, color: AppTheme.v3TextSecondary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'from ${package.price}',
                    style: AppTheme.inter(24, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.v3Surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.v3Divider,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.call_outlined,
                            size: 16,
                            color: AppTheme.v3Green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Note: This is an indicative starting price, not the actual amount. After you book, our executive will call you to share the exact fare and confirm details over the phone.',
                            style: AppTheme.inter(
                              12.5,
                              color: AppTheme.v3TextSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  V3ListRow(
                    title: 'Day-by-day plan',
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (ctx) => Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Day-by-day plan',
                                style:
                                    AppTheme.inter(20, weight: FontWeight.w700),
                              ),
                              const SizedBox(height: 14),
                              ...package.itinerary.map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    '• $line',
                                    style: AppTheme.inter(15,
                                        color: AppTheme.v3TextSecondary),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  V3PrimaryButton(
                    label: 'Book this tour',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => V3TripDetailsScreen(
                          title: package.title,
                          pickupDrop: '${package.state} Tour Package',
                          dateTime: '${package.duration} flexible dates',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  V3SecondaryButton(
                    label: 'Ask on WhatsApp',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('WhatsApp support: +91 98648 20229'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 10 Sivasagar (Premium Detailed Editorial Screen)
// ---------------------------------------------------------------------------
class V3SivasagarScreen extends StatelessWidget {
  const V3SivasagarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final landmarks = [
      (
        title: 'Rang Ghar',
        meta: '1744 AD · ~1 hr',
        desc:
            'Asia’s oldest surviving amphitheatre where Ahom royalty watched Bihu dances and traditional sports.',
        img: 'assets/images/rang-ghar.jpg',
        icon: Icons.account_balance_outlined,
      ),
      (
        title: 'Shiva Dol',
        meta: '1734 AD · ~1 hr',
        desc:
            'The tallest Shiva temple in India (104 ft), crowned with a golden kalash beside the historic Sivasagar tank.',
        img: 'assets/images/sivadol.jpg',
        icon: Icons.temple_hindu_outlined,
      ),
      (
        title: 'Talatal Ghar',
        meta: '1751 AD · ~1.5 hrs',
        desc:
            'Remarkable seven-storey Ahom palace featuring three underground levels and hidden royal escape tunnels.',
        img: '',
        icon: Icons.castle_outlined,
      ),
      (
        title: 'Charaideo Maidams',
        meta: 'UNESCO Site · ~2 hrs',
        desc:
            'Sacred vaulted burial mounds of Ahom kings and queens, revered as the Pyramids of Assam.',
        img: '',
        icon: Icons.landscape_outlined,
      ),
      (
        title: 'Joysagar Tank',
        meta: '1697 AD · ~45 min',
        desc:
            'One of India’s largest man-made lakes, ideal for peaceful golden-hour reflections and local photography.',
        img: '',
        icon: Icons.water_outlined,
      ),
    ];

    const inclusions = [
      'Private AC car with experienced local driver',
      'Flexible pickup from Sivasagar, Jorhat or Dibrugarh',
      'Fuel, tolls & parking included in fare',
    ];

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full-bleed cinematic hero
                  SizedBox(
                    height: 340,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/sivadol.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Container(color: AppTheme.v3MapTint),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.45, 1.0],
                              colors: [
                                Color(0x33000000),
                                Color(0x14000000),
                                Color(0xE00C1A13),
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20, top: 8),
                            child: const Align(
                              alignment: Alignment.topLeft,
                              child: V3BackButton(circular: true),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 24,
                          right: 24,
                          bottom: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x66111111),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  'AHOM CAPITAL · ASSAM',
                                  style: AppTheme.inter(
                                    10,
                                    weight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Sivasagar',
                                style: AppTheme.inter(
                                  34,
                                  weight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '600 years of royal Ahom heritage, sacred tanks & brick monuments',
                                style: AppTheme.inter(
                                  13.5,
                                  weight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.88),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quick facts strip
                        Row(
                          children: const [
                            Expanded(
                              child: _QuickFactChip(
                                label: 'Best time',
                                value: 'Oct – Mar',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _QuickFactChip(
                                label: 'Ideal trip',
                                value: '2 Days',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _QuickFactChip(
                                label: 'Region',
                                value: 'Upper Assam',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Overview
                        Text(
                          'About Sivasagar',
                          style: AppTheme.inter(19, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Once the proud capital of the 600-year Ahom dynasty, Sivasagar blends peaceful lakeside temples, grand royal pavilions, and UNESCO-listed royal maidams—just minutes apart with a private local chauffeur.',
                          style: AppTheme.inter(
                            14.5,
                            color: AppTheme.v3TextSecondary,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Must-visit landmarks
                        Text(
                          'Must-visit landmarks',
                          style: AppTheme.inter(19, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        ...landmarks.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.v3Surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.img.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: Image.asset(
                                        item.img,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: AppTheme.v3Green,
                                      size: 26,
                                    ),
                                  ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: AppTheme.inter(
                                          16,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.meta,
                                        style: AppTheme.inter(
                                          12,
                                          weight: FontWeight.w600,
                                          color: AppTheme.v3Green,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        item.desc,
                                        style: AppTheme.inter(
                                          13,
                                          color: AppTheme.v3TextSecondary,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // What's included
                        Text(
                          'Included with RhinoVoyage',
                          style: AppTheme.inter(19, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        ...inclusions.map(
                          (inc) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: AppTheme.v3Green,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    inc,
                                    style: AppTheme.inter(
                                      14,
                                      weight: FontWeight.w500,
                                      color: AppTheme.v3Black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Sticky bottom booking bar
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppTheme.v3Divider, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heritage trail',
                          style: AppTheme.inter(
                            12,
                            color: AppTheme.v3TextSecondary,
                          ),
                        ),
                        Text(
                          'from ₹1,999',
                          style: AppTheme.inter(
                            18,
                            weight: FontWeight.w700,
                            color: AppTheme.v3Black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: V3PrimaryButton(
                        label: 'See heritage tour',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                V3TourDetailScreen(package: kV3Packages[0]),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFactChip extends StatelessWidget {
  final String label;
  final String value;

  const _QuickFactChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.v3Surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.inter(
              11,
              color: AppTheme.v3TextSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTheme.inter(
              13.5,
              weight: FontWeight.w700,
              color: AppTheme.v3Black,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 11 Custom tour (Premium, Professional & Automatic Trip Builder)
// ---------------------------------------------------------------------------
class V3CustomTourScreen extends StatefulWidget {
  const V3CustomTourScreen({super.key});

  @override
  State<V3CustomTourScreen> createState() => _V3CustomTourScreenState();
}

class _V3CustomTourScreenState extends State<V3CustomTourScreen> {
  final _pickupCtrl = TextEditingController();
  final _customPlacesCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final Set<String> _selectedPlaces = {'Kaziranga', 'Sivasagar'};
  DateTimeRange? _dateRange;
  int _travellers = 2;
  String _vehicle = 'Sedan';
  bool _locating = false;
  bool _submitting = false;

  static const _quickPlaces = [
    'Kaziranga',
    'Sivasagar',
    'Majuli',
    'Shillong',
    'Cherrapunji',
    'Dawki',
    'Tawang',
    'Kohima',
    'Ziro',
  ];

  static const _vehicles = [
    (name: 'Sedan', seats: 'Up to 4 seats', icon: Icons.directions_car_outlined),
    (name: 'SUV / MUV', seats: 'Up to 7 seats', icon: Icons.airport_shuttle_outlined),
    (name: 'Tempo / Mini Bus', seats: '8–26 seats', icon: Icons.directions_bus_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _autoDetectPickup();
  }

  Future<void> _autoDetectPickup() async {
    if (_locating) return;
    final cached = LocationService.cachedLocation;
    setState(() {
      _locating = true;
      if (cached != null) _pickupCtrl.text = cached.label;
    });
    final res = await LocationService.detectCurrentLocation(
      onQuickResult: (q) {
        if (!mounted) return;
        setState(() => _pickupCtrl.text = q.label);
      },
    );
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (res.success) _pickupCtrl.text = res.label;
    });
  }

  void _updateTravellers(int delta) {
    final next = (_travellers + delta).clamp(1, 26);
    setState(() {
      _travellers = next;
      // Auto-recommend the right vehicle based on group size
      if (next <= 4) {
        _vehicle = 'Sedan';
      } else if (next <= 7) {
        _vehicle = 'SUV / MUV';
      } else {
        _vehicle = 'Tempo / Mini Bus';
      }
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dateRange ??
          DateTimeRange(
            start: now.add(const Duration(days: 3)),
            end: now.add(const Duration(days: 6)),
          ),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.v3Black,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppTheme.v3Black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _dateRange = picked);
    }
  }

  String get _dateSummary {
    if (_dateRange == null) return 'Select travel dates';
    final s = _dateRange!.start;
    final e = _dateRange!.end;
    final days = _dateRange!.duration.inDays + 1;
    final nights = (days - 1).clamp(0, 99);
    return '${s.day}/${s.month}/${s.year} → ${e.day}/${e.month}/${e.year}  ($days D · $nights N)';
  }

  String get _placesSummary {
    final all = <String>[..._selectedPlaces];
    final extra = _customPlacesCtrl.text.trim();
    if (extra.isNotEmpty) all.add(extra);
    return all.isEmpty ? 'Custom Northeast Tour' : all.join(', ');
  }

  Future<void> _submitQuote() async {
    setState(() => _submitting = true);
    final user = await AuthService.getCurrentUser();
    Map<String, dynamic> booking = {
      'id': 'RV-C${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
    };
    try {
      final res = await BookingService.createBooking(
        serviceType: 'custom',
        name: (user?['name'] ?? 'Guest Traveller').toString(),
        phone: (user?['phone'] ?? '').toString(),
        email: (user?['email'] ?? 'guest@rhinovoyage.com').toString(),
        pickupDate: _dateRange != null
            ? '${_dateRange!.start.day}/${_dateRange!.start.month}/${_dateRange!.start.year}'
            : 'Flexible',
        returnDate: _dateRange != null
            ? '${_dateRange!.end.day}/${_dateRange!.end.month}/${_dateRange!.end.year}'
            : '',
        vehicle: _vehicle,
        pickupLocation: _pickupCtrl.text.trim().isEmpty
            ? 'Current location'
            : _pickupCtrl.text.trim(),
        dropLocation: _placesSummary,
        travelers: '$_travellers',
        packageName: 'Custom Tour: $_placesSummary',
        details: _notesCtrl.text.trim(),
      );
      if (res['booking'] is Map<String, dynamic>) {
        booking = res['booking'];
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _submitting = false);
    LocalNotificationService.showBookingSent(
      summaryTitle: _placesSummary,
      refCode: (booking['id'] ?? booking['_id'] ?? '').toString(),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingSentScreen(
          booking: booking,
          summaryTitle: _placesSummary,
          dateRange: _dateRange == null ? 'Flexible dates' : _dateSummary,
          travelersText: '$_travellers travellers · $_vehicle',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = _dateRange != null ? _dateRange!.duration.inDays + 1 : 0;

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const V3BackButton(),
                    const SizedBox(height: 12),
                    Text(
                      'Plan your own trip',
                      style: AppTheme.inter(28, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pick your places and group size — we auto-match your vehicle & send a tailored quote by call.',
                      style: AppTheme.inter(
                        13.5,
                        color: AppTheme.v3TextSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Auto-detected Pickup
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        V3InputField(
                          label: 'STARTING FROM (AUTO-DETECTED)',
                          hint: 'Current location',
                          controller: _pickupCtrl,
                        ),
                        Positioned(
                          right: 6,
                          child: IconButton(
                            onPressed: _locating ? null : _autoDetectPickup,
                            icon: _locating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.v3Green,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location_rounded,
                                    size: 20,
                                    color: AppTheme.v3Green,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Quick destination multi-select chips
                    Text(
                      'Where do you want to go?',
                      style: AppTheme.inter(15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickPlaces.map((place) {
                        final selected = _selectedPlaces.contains(place);
                        return GestureDetector(
                          onTap: () => setState(() {
                            if (selected) {
                              _selectedPlaces.remove(place);
                            } else {
                              _selectedPlaces.add(place);
                            }
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.v3Black
                                  : AppTheme.v3Surface,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              place,
                              style: AppTheme.inter(
                                13,
                                weight: FontWeight.w600,
                                color:
                                    selected ? Colors.white : AppTheme.v3Black,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    V3InputField(
                      label: 'Other places (optional)',
                      hint: 'Add any extra towns or stops',
                      controller: _customPlacesCtrl,
                    ),
                    const SizedBox(height: 18),

                    // Date range picker
                    GestureDetector(
                      onTap: _pickDateRange,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.v3Surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: AppTheme.v3Green,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TRAVEL DATES',
                                    style: AppTheme.inter(
                                      11,
                                      weight: FontWeight.w600,
                                      color: AppTheme.v3TextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _dateSummary,
                                    style: AppTheme.inter(
                                      14.5,
                                      weight: FontWeight.w600,
                                      color: _dateRange == null
                                          ? AppTheme.v3TextMuted
                                          : AppTheme.v3Black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (days > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$days Days',
                                  style: AppTheme.inter(
                                    11.5,
                                    weight: FontWeight.w700,
                                    color: AppTheme.v3Green,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Interactive traveller stepper
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.v3Surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.group_outlined,
                            size: 20,
                            color: AppTheme.v3Green,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TRAVELLERS',
                                  style: AppTheme.inter(
                                    11,
                                    weight: FontWeight.w600,
                                    color: AppTheme.v3TextSecondary,
                                  ),
                                ),
                                Text(
                                  '$_travellers ${_travellers == 1 ? 'person' : 'people'}',
                                  style: AppTheme.inter(
                                    15,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _StepperBtn(
                            icon: Icons.remove,
                            onTap: () => _updateTravellers(-1),
                          ),
                          const SizedBox(width: 10),
                          _StepperBtn(
                            icon: Icons.add,
                            onTap: () => _updateTravellers(1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Auto-recommended vehicle selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recommended vehicle',
                          style: AppTheme.inter(15, weight: FontWeight.w700),
                        ),
                        Text(
                          'Auto-selected',
                          style: AppTheme.inter(
                            12,
                            weight: FontWeight.w600,
                            color: AppTheme.v3Green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _vehicles.map((v) {
                        final active = _vehicle == v.name;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _vehicle = v.name),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              margin: EdgeInsets.only(
                                right: v.name == 'Tempo / Mini Bus' ? 0 : 8,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.white
                                    : AppTheme.v3Surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: active
                                      ? AppTheme.v3Black
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    v.icon,
                                    size: 22,
                                    color: active
                                        ? AppTheme.v3Black
                                        : AppTheme.v3TextSecondary,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    v.name.split(' ').first,
                                    style: AppTheme.inter(
                                      12.5,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    v.seats,
                                    textAlign: TextAlign.center,
                                    style: AppTheme.inter(
                                      10.5,
                                      color: AppTheme.v3TextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    V3InputField(
                      label: 'Special preferences (optional)',
                      hint: 'Hotels, child seat, elderly-friendly pace, etc.',
                      controller: _notesCtrl,
                    ),
                    const SizedBox(height: 14),

                    // Call-based quote reassurance
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F7F4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.call_outlined,
                            size: 16,
                            color: AppTheme.v3Green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Our local travel executive will call you shortly after submission to finalize your itinerary and exact fare.',
                              style: AppTheme.inter(
                                12.5,
                                color: AppTheme.v3Black,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Sticky bottom action bar
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppTheme.v3Divider, width: 1),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_selectedPlaces.length} places · $_travellers travellers · $_vehicle',
                      style: AppTheme.inter(
                        12,
                        weight: FontWeight.w600,
                        color: AppTheme.v3TextSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    V3PrimaryButton(
                      label: 'Request a quote',
                      loading: _submitting,
                      onPressed: _submitQuote,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.v3Divider),
        ),
        child: Icon(icon, size: 18, color: AppTheme.v3Black),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12 School and corporate (Interactive Booking Flow)
// ---------------------------------------------------------------------------
class V3SchoolOfficeScreen extends StatelessWidget {
  const V3SchoolOfficeScreen({super.key});

  void _openBooking(BuildContext context, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => V3InstitutionalBookingScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: V3BackButton(),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'School & office',
                  style: AppTheme.inter(28, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Reliable daily commutes, campus excursions & corporate fleets with automatic vehicle matching.',
                  style: AppTheme.inter(
                    13.5,
                    color: AppTheme.v3TextSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              V3ListRow(
                title: 'School vehicles',
                subtitle: 'Daily pickup, excursions & events',
                leading: const V3Thumb(
                  assetPath: 'assets/images/figma/fleet_bus.png',
                  size: 56,
                  fit: BoxFit.contain,
                ),
                onTap: () => _openBooking(context, 'School vehicles'),
              ),
              const SizedBox(height: 10),
              V3ListRow(
                title: 'Corporate rentals',
                subtitle: 'Staff commute, airport & business travel',
                leading: const V3Thumb(
                  assetPath: 'assets/images/figma/fleet_suv.png',
                  size: 56,
                  fit: BoxFit.contain,
                ),
                onTap: () => _openBooking(context, 'Corporate rentals'),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F7F4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Why institutions choose RhinoVoyage',
                        style: AppTheme.inter(14, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ...[
                        'Verified, background-checked local drivers',
                        'GPS-tracked & well-maintained AC vehicles',
                        'Monthly GST billing & flexible contracts',
                      ].map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: AppTheme.v3Green,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  point,
                                  style: AppTheme.inter(
                                    13,
                                    color: AppTheme.v3Black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class V3InstitutionalBookingScreen extends StatefulWidget {
  final String category;
  const V3InstitutionalBookingScreen({super.key, required this.category});

  @override
  State<V3InstitutionalBookingScreen> createState() =>
      _V3InstitutionalBookingScreenState();
}

class _V3InstitutionalBookingScreenState
    extends State<V3InstitutionalBookingScreen> {
  final _orgCtrl = TextEditingController();
  final _pickupCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late String _servicePlan;
  late int _passengers;
  late String _vehicle;
  DateTime? _startDate;
  bool _locating = false;
  bool _submitting = false;

  bool get _isSchool => widget.category.toLowerCase().contains('school');

  List<String> get _plans => _isSchool
      ? const [
          'Daily pickup & drop',
          'School excursion',
          'Sports / Event',
          'Annual contract',
        ]
      : const [
          'Daily staff commute',
          'Business travel',
          'Airport transfers',
          'Monthly contract',
        ];

  static const _fleetOptions = [
    (name: 'Sedan', seats: '1–4 pax', icon: Icons.directions_car_outlined),
    (name: 'SUV / MUV', seats: '5–7 pax', icon: Icons.airport_shuttle_outlined),
    (name: 'Tempo / Mini Bus', seats: '8–26 pax', icon: Icons.directions_bus_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _servicePlan = _plans.first;
    _passengers = _isSchool ? 18 : 6;
    _vehicle = _isSchool ? 'Tempo / Mini Bus' : 'SUV / MUV';
    _prefill();
  }

  Future<void> _prefill() async {
    final user = await AuthService.getCurrentUser();
    if (mounted && user != null) {
      if (_contactNameCtrl.text.isEmpty) {
        _contactNameCtrl.text = (user['name'] ?? '').toString();
      }
      if (_phoneCtrl.text.isEmpty) {
        _phoneCtrl.text = (user['phone'] ?? '').toString();
      }
    }
    _autoDetectPickup();
  }

  Future<void> _autoDetectPickup() async {
    if (_locating) return;
    final cached = LocationService.cachedLocation;
    setState(() {
      _locating = true;
      if (cached != null && _pickupCtrl.text.isEmpty) {
        _pickupCtrl.text = cached.label;
      }
    });
    final res = await LocationService.detectCurrentLocation(
      onQuickResult: (q) {
        if (!mounted) return;
        setState(() => _pickupCtrl.text = q.label);
      },
    );
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (res.success) _pickupCtrl.text = res.label;
    });
  }

  void _updatePassengers(int delta) {
    final next = (_passengers + delta).clamp(1, 60);
    setState(() {
      _passengers = next;
      if (next <= 4) {
        _vehicle = 'Sedan';
      } else if (next <= 7) {
        _vehicle = 'SUV / MUV';
      } else {
        _vehicle = 'Tempo / Mini Bus';
      }
    });
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final user = await AuthService.getCurrentUser();
    final dateStr = _startDate != null
        ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
        : 'Flexible start date';
    final summary =
        '${widget.category} · $_servicePlan${_orgCtrl.text.trim().isNotEmpty ? ' (${_orgCtrl.text.trim()})' : ''}';

    Map<String, dynamic> booking = {
      'id': 'RV-B${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
    };

    try {
      final res = await BookingService.createBooking(
        serviceType: _isSchool ? 'school' : 'corporate',
        name: _contactNameCtrl.text.trim().isEmpty
            ? (user?['name'] ?? 'Organization Contact').toString()
            : _contactNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: (user?['email'] ?? 'corporate@rhinovoyage.com').toString(),
        pickupDate: dateStr,
        vehicle: _vehicle,
        pickupLocation: _pickupCtrl.text.trim().isEmpty
            ? 'Current location'
            : _pickupCtrl.text.trim(),
        dropLocation: _servicePlan,
        travelers: '$_passengers',
        packageName: summary,
        details:
            'Org: ${_orgCtrl.text.trim()} | Plan: $_servicePlan | Notes: ${_notesCtrl.text.trim()}',
      );
      if (res['booking'] is Map<String, dynamic>) {
        booking = res['booking'];
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _submitting = false);
    LocalNotificationService.showBookingSent(
      summaryTitle: summary,
      refCode: (booking['id'] ?? booking['_id'] ?? '').toString(),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingSentScreen(
          booking: booking,
          summaryTitle: summary,
          dateRange: dateStr,
          travelersText: '$_passengers passengers · $_vehicle',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _startDate != null
        ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
        : 'Choose start date';

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const V3BackButton(),
                    const SizedBox(height: 12),
                    Text(
                      widget.category,
                      style: AppTheme.inter(28, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select your plan & group size — we auto-assign the right fleet and confirm pricing on call.',
                      style: AppTheme.inter(
                        13.5,
                        color: AppTheme.v3TextSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Service plan chips
                    Text(
                      'Service plan',
                      style: AppTheme.inter(15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _plans.map((plan) {
                        final selected = _servicePlan == plan;
                        return GestureDetector(
                          onTap: () => setState(() => _servicePlan = plan),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.v3Black
                                  : AppTheme.v3Surface,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              plan,
                              style: AppTheme.inter(
                                13,
                                weight: FontWeight.w600,
                                color:
                                    selected ? Colors.white : AppTheme.v3Black,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    V3InputField(
                      label: _isSchool ? 'SCHOOL / COLLEGE NAME' : 'COMPANY NAME',
                      hint: _isSchool
                          ? 'Enter school or institution name'
                          : 'Enter company or office name',
                      controller: _orgCtrl,
                    ),
                    const SizedBox(height: 10),

                    // Auto-detected pickup
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        V3InputField(
                          label: 'PICKUP AREA (AUTO-DETECTED)',
                          hint: 'Current location',
                          controller: _pickupCtrl,
                        ),
                        Positioned(
                          right: 6,
                          child: IconButton(
                            onPressed: _locating ? null : _autoDetectPickup,
                            icon: _locating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.v3Green,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location_rounded,
                                    size: 20,
                                    color: AppTheme.v3Green,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Start date picker
                    GestureDetector(
                      onTap: _pickStartDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.v3Surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: AppTheme.v3Green,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'START DATE',
                                    style: AppTheme.inter(
                                      11,
                                      weight: FontWeight.w600,
                                      color: AppTheme.v3TextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dateLabel,
                                    style: AppTheme.inter(
                                      14.5,
                                      weight: FontWeight.w600,
                                      color: _startDate == null
                                          ? AppTheme.v3TextMuted
                                          : AppTheme.v3Black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Passenger stepper
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.v3Surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups_outlined,
                            size: 20,
                            color: AppTheme.v3Green,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isSchool ? 'STUDENTS / SEATS' : 'EMPLOYEES / SEATS',
                                  style: AppTheme.inter(
                                    11,
                                    weight: FontWeight.w600,
                                    color: AppTheme.v3TextSecondary,
                                  ),
                                ),
                                Text(
                                  '$_passengers passengers',
                                  style: AppTheme.inter(
                                    15,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _StepperBtn(
                            icon: Icons.remove,
                            onTap: () => _updatePassengers(-1),
                          ),
                          const SizedBox(width: 10),
                          _StepperBtn(
                            icon: Icons.add,
                            onTap: () => _updatePassengers(1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Auto-recommended vehicle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recommended fleet',
                          style: AppTheme.inter(15, weight: FontWeight.w700),
                        ),
                        Text(
                          'Auto-matched',
                          style: AppTheme.inter(
                            12,
                            weight: FontWeight.w600,
                            color: AppTheme.v3Green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _fleetOptions.map((v) {
                        final active = _vehicle == v.name;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _vehicle = v.name),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              margin: EdgeInsets.only(
                                right: v.name == 'Tempo / Mini Bus' ? 0 : 8,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.white
                                    : AppTheme.v3Surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: active
                                      ? AppTheme.v3Black
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    v.icon,
                                    size: 22,
                                    color: active
                                        ? AppTheme.v3Black
                                        : AppTheme.v3TextSecondary,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    v.name.split(' ').first,
                                    style: AppTheme.inter(
                                      12.5,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    v.seats,
                                    style: AppTheme.inter(
                                      10.5,
                                      color: AppTheme.v3TextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    V3InputField(
                      label: 'CONTACT PERSON',
                      hint: 'Your name',
                      controller: _contactNameCtrl,
                    ),
                    const SizedBox(height: 10),
                    V3InputField(
                      label: 'PHONE NUMBER',
                      hint: '+91 98648 20229',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 10),
                    V3InputField(
                      label: 'ROUTE OR NOTES (OPTIONAL)',
                      hint: 'Timings, stops, GST billing requirements...',
                      controller: _notesCtrl,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F7F4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.call_outlined,
                            size: 16,
                            color: AppTheme.v3Green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This request books your slot immediately. Our fleet executive will call you with the customized quotation & contract details.',
                              style: AppTheme.inter(
                                12.5,
                                color: AppTheme.v3Black,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppTheme.v3Divider, width: 1),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$_servicePlan · $_passengers pax · $_vehicle',
                      style: AppTheme.inter(
                        12,
                        weight: FontWeight.w600,
                        color: AppTheme.v3TextSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    V3PrimaryButton(
                      label: 'Send booking request',
                      loading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 13 Activity (Tab 2 — Live 1-to-1 Booking Updates & History)
// ---------------------------------------------------------------------------
class V3ActivityScreen extends StatefulWidget {
  const V3ActivityScreen({super.key});

  @override
  State<V3ActivityScreen> createState() => _V3ActivityScreenState();
}

class _V3ActivityScreenState extends State<V3ActivityScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = true;
  bool _isLoggedIn = true;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
    // Auto-refresh every 15s for live 1-to-1 updates from Admin Console
    _pollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _load(silent: true),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;
    if (user == null) {
      setState(() {
        _isLoggedIn = false;
        _bookings = [];
        _loading = false;
      });
      return;
    }

    if (!silent) setState(() => _loading = true);
    try {
      final res = await BookingService.getMyBookings();
      if (!mounted) return;
      final list = res['bookings'];
      if (res['success'] == true && list is List) {
        setState(() {
          _isLoggedIn = true;
          _bookings = list.whereType<Map<String, dynamic>>().toList();
          _loading = false;
        });
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _isLoggedIn = true;
      _loading = false;
    });
  }

  String _bookingTitle(Map<String, dynamic> b) {
    final pkg = (b['packageName'] ?? '').toString().trim();
    final pickup = (b['pickupLocation'] ?? '').toString().trim();
    final drop = (b['dropLocation'] ?? '').toString().trim();
    if (pickup.isNotEmpty && drop.isNotEmpty && pickup != drop) {
      return '$pickup → $drop';
    }
    if (pkg.isNotEmpty) return pkg;
    if (pickup.isNotEmpty) return pickup;
    return (b['vehicle'] ?? b['serviceType'] ?? 'RhinoVoyage Trip').toString();
  }

  String _statusLabel(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('complet')) return 'Trip completed';
    if (s.contains('cancel') || s.contains('reject')) return 'Cancelled';
    if (s.contains('driver') || s.contains('assign') || s.contains('progress')) {
      return 'Driver assigned';
    }
    if (s.contains('confirm') || s.contains('approv')) return 'Confirmed';
    return 'Waiting for confirmation';
  }

  Color _statusColor(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('complet') || s.contains('confirm') || s.contains('approv') || s.contains('driver') || s.contains('assign')) {
      return AppTheme.v3Green;
    }
    if (s.contains('cancel') || s.contains('reject')) {
      return AppTheme.errorText;
    }
    return const Color(0xFFB45309);
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = _bookings.where((b) {
      final s = (b['status'] ?? '').toString().toLowerCase();
      return !s.contains('complet') && !s.contains('cancel') && !s.contains('reject');
    }).toList();
    final past = _bookings.where((b) {
      final s = (b['status'] ?? '').toString().toLowerCase();
      return s.contains('complet') || s.contains('cancel') || s.contains('reject');
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppTheme.v3Green,
          onRefresh: () => _load(silent: false),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Activity',
                      style: AppTheme.inter(28, weight: FontWeight.w700),
                    ),
                    IconButton(
                      tooltip: 'Refresh live status',
                      onPressed: () => _load(silent: false),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppTheme.v3Green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: AppTheme.v3Green),
                  ),
                )
              else if (!_isLoggedIn)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.luggage_outlined,
                        size: 52,
                        color: AppTheme.v3TextMuted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Sign in to see live trips',
                        style: AppTheme.inter(18, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Track every booking confirmation, assigned driver & GST invoice in real time.',
                        textAlign: TextAlign.center,
                        style: AppTheme.inter(13.5, color: AppTheme.v3TextSecondary),
                      ),
                      const SizedBox(height: 20),
                      V3PrimaryButton(
                        label: 'Sign in',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        ),
                      ),
                    ],
                  ),
                )
              else if (_bookings.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.directions_car_outlined,
                        size: 52,
                        color: AppTheme.v3TextMuted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No bookings yet',
                        style: AppTheme.inter(18, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Book a car, tour package, or custom trip and watch live 1-to-1 updates appear right here.',
                        textAlign: TextAlign.center,
                        style: AppTheme.inter(13.5, color: AppTheme.v3TextSecondary),
                      ),
                      const SizedBox(height: 20),
                      V3PrimaryButton(
                        label: 'Plan a ride',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const V3WhereToScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (upcoming.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    child: Text(
                      'Upcoming (${upcoming.length})',
                      style: AppTheme.inter(
                        14.5,
                        weight: FontWeight.w700,
                        color: AppTheme.v3TextSecondary,
                      ),
                    ),
                  ),
                  ...upcoming.map((b) => _bookingTile(b)),
                ],
                if (past.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
                    child: Text(
                      'Completed & Past (${past.length})',
                      style: AppTheme.inter(
                        14.5,
                        weight: FontWeight.w700,
                        color: AppTheme.v3TextSecondary,
                      ),
                    ),
                  ),
                  ...past.map((b) => _bookingTile(b)),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _bookingTile(Map<String, dynamic> b) {
    final title = _bookingTitle(b);
    final rawStatus = (b['status'] ?? 'pending').toString();
    final label = _statusLabel(rawStatus);
    final date = (b['pickupDate'] ?? '').toString();
    final price = (b['finalPrice'] ?? b['confirmedPrice'] ?? b['price'] ?? '').toString().trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.v3Surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => V3BookingTrackingScreen(booking: b),
            ),
          );
          _load(silent: true);
        },
        child: Row(
          children: [
            const V3Thumb(
              assetPath: 'assets/images/figma/fleet_suv.png',
              size: 56,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.inter(15.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date.isNotEmpty ? '$label · $date' : label,
                    style: AppTheme.inter(
                      12.5,
                      weight: FontWeight.w600,
                      color: _statusColor(rawStatus),
                    ),
                  ),
                  if (price.isNotEmpty && price != '0') ...[
                    const SizedBox(height: 2),
                    Text(
                      'Agreed fare: $price',
                      style: AppTheme.inter(
                        12,
                        weight: FontWeight.w600,
                        color: AppTheme.v3Black,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.v3TextMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 14 Booking tracking (Live 1-to-1 Cumulative Progress & Driver Details)
// ---------------------------------------------------------------------------
class V3BookingTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> booking;
  const V3BookingTrackingScreen({super.key, required this.booking});

  @override
  State<V3BookingTrackingScreen> createState() =>
      _V3BookingTrackingScreenState();
}

class _V3BookingTrackingScreenState extends State<V3BookingTrackingScreen> {
  late Map<String, dynamic> _booking;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _booking = Map<String, dynamic>.from(widget.booking);
    _pollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refresh(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final res = await BookingService.getMyBookings();
      final list = res['bookings'];
      if (res['success'] == true && list is List) {
        final targetId = (_booking['id'] ?? _booking['_id'] ?? '').toString();
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final itemId = (item['id'] ?? item['_id'] ?? '').toString();
            if (targetId.isNotEmpty && itemId == targetId) {
              if (mounted) setState(() => _booking = item);
              break;
            }
          }
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final rawStatus = (_booking['status'] ?? 'pending').toString().toLowerCase();
    final isCancelled =
        rawStatus.contains('cancel') || rawStatus.contains('reject');
    final isCompleted = rawStatus.contains('complet');
    final hasDriver = isCompleted ||
        rawStatus.contains('driver') ||
        rawStatus.contains('assign') ||
        rawStatus.contains('progress') ||
        ((_booking['driverName'] ?? _booking['assignedDriver'] ?? '')
            .toString()
            .trim()
            .isNotEmpty);
    final isConfirmed =
        hasDriver || rawStatus.contains('confirm') || rawStatus.contains('approv');

    final steps = [
      (label: 'Request sent', done: true),
      (label: 'Confirmed', done: isConfirmed && !isCancelled),
      (label: 'Driver assigned', done: hasDriver && !isCancelled),
      (label: 'Trip completed', done: isCompleted && !isCancelled),
    ];

    final refId = (_booking['id'] ?? _booking['_id'] ?? '').toString();
    final driverName =
        (_booking['driverName'] ?? _booking['assignedDriver'] ?? '').toString();
    final driverPhone = (_booking['driverPhone'] ?? '').toString();
    final vehicleNo = (_booking['vehicleNumber'] ?? '').toString();
    final agreedPrice =
        (_booking['finalPrice'] ?? _booking['confirmedPrice'] ?? _booking['price'] ?? '')
            .toString();

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.v3Green,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const V3BackButton(),
                      IconButton(
                        tooltip: 'Refresh status',
                        onPressed: _refresh,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppTheme.v3Green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Your booking',
                    style: AppTheme.inter(28, weight: FontWeight.w700),
                  ),
                ),
                if (refId.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: Text(
                      'Ref: ${refId.length > 10 ? refId.substring(0, 10).toUpperCase() : refId.toUpperCase()} · Live updates active',
                      style: AppTheme.inter(
                        12.5,
                        weight: FontWeight.w600,
                        color: AppTheme.v3Green,
                      ),
                    ),
                  ),
                if (isCancelled)
                  Container(
                    margin: const EdgeInsets.fromLTRB(8, 14, 8, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'This booking was cancelled. Contact support for help.',
                      style: AppTheme.inter(
                        13.5,
                        weight: FontWeight.w600,
                        color: AppTheme.errorText,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                ...steps.map(
                  (s) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Text(
                          s.done ? '●' : '○',
                          style: AppTheme.inter(
                            18,
                            weight: FontWeight.w700,
                            color: s.done
                                ? AppTheme.v3Green
                                : AppTheme.v3TextMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          s.label,
                          style: AppTheme.inter(
                            18,
                            weight: s.done ? FontWeight.w700 : FontWeight.w400,
                            color: s.done
                                ? AppTheme.v3Black
                                : AppTheme.v3TextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Driver & Fare Live Summary Card
                if (driverName.isNotEmpty || (agreedPrice.isNotEmpty && agreedPrice != '0'))
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(8, 14, 8, 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F7F4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (agreedPrice.isNotEmpty && agreedPrice != '0')
                          Text(
                            'Confirmed fare: $agreedPrice',
                            style: AppTheme.inter(
                              15,
                              weight: FontWeight.w700,
                              color: AppTheme.v3Black,
                            ),
                          ),
                        if (driverName.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Driver: $driverName${driverPhone.isNotEmpty ? ' · $driverPhone' : ''}',
                            style: AppTheme.inter(13.5, weight: FontWeight.w600),
                          ),
                        ],
                        if (vehicleNo.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Vehicle No: $vehicleNo',
                            style: AppTheme.inter(
                              12.5,
                              color: AppTheme.v3TextSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                const SizedBox(height: 16),
                V3ListRow(
                  title: 'Invoice & GST billing',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InvoiceScreen(
                        bookingId: refId.isNotEmpty ? refId : 'RV-2026-01',
                      ),
                    ),
                  ),
                ),
                V3ListRow(
                  title: 'Cancellation policy',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsScreen()),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: V3PrimaryButton(
                    label: 'WhatsApp support',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('WhatsApp: +91 98648 20229'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: V3SecondaryButton(
                    label: 'Call support',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const V3HelpScreen()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15 Account (Reference-style Premium Profile Screen)
// ---------------------------------------------------------------------------
class V3AccountScreen extends StatefulWidget {
  const V3AccountScreen({super.key});

  @override
  State<V3AccountScreen> createState() => _V3AccountScreenState();
}

class _V3AccountScreenState extends State<V3AccountScreen> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await AuthService.getCurrentUser();
    if (!mounted) return;
    setState(() => _user = u);
  }

  @override
  Widget build(BuildContext context) {
    final name = (_user?['name'] ?? 'Guest Traveller').toString();
    final contact = (_user?['phone']?.toString().isNotEmpty == true)
        ? _user!['phone'].toString()
        : (_user?['email'] ?? 'Sign in to sync your trips').toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'R';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'My Personal Account',
                  style: AppTheme.inter(22, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),

              // Top Profile Card (matching reference screenshot)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Scenic circular avatar with initial overlay
                    ClipOval(
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/sivadol.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: AppTheme.v3SplashGreen,
                              ),
                            ),
                            Container(
                              color: Colors.black.withValues(alpha: 0.35),
                              alignment: Alignment.center,
                              child: Text(
                                initial,
                                style: AppTheme.inter(
                                  28,
                                  weight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.inter(
                              20,
                              weight: FontWeight.w700,
                              color: AppTheme.v3Black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () async {
                              if (_user == null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                                return;
                              }
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen(),
                                ),
                              );
                              _loadUser();
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: AppTheme.v3Green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _user == null ? 'Sign In' : 'Edit Profile',
                                  style: AppTheme.inter(
                                    13,
                                    weight: FontWeight.w600,
                                    color: AppTheme.v3Green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_outlined,
                                size: 13,
                                color: AppTheme.v3TextSecondary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  contact,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.inter(
                                    12.5,
                                    color: AppTheme.v3TextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3 Quick Action Tiles (My Trips / Reviews / Support)
              Row(
                children: [
                  Expanded(
                    child: _ProfileQuickTile(
                      icon: Icons.luggage_outlined,
                      label: 'My Trips',
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MainNavigation(initialIndex: 2),
                        ),
                        (route) => false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileQuickTile(
                      icon: Icons.star_outline_rounded,
                      label: 'Reviews',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const V3ReviewsScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileQuickTile(
                      icon: Icons.support_agent_outlined,
                      label: 'Support',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const V3HelpScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Section 1: MY TOOLKIT
              _sectionHeader('MY TOOLKIT'),
              _groupedCard([
                _profileMenuTile(
                  icon: Icons.auto_awesome_rounded,
                  title: 'Rhino AI Assistant',
                  subtitle: '24/7 itineraries, hotels, fares & help',
                  badge: 'AI',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RhinoAiScreen(),
                    ),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.work_outline_rounded,
                  title: 'View / Manage Trips',
                  subtitle: 'Track bookings, driver & invoices',
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(initialIndex: 2),
                    ),
                    (route) => false,
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Trip updates & executive call alerts',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.map_outlined,
                  title: 'Plan Custom Trip',
                  subtitle: 'Build your own Northeast itinerary',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const V3CustomTourScreen(),
                    ),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.directions_bus_outlined,
                  title: 'School & Office Transport',
                  subtitle: 'Daily commutes & institutional fleets',
                  showDivider: false,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const V3SchoolOfficeScreen(),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 20),

              // Section 2: ABOUT & SUPPORT
              _sectionHeader('ABOUT & SUPPORT'),
              _groupedCard([
                _profileMenuTile(
                  icon: Icons.rate_review_outlined,
                  title: 'Traveller Reviews',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const V3ReviewsScreen(),
                    ),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About Us',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const V3AboutScreen(),
                    ),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.headset_mic_outlined,
                  title: 'Help & Contact',
                  showDivider: false,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const V3HelpScreen(),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 20),

              // Section 3: MY SETTINGS
              _sectionHeader('MY SETTINGS'),
              _groupedCard([
                _profileMenuTile(
                  icon: Icons.notifications_active_outlined,
                  title: 'Test Lock-Screen Alert',
                  subtitle: 'Verify home & lock screen notifications',
                  badge: 'Live',
                  onTap: () async {
                    await LocalNotificationService.showNotification(
                      title: 'RhinoVoyage Alerts Active ✓',
                      body:
                          'You will receive booking confirmations, driver details & call updates right here.',
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Test alert sent to your notification bar!'),
                      ),
                    );
                  },
                ),
                _profileMenuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsScreen()),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.currency_rupee_rounded,
                  title: 'Refund Policy',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsScreen()),
                  ),
                ),
                _profileMenuTile(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  showDivider: false,
                  showChevron: false,
                  titleColor: AppTheme.errorText,
                  onTap: () async {
                    await AuthService.logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTheme.inter(
          11.5,
          weight: FontWeight.w700,
          color: AppTheme.v3TextSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _groupedCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _profileMenuTile({
    required IconData icon,
    required String title,
    String? subtitle,
    String? badge,
    bool showDivider = true,
    bool showChevron = true,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 22, color: titleColor ?? AppTheme.v3Black),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.inter(
                          15,
                          weight: FontWeight.w600,
                          color: titleColor ?? AppTheme.v3Black,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTheme.inter(
                            12,
                            color: AppTheme.v3TextSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F5EE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: AppTheme.inter(
                        11,
                        weight: FontWeight.w700,
                        color: AppTheme.v3Green,
                      ),
                    ),
                  ),
                if (showChevron)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppTheme.v3Green,
                  ),
              ],
            ),
          ),
          if (showDivider)
            const Padding(
              padding: EdgeInsets.only(left: 52, right: 16),
              child: Divider(height: 1, color: Color(0xFFF0F1F3)),
            ),
        ],
      ),
    );
  }
}

class _ProfileQuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileQuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE8EAED)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: AppTheme.v3Black),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTheme.inter(
                  12.5,
                  weight: FontWeight.w600,
                  color: AppTheme.v3Black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16 Reviews
// ---------------------------------------------------------------------------
class V3ReviewsScreen extends StatelessWidget {
  const V3ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const reviews = [
      (
        quote: 'Clean car, polite driver, fair fare.',
        author: 'Arup Jyoti Lahkar',
      ),
      (
        quote: 'Comfortable trip from Majuli to Shillong.',
        author: 'Modon Kalita',
      ),
      (
        quote: 'Smooth journey to Arunachal Pradesh.',
        author: 'Deepak Tomar',
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const V3BackButton(),
              const SizedBox(height: 12),
              Text(
                'Traveller reviews',
                style: AppTheme.inter(28, weight: FontWeight.w700),
              ),
              const SizedBox(height: 22),
              ...reviews.map(
                (r) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.v3Surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '★★★★★',
                        style: AppTheme.inter(
                          16,
                          weight: FontWeight.w700,
                          color: AppTheme.v3Black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        r.quote,
                        style: AppTheme.inter(15, weight: FontWeight.w500),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        r.author,
                        style: AppTheme.inter(
                          13,
                          color: AppTheme.v3TextSecondary,
                        ),
                      ),
                    ],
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

// ---------------------------------------------------------------------------
// 17 About
// ---------------------------------------------------------------------------
class V3AboutScreen extends StatelessWidget {
  const V3AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const highlights = [
      'Sanitised premium fleet',
      'Local expert drivers',
      'Customised tour packages',
      '24/7 roadside assistance',
    ];

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const V3BackButton(),
              const SizedBox(height: 12),
              Text(
                'About us',
                style: AppTheme.inter(28, weight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: Image.asset(
                    'assets/images/figma/dest_assam.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Assam’s travel partner for safe, rich journeys across Northeast India.',
                style: AppTheme.inter(
                  18,
                  weight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 28),
              ...highlights.map(
                (h) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    children: [
                      Text(
                        '✓',
                        style: AppTheme.inter(
                          17,
                          weight: FontWeight.w700,
                          color: AppTheme.v3Green,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        h,
                        style: AppTheme.inter(16, weight: FontWeight.w500),
                      ),
                    ],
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

// ---------------------------------------------------------------------------
// 18 Help
// ---------------------------------------------------------------------------
class V3HelpScreen extends StatelessWidget {
  const V3HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: V3BackButton(),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Help',
                  style: AppTheme.inter(28, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 20),
              const V3ListRow(
                title: '+91 9864820229',
                subtitle: 'Call us',
              ),
              const V3ListRow(
                title: '+91 9954253585',
                subtitle: 'Second line',
              ),
              const V3ListRow(
                title: 'WhatsApp',
                subtitle: 'Chat with us',
              ),
              const V3ListRow(
                title: 'info@rhinovoyage.com',
                subtitle: 'Email',
              ),
              const V3ListRow(
                title: 'LKB Road, Amulapatty',
                subtitle: 'Sivasagar, Assam 785640',
                showChevron: false,
              ),
              const V3ListRow(
                title: 'Instagram',
                subtitle: '@rhinovoyage',
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: V3SecondaryButton(
                  label: 'Back to home',
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(initialIndex: 0),
                    ),
                    (route) => false,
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
