import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../constants.dart';

class AuthService {
  final String _baseUrl = apiBaseUrl;

  /// 🔥 ОБНОВЛЕНО: Новый эндпоинт логина
  Future<String?> login(String login, String password) async {
    try {
      final url = Uri.parse('$_baseUrl/user/login');
      final response = await http.post(
        url,
        body: jsonEncode({'user': login, 'password': password}),
        headers: {'Content-Type': 'application/json'},
      );

      print('🔐 Login response: ${response.statusCode}');

      final data = jsonDecode(response.body);
      if (data['status'] != -1) {
        print('✅ Login successful for user: $login');
        return data['uid'].toString();
      }

      print('❌ Login failed: ${data['message'] ?? 'Unknown error'}');
      return null;
    } catch (e) {
      print('❌ Login exception: $e');
      return null;
    }
  }

  /// 🔥 ОБНОВЛЕНО: Новый эндпоинт получения данных пользователя
  Future<User> fetchUser(String uid) async {
    try {
      final url = Uri.parse('$_baseUrl/user/get-data');
      final response = await http.post(
        url,
        body: jsonEncode({'uid': uid}),
        headers: {'Content-Type': 'application/json'},
      );

      print('👤 Fetch user response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ User data fetched successfully');
        return User.fromJson(data['user_info']);
      } else {
        print('❌ Failed to fetch user: ${response.body}');
        throw Exception('Failed to fetch user data: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Fetch user exception: $e');
      rethrow;
    }
  }
}
