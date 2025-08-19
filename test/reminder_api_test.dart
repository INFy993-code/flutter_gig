//
// Unit tests for ReminderApi
// These tests mock HTTP responses and verify JSON parsing and endpoint usage.
// Run with: flutter test test/reminder_api_test.dart -r expanded
//
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:gigabyte/api/reminder_api.dart';

void main() {
  group('ReminderApi', () {
    test('setExpireReminders returns true on {status:1}', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), contains('/reminders/set-expire-reminders'));
        return http.Response(jsonEncode({'status': 1}), 200);
      });
      final api = ReminderApi(client: client);
      final ok = await api.setExpireReminders({'userUID': 'u1', 'expireDate': '2025-08-10'});
      expect(ok, isTrue);
    });

    test('setExpireReminders returns false on non-200', () async {
      final client = MockClient((_) async => http.Response('nope', 500));
      final api = ReminderApi(client: client);
      final ok = await api.setExpireReminders({'userUID': 'u1', 'expireDate': '2025-08-10'});
      expect(ok, isFalse);
    });

    test('getActiveReminders returns parsed list', () async {
      final payload = [
        {'type': 'expire', 'date': '2025-08-10'},
        {'type': 'promise', 'date': '2025-08-12'},
      ];
      final client = MockClient((request) async {
        expect(request.url.toString(), contains('/reminders/get-active'));
        return http.Response(jsonEncode(payload), 200);
      });
      final api = ReminderApi(client: client);
      final list = await api.getActiveReminders({'userUID': 'u1'});
      expect(list, isNotNull);
      expect(list!.length, 2);
      expect(list.first['type'], 'expire');
    });
  });
}
