import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class NotificationService {
  static const String baseUrl = '${ApiConfig.baseUrl}/notifications';

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> getNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        return {'success': true, 'notifications': <dynamic>[], 'unreadCount': 0};
      }

      final res = await http.get(
        Uri.parse(baseUrl),
        headers: await _headers(),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success'] == true) {
        final list = (data['notifications'] ?? data['data'] ?? []) as List;
        final unread = data['unreadCount'] ??
            list.where((n) => n['isRead'] != true && n['read'] != true).length;
        return {
          'success': true,
          'notifications': list,
          'unreadCount': unread,
        };
      }
      return {'success': false, 'notifications': <dynamic>[], 'unreadCount': 0};
    } catch (_) {
      return {'success': false, 'notifications': <dynamic>[], 'unreadCount': 0};
    }
  }

  static Future<bool> markAsRead(String id) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/$id/read'),
        headers: await _headers(),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> markAllAsRead() async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/read-all'),
        headers: await _headers(),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
