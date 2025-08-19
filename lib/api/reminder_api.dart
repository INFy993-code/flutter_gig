// lib/api/reminder_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_routes.dart';
import 'package:flutter/material.dart';

class ReminderApi {
  final http.Client _client;

  ReminderApi({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _jsonHeaders => const {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Client': 'app_flutter',
  };

  // --- EXPIRE ---
  Future<bool> setExpireReminders(Map<String, dynamic> body) async {
    return _postJson(ApiRoutes.expireSet, body);
  }

  Future<bool> deleteExpireReminders(Map<String, dynamic> body) async {
    debugPrint('🌐 deleteExpireReminders START: $body');
    try {
      final result = await _postJson(
        ApiRoutes.expireDelete,
        body,
        method: 'DELETE',
      );
      debugPrint('🌐 deleteExpireReminders RESULT: $result');
      return result;
    } catch (e) {
      debugPrint('💥 deleteExpireReminders ERROR: $e');
      return false;
    }
  }

  // --- PROMISE ---
  Future<bool> setPromiseReminders(Map<String, dynamic> body) async {
    return _postJson(ApiRoutes.promiseSet, body);
  }

  Future<bool> deletePromiseReminders(Map<String, dynamic> body) async {
    return _postJson(ApiRoutes.promiseDelete, body, method: 'DELETE');
  }

  // --- DELAYED ---
  Future<bool> setDelayedNotification(Map<String, dynamic> body) async {
    return _postJson(ApiRoutes.delayed, body);
  }

  // --- ACTIVE REMINDERS ---
  Future<List<Map<String, dynamic>>?> getActiveReminders(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiRoutes.active),
            headers: _jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        }
        // иногда бэки возвращают {status, data: []}
        if (decoded is Map && decoded['data'] is List) {
          return List<Map<String, dynamic>>.from(decoded['data']);
        }
      }
      return null;
    } catch (e, st) {
      _log(e, st);
      return null;
    }
  }

  // --- PRIVATE ---
  Future<bool> _postJson(
    String endpoint,
    Map<String, dynamic> body, {
    String method = 'POST',
  }) async {
    try {
      final uri = Uri.parse(endpoint);
      final payload = jsonEncode(body);
      final m = method.toUpperCase();

      debugPrint('📤 $m to: $endpoint');
      debugPrint('📤 Body: $body');

      late http.Response response;
      if (m == 'POST') {
        response = await _client
            .post(uri, headers: _jsonHeaders, body: payload)
            .timeout(const Duration(seconds: 10));
      } else if (m == 'DELETE') {
        response = await _client
            .delete(uri, headers: _jsonHeaders, body: payload)
            .timeout(const Duration(seconds: 10));
      } else if (m == 'PUT') {
        response = await _client
            .put(uri, headers: _jsonHeaders, body: payload)
            .timeout(const Duration(seconds: 10));
      } else if (m == 'PATCH') {
        response = await _client
            .patch(uri, headers: _jsonHeaders, body: payload)
            .timeout(const Duration(seconds: 10));
      } else {
        throw UnsupportedError('Unsupported HTTP method: $method');
      }

      debugPrint('📥 Status: ${response.statusCode}');
      debugPrint('📥 Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        debugPrint('📥 Decoded: $decoded');

        if (decoded is Map) {
          // 🔥 ИСПРАВЛЯЕМ: проверяем и status, и success
          if (decoded['status'] == 1) return true;
          if (decoded['success'] == true) return true;

          // 🔥 ДОБАВЛЯЕМ: поддержка вложенной структуры Laravel
          if (decoded['data'] is Map) {
            final data = decoded['data'] as Map;
            if (data['success'] == true) return true;
          }
        }
      }

      debugPrint('❌ Request failed or wrong response format');
      return false;
    } catch (e, st) {
      debugPrint('💥 HTTP Error: $e');
      _log(e, st);
      return false;
    }
  }

  void _log(Object e, [StackTrace? st]) {
    assert(() {
      // ignore: avoid_print
      print('ReminderApi error: $e\n$st');
      return true;
    }());
  }
}
