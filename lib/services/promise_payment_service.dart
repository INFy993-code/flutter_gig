import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';

class PromisePaymentService {
  /// 🔥 ОБНОВЛЕНО: Новый эндпоинт обещанных платежей
  static Future<Map<String, dynamic>> openPromisePayment({
    required String uid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/user/open-promise-payment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'uid': uid}),
      );

      print('💳 Promise payment response: ${response.statusCode}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('✅ Promise payment opened successfully');
        return {
          'status': data['status'] ?? 0,
          'message': data['message'] ?? 'Операция выполнена успешно',
        };
      } else {
        print('❌ Promise payment failed: ${data['message']}');
        return {
          'status': data['status'] ?? -1,
          'message': data['message'] ?? 'Ошибка сервера',
        };
      }
    } catch (e) {
      print('❌ Promise payment exception: $e');
      return {
        'status': -1,
        'message': 'Не удалось выполнить запрос. Проверьте соединение.',
      };
    }
  }
}
