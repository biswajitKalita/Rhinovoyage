import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../data/packages_data.dart';

class FleetCategory {
  final String id;
  final String key;
  final String name;
  final String displayName;
  final String subtitle;
  final int basePrice;
  final String priceDisplay;
  final String localAsset;
  final String seats;
  final String status;
  final List<String> features;

  FleetCategory({
    required this.id,
    required this.key,
    required this.name,
    required this.displayName,
    required this.subtitle,
    required this.basePrice,
    required this.priceDisplay,
    required this.localAsset,
    required this.seats,
    required this.status,
    required this.features,
  });

  bool get isAvailable => status.trim().toLowerCase() == 'available';

  factory FleetCategory.fromJson(Map<String, dynamic> json) {
    final rawKey = (json['key'] ?? 'Sedan').toString();
    final keyLower = rawKey.toLowerCase();
    String asset = 'assets/images/figma/fleet_sedan.png';
    if (keyLower.contains('suv')) {
      asset = 'assets/images/figma/fleet_suv.png';
    } else if (keyLower.contains('luxury')) {
      asset = 'assets/images/figma/fleet_luxury.png';
    } else if (keyLower.contains('bus') || keyLower.contains('tempo')) {
      asset = 'assets/images/figma/fleet_bus.png';
    }

    return FleetCategory(
      id: (json['id'] ?? 'fleet_$keyLower').toString(),
      key: rawKey,
      name: (json['name'] ?? '$rawKey Rental').toString(),
      displayName: (json['displayName'] ?? rawKey.toUpperCase()).toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      basePrice: (json['basePrice'] is num)
          ? (json['basePrice'] as num).toInt()
          : int.tryParse(json['basePrice']?.toString() ?? '0') ?? 0,
      priceDisplay: (json['priceDisplay'] ?? '').toString(),
      localAsset: asset,
      seats: (json['seats'] ?? '4+1 seats').toString(),
      status: (json['status'] ?? 'Available').toString(),
      features: (json['features'] is List)
          ? List<String>.from(json['features'].map((e) => e.toString()))
          : ['Air Conditioned', 'Local Chauffeur'],
    );
  }
}

class CatalogService {
  static final List<FleetCategory> defaultFleet = [
    FleetCategory(
      id: 'fleet_sedan',
      key: 'Sedan',
      name: 'Sedan Rental',
      displayName: 'Sedan',
      subtitle: 'Swift Dzire, Honda Amaze or similar',
      basePrice: 2800,
      priceDisplay: 'Starting ₹2,800/day',
      localAsset: 'assets/images/figma/fleet_sedan.png',
      seats: '4+1 seats',
      status: 'Available',
      features: ['Air Conditioned', 'Spacious Boot Space', 'Expert Chauffeur'],
    ),
    FleetCategory(
      id: 'fleet_suv',
      key: 'SUV',
      name: 'SUV / MUV Rental',
      displayName: 'SUV / MUV',
      subtitle: 'Innova Crysta, Ertiga or similar',
      basePrice: 4500,
      priceDisplay: 'Starting ₹4,500/day',
      localAsset: 'assets/images/figma/fleet_suv.png',
      seats: '6–7 seats',
      status: 'Available',
      features: ['High Ground Clearance', 'Hill Travel Ready', 'Spacious Luggage Rack'],
    ),
    FleetCategory(
      id: 'fleet_luxury',
      key: 'Luxury',
      name: 'Luxury Sedan Rental',
      displayName: 'Luxury',
      subtitle: 'Audi, BMW, Fortuner or similar',
      basePrice: 8500,
      priceDisplay: 'Starting ₹8,500/day',
      localAsset: 'assets/images/figma/fleet_luxury.png',
      seats: '4–7 seats',
      status: 'Not Available',
      features: ['Premium Leather Interior', 'Panoramic Comfort', 'Executive Chauffeur'],
    ),
    FleetCategory(
      id: 'fleet_bus',
      key: 'Bus',
      name: 'Bus / Tempo Traveller Rental',
      displayName: 'Bus / Tempo',
      subtitle: 'Tempo Traveller / Mini Bus',
      basePrice: 12000,
      priceDisplay: 'Starting ₹12,000/day',
      localAsset: 'assets/images/figma/fleet_bus.png',
      seats: '13–26 seats',
      status: 'Available',
      features: ['Group Touring', 'Pushback Reclining Seats', 'Experienced Highway Captain'],
    ),
  ];

  static Future<List<FleetCategory>> getFleetCategories() async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/catalog/fleet?_t=$ts'),
        headers: {'Cache-Control': 'no-cache'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] is List) {
          final list = (data['data'] as List)
              .map((item) => FleetCategory.fromJson(Map<String, dynamic>.from(item)))
              .toList();
          if (list.isNotEmpty) return list;
        }
      }
    } catch (_) {}
    return defaultFleet;
  }

  static Future<List<TourPackage>> getPackages() async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/catalog/packages?_t=$ts'),
        headers: {'Cache-Control': 'no-cache'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] is List) {
          final liveList = (data['data'] as List)
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          if (liveList.isNotEmpty) {
            return liveList.map((m) {
              final key = (m['key'] ?? m['title'] ?? '').toString();
              final fallback = allPackages.firstWhere(
                (p) =>
                    p.id.toLowerCase() == key.toLowerCase() ||
                    p.title.toLowerCase() == key.toLowerCase(),
                orElse: () => allPackages.first,
              );
              return TourPackage(
                id: m['id']?.toString() ?? key,
                title: (m['title'] ?? fallback.title).toString(),
                duration: (m['duration'] ?? fallback.duration).toString(),
                price: (m['price'] ?? fallback.price).toString(),
                vehicle: (m['vehicle'] ?? fallback.vehicle).toString(),
                region: (m['region'] ?? fallback.region).toString(),
                badge: (m['badge'] ?? fallback.badge).toString(),
                status: (m['status'] ?? 'Available').toString(),
                includes: m['includes'] is List
                    ? List<String>.from(m['includes'].map((e) => e.toString()))
                    : fallback.includes,
                days: m['days'] is List && (m['days'] as List).isNotEmpty
                    ? m['days'] as List
                    : fallback.days,
              );
            }).toList();
          }
        }
      }
    } catch (_) {}
    return allPackages;
  }
}
