import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/catalog_service.dart';
import 'booking_engine_screen.dart';

class CustomTripScreen extends StatefulWidget {
  const CustomTripScreen({super.key});

  @override
  State<CustomTripScreen> createState() => _CustomTripScreenState();
}

class _CustomTripScreenState extends State<CustomTripScreen> {
  final _startController = TextEditingController(text: 'Sivasagar, Assam');
  final _routeController = TextEditingController(text: 'Kaziranga → Shillong → Cherrapunji');
  final _dropController = TextEditingController(text: 'Sivasagar, Assam');
  final _notesController = TextEditingController();

  DateTime _pickupDate = DateTime.now().add(const Duration(days: 3));
  int _totalDays = 6;
  int _travelers = 4;
  List<FleetCategory> _fleet = CatalogService.defaultFleet;
  FleetCategory? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    _selectedVehicle = _fleet.firstWhere(
      (f) => f.isAvailable,
      orElse: () => _fleet.first,
    );
    _loadFleet();
  }

  Future<void> _loadFleet() async {
    final live = await CatalogService.getFleetCategories();
    if (!mounted) return;
    setState(() {
      _fleet = live;
      if (_selectedVehicle == null ||
          !_fleet.any((c) => c.key == _selectedVehicle!.key && c.isAvailable)) {
        _selectedVehicle = _fleet.firstWhere(
          (c) => c.isAvailable,
          orElse: () => _fleet.first,
        );
      }
    });
  }

  @override
  void dispose() {
    _startController.dispose();
    _routeController.dispose();
    _dropController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _pickupDate = picked);
    }
  }

  void _addStopDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cream,
        title: Text('Add Route Stop', style: AppTheme.playfair(20)),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'e.g. Majuli Island or Dawki'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final stop = ctrl.text.trim();
              if (stop.isNotEmpty) {
                setState(() {
                  _routeController.text = _routeController.text.trim().isEmpty
                      ? stop
                      : '${_routeController.text.trim()} → $stop';
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add stop'),
          ),
        ],
      ),
    );
  }

  void _continueCustomTrip() {
    final veh = _selectedVehicle;
    if (veh != null && !veh.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${veh.displayName} is currently NOT AVAILABLE. Please pick Sedan, SUV or Bus.'),
        ),
      );
      return;
    }

    final returnDate = _pickupDate.add(Duration(days: _totalDays));
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingEngineScreen(
          selectedServiceType: 'both',
          initialVehicle: veh?.name ?? 'SUV / MUV Rental',
          initialPickupLocation: _startController.text.trim(),
          initialDropLocation: _dropController.text.trim(),
          initialPickupDate: _pickupDate,
          initialReturnDate: returnDate,
          initialTravelers: _travelers,
          initialNotes:
              'Route Stops: ${_routeController.text.trim()} | Duration: $_totalDays days. ${_notesController.text.trim()}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_pickupDate.day.toString().padLeft(2, '0')} ${_monthName(_pickupDate.month)} ${_pickupDate.year}';

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MADE FOR YOUR KIND OF TRAVEL',
                style: AppTheme.nunito(
                  11,
                  weight: FontWeight.w700,
                  color: AppTheme.primaryGreen,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A trip that’s truly yours',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Your places, your pace. Our local expertise.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),

              RhinoLabeledField(
                label: 'Starting point',
                controller: _startController,
                hint: 'Sivasagar, Assam',
              ),
              const SizedBox(height: 14),

              RhinoLabeledField(
                label: 'Route points',
                controller: _routeController,
                hint: 'Kaziranga → Shillong → Cherrapunji',
              ),
              const SizedBox(height: 10),

              RhinoSecondaryButton(
                label: '+ Add another stop',
                onPressed: _addStopDialog,
              ),
              const SizedBox(height: 14),

              RhinoLabeledField(
                label: 'Return / drop location',
                controller: _dropController,
                hint: 'Sivasagar, Assam',
              ),
              const SizedBox(height: 14),

              // Pickup Date Picker
              _pickerRow(
                label: 'Pickup date',
                valueText: dateText,
                onTap: _pickDate,
              ),
              const SizedBox(height: 14),

              // Total Days Stepper
              _stepperRow(
                label: 'Total days',
                valueText: '$_totalDays days',
                onMinus: () {
                  if (_totalDays > 1) setState(() => _totalDays--);
                },
                onPlus: () => setState(() => _totalDays++),
              ),
              const SizedBox(height: 14),

              // Travelers Stepper
              _stepperRow(
                label: 'Travelers',
                valueText: '$_travelers travelers',
                onMinus: () {
                  if (_travelers > 1) setState(() => _travelers--);
                },
                onPlus: () => setState(() => _travelers++),
              ),
              const SizedBox(height: 14),

              // Vehicle Type Dropdown (with Not Available marked clearly)
              Text(
                'Vehicle type',
                style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderCream),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<FleetCategory>(
                    value: _selectedVehicle,
                    isExpanded: true,
                    items: _fleet.map((cat) {
                      final avail = cat.isAvailable;
                      return DropdownMenuItem<FleetCategory>(
                        value: cat,
                        enabled: avail,
                        child: Text(
                          avail
                              ? '${cat.displayName} · ${cat.seats}'
                              : '${cat.displayName} · [NOT AVAILABLE]',
                          style: AppTheme.nunito(
                            14,
                            weight: FontWeight.w600,
                            color: avail ? AppTheme.textPrimary : AppTheme.errorText,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null && val.isAvailable) {
                        setState(() => _selectedVehicle = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),

              RhinoLabeledField(
                label: 'Special notes',
                controller: _notesController,
                hint: 'Safari permits, hotel assistance and a relaxed travel pace.',
                maxLines: 3,
              ),
              const SizedBox(height: 18),

              const RhinoAssuranceBanner(
                title: 'A route planned around you',
                body:
                    'After you submit, our executive will call you to discuss the route and finalize your trip price. Updates arrive in My Trips and email.',
                usePlayfairTitle: true,
              ),
              const SizedBox(height: 18),

              RhinoPrimaryButton(
                label: 'Continue with this custom trip',
                onPressed: _continueCustomTrip,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pickerRow({
    required String label,
    required String valueText,
    required VoidCallback onTap,
  }) {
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderCream),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  valueText,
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

  Widget _stepperRow({
    required String label,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderCream),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                valueText,
                style: AppTheme.nunito(15, weight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: onMinus,
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: onPlus,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _monthName(int m) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[(m - 1).clamp(0, 11)];
  }
}
