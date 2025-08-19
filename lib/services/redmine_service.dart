import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user.dart';

class RedmineService {
  const RedmineService();

  /// Заглушка отправки заявки в Redmine
  /// Имитирует сетевую задержку и успешный ответ.
  /// Для целей тестирования: если subject содержит "error", бросает Exception.
  Future<void> submitTicket({
    required User user,
    required String subject,
    required String message,
  }) async {
    // Имитация сетевой задержки
    await Future.delayed(const Duration(seconds: 1));

    // Примитивная проверка для тестирования ошибок
    if (subject.toLowerCase().contains('error')) {
      throw Exception('Искусственная ошибка отправки заявки');
    }

    if (kDebugMode) {
      debugPrint('[RedmineService] submitTicket => uid=${user.uid}, fio=${user.fio}, subject="$subject", messageLength=${message.length}');
    }
  }
}
