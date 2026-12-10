import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class BookingService {
  static const String baseUrl = '${ApiConfig.baseUrl}/bookings';

  static Future<Map<String, dynamic>> createBooking({
    required String serviceType,
    required String name,
    required String phone,
    required String email,
    required String pickupDate,
    required String vehicle,
    String pickupLocation = '',
    String dropLocation = '',
    String returnDate = '',
    String pickupTime = '',
    String travelers = '2',
    String packageName = '',
    String paymentMethod = 'upi',
    String details = '',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: jsonEncode({
          'serviceType': serviceType,
          'name': name,
          'phone': phone,
          'email': email,
          'pickupDate': pickupDate,
          'vehicle': vehicle,
          'pickupLocation': pickupLocation,
          'dropLocation': dropLocation,
          'returnDate': returnDate,
          'pickupTime': pickupTime,
          'travelers': travelers,
          'packageName': packageName,
          'details': details,
          'paymentMethod': paymentMethod,
        }),
      );

      final data = jsonDecode(response.body);
      if ((response.statusCode == 201 || response.statusCode == 200) &&
          data['success'] == true) {
        return {
          'success': true,
          'booking': data['booking'],
          'message': data['message'] ?? 'Booking request sent!',
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Booking failed.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error. Please try again.',
      };
    }
  }

  static Future<Map<String, dynamic>> getMyBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        return {'success': false, 'message': 'Not logged in.'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/my-bookings'),
        headers: {'Authorization': 'Bearer $token'},
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'bookings': data['bookings'] ?? []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load bookings.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error. Please try again.'};
    }
  }
}
