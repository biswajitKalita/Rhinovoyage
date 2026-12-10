import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/catalog_service.dart';
import 'booking_engine_screen.dart';

class AirportTransferScreen extends StatefulWidget {
  const AirportTransferScreen({super.key});

  @override
  State<AirportTransferScreen> createState() => _AirportTransferScreenState();
}

class _AirportTransferScreenState extends State<AirportTransferScreen> {
  final _pickupController = TextEditingController(text: 'Guwahati LGBI Airport (GAU)');
  final _dropController = TextEditingController(text: 'Kaziranga National Park');
  final _flightController = TextEditingController();

  DateTime _pickupDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _pickupTime = const TimeOfDay(hour: 10, minute: 30);
  int _travelers = 2;
  List<FleetCategory> _fleet = CatalogService.defaultFleet;
  FleetCategory? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    _selectedVehicle = _fleet.firstWhere((c) => c.isAvailable, orElse: () => _fleet.first);
    _loadFleet();
  }

  Future<void> _loadFleet() async {
    final live = await CatalogService.getFleetCategories();
    if (!mounted) return;
    setState(() {
      _fleet = live;
      if (_selectedVehicle == null || !_fleet.any((c) => c.key == _selectedVehicle!.key && c.isAvailable)) {
        _selectedVehicle = _fleet.firstWhere((c) => c.isAvailable, orElse: () => _fleet.first);
      }
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    _flightController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _pickupDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _pickupTime);
    if (t != null) setState(() => _pickupTime = t);
  }

  void _continue() {
    final veh = _selectedVehicle;
    if (veh != null && !veh.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${veh.displayName} is temporarily unavailable.')),
      );
      return;
    }

    final flight = _flightController.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingEngineScreen(
          selectedServiceType: 'car_rental',
          initialVehicle: veh?.name ?? 'Sedan Rental',
          initialPickupLocation: _pickupController.text.trim(),
          initialDropLocation: _dropController.text.trim(),
          initialPickupDate: _pickupDate,
          initialTravelers: _travelers,
          initialTime: _pickupTime.format(context),
          initialNotes:
              'Airport Transfer${flight.isNotEmpty ? ' | Flight: $flight' : ''}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_pickupDate.day.toString().padLeft(2, '0')}/${_pickupDate.month.toString().padLeft(2, '0')}/${_pickupDate.year}';

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Our Fleet'),
              const SizedBox(height: 10),
              Text(
                'DIRECT. COMFORTABLE. TAKEN CARE OF.',
                style: AppTheme.nunito(
                  11,
                  weight: FontWeight.w700,
                  color: AppTheme.primaryGreen,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'From arrival to adventure',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'A private transfer with a professional local chauffeur.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              RhinoLabeledField(
                label: 'Pickup location',
                controller: _pickupController,
                hint: 'Guwahati LGBI Airport (GAU)',
              ),
              const SizedBox(height: 14),
              RhinoLabeledField(
                label: 'Drop destination',
                controller: _dropController,
                hint: 'Kaziranga National Park',
              ),
              const SizedBox(height: 14),
              RhinoLabeledField(
                label: 'Flight number · Optional',
                controller: _flightController,
                hint: 'Enter your flight number',
                helperText: 'Share your flight details to help coordinate your pickup.',
              ),
              const SizedBox(height: 14),

              // Date & Time pickers
              _tapField('Pickup date', dateText, _pickDate),
              const SizedBox(height: 14),
              _tapField('Pickup time', _pickupTime.format(context), _pickTime),
              const SizedBox(height: 14),

              // Travelers stepper
              Text(
                'Travelers',
                style: AppTheme.nunito(12, weight: FontWeight.w500, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 6),
              Container(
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
                      '$_travelers travelers',
                      style: AppTheme.nunito(15, weight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: () {
                            if (_travelers > 1) setState(() => _travelers--);
                          },
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: () => setState(() => _travelers++),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Vehicle category dropdown
              Text(
                'Vehicle category',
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
              const SizedBox(height: 18),

              const RhinoAssuranceBanner(
                title: 'A clear quote before you travel',
                body:
                    'Transfer pricing depends on route and vehicle. Your confirmed quote and updates appear in My Trips and email.',
                usePlayfairTitle: true,
              ),
              const SizedBox(height: 18),

              RhinoPrimaryButton(
                label: 'Continue to traveler details',
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tapField(String label, String text, VoidCallback onTap) {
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
