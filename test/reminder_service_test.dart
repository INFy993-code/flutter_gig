//
// Unit tests for ReminderService
// We add a tiny testing hook in ReminderService: configureForTests() to swap API and storage.
// Run with: flutter test test/reminder_service_test.dart -r expanded
//
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import 'package:gigabyte/services/reminder_service.dart';
import 'package:gigabyte/api/reminder_api.dart';
import 'package:gigabyte/storage/reminder_storage.dart';

class MockReminderApi extends Mock implements ReminderApi {}

class FakeStorage extends ReminderStorage {
  String? _expire;
  String? _credit;
  @override
  Future<void> saveExpireDate(String date) async => _expire = date;
  @override
  Future<String?> getExpireDate() async => _expire;
  @override
  Future<void> saveCreditDate(String date) async => _credit = date;
  @override
  Future<String?> getCreditDate() async => _credit;
}

// --- NEW TESTS: syncRemindersWithServer orchestration ---
class _FakeUser {
  final String uid;
  final String? expire;
  final String? creditDate;
  _FakeUser({required this.uid, this.expire, this.creditDate});
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('ReminderService (pure logic with mocks)', () {
    test('no API call if expireDate unchanged', () async {
      final api = MockReminderApi();
      final storage = FakeStorage()..saveExpireDate('2025-08-10');
      ReminderService.configureForTests(api: api, storage: storage);
      await ReminderService.scheduleExpireReminders(
        userUID: 'u1',
        expireDate: '2025-08-10',
      );
      verifyNever(() => api.setExpireReminders(any()));
    });

    test('calls API on changed expireDate and saves', () async {
      final api = MockReminderApi();
      final storage = FakeStorage()..saveExpireDate('2025-08-09');
      when(() => api.setExpireReminders(any())).thenAnswer((_) async => true);
      ReminderService.configureForTests(api: api, storage: storage);
      await ReminderService.scheduleExpireReminders(
        userUID: 'u1',
        expireDate: '2025-08-10',
      );
      verify(() => api.setExpireReminders(any())).called(1);
      expect(await storage.getExpireDate(), '2025-08-10');
    });

    test('on "0000-00-00" deletes schedule and clears storage', () async {
      final api = MockReminderApi();
      final storage = FakeStorage()..saveExpireDate('2025-08-10');
      when(
        () => api.deleteExpireReminders(any()),
      ).thenAnswer((_) async => true);
      ReminderService.configureForTests(api: api, storage: storage);
      await ReminderService.scheduleExpireReminders(
        userUID: 'u1',
        expireDate: '0000-00-00',
      );
      verify(() => api.deleteExpireReminders(any())).called(1);
      expect(await storage.getExpireDate(), '');
    });

    test('promise normalization avoids duplicate API call', () async {
      final api = MockReminderApi();
      final storage = FakeStorage()..saveCreditDate('2025-08-10');
      ReminderService.configureForTests(api: api, storage: storage);
      await ReminderService.schedulePromiseReminders(
        userUID: 'u1',
        creditDate: '2025-08-10 00:00:00',
      );
      verifyNever(() => api.setPromiseReminders(any()));
    });
  });

  group('ReminderService + real ReminderApi (MockClient HTTP)', () {
    test('integration-ish: scheduleDelayedNotification true', () async {
      final client = MockClient((req) async {
        expect(req.url.toString(), contains('/reminders/schedule-delayed'));
        return http.Response(jsonEncode({'status': 1}), 200);
      });
      final api = ReminderApi(client: client);
      final storage = FakeStorage();
      ReminderService.configureForTests(api: api, storage: storage);
      final ok = await ReminderService.scheduleDelayedNotification(
        uid: 'u1',
        title: 'Test Title',
        message: 'Test Body',
        delayMinutes: 5,
      );
      expect(ok, isTrue);
    });
  });

  group('ReminderService.syncRemindersWithServer (orchestrator)', () {
    late MockReminderApi api;
    late FakeStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      api = MockReminderApi();
      storage = FakeStorage();
      // Важно: подменяем зависимости сервиса на моки/фейки
      ReminderService.configureForTests(api: api, storage: storage);
    });

    test('ничего не вызывает, если даты совпадают с локальным кэшем', () async {
      // В SP уже лежат такие же даты
      await storage.saveExpireDate('2025-08-10');
      await storage.saveCreditDate('2025-08-12');

      final user = _FakeUser(
        uid: 'u1',
        expire: '2025-08-10',
        creditDate: '2025-08-12',
      );

      await ReminderService.syncRemindersWithServer(user);

      verifyNever(() => api.setExpireReminders(any()));
      verifyNever(() => api.setPromiseReminders(any()));
      verifyNever(() => api.deleteExpireReminders(any()));
      verifyNever(() => api.deletePromiseReminders(any()));
    });

    test('вызывает setExpireReminders один раз при изменении expire', () async {
      // В SP одна дата...
      await storage.saveExpireDate('2025-08-09');
      // ...а сервер прислал новую
      final user = _FakeUser(uid: 'u1', expire: '2025-08-10');

      when(() => api.setExpireReminders(any())).thenAnswer((_) async => true);

      await ReminderService.syncRemindersWithServer(user);

      verify(() => api.setExpireReminders(any())).called(1);
      // Локально обновили
      expect(await storage.getExpireDate(), '2025-08-10');
      // Ничего по promise не трогали
      verifyNever(() => api.setPromiseReminders(any()));
      verifyNever(() => api.deletePromiseReminders(any()));
    });

    test(
      'при creditDate = "0000-00-00" удаляет promise-расписание и чистит кэш',
      () async {
        // В SP лежит старая активная дата
        await storage.saveCreditDate('2025-08-12');

        final user = _FakeUser(
          uid: 'u1',
          expire: null,
          creditDate: '0000-00-00',
        );

        when(
          () => api.deletePromiseReminders(any()),
        ).thenAnswer((_) async => true);

        await ReminderService.syncRemindersWithServer(user);

        verify(() => api.deletePromiseReminders(any())).called(1);
        expect(await storage.getCreditDate(), '');
        // Никаких set* для promise/expire
        verifyNever(() => api.setPromiseReminders(any()));
        verifyNever(() => api.setExpireReminders(any()));
      },
    );

    test('при пустых датах ничего не вызывается', () async {
      final user = _FakeUser(uid: 'u1', expire: '', creditDate: '');

      await ReminderService.syncRemindersWithServer(user);

      verifyNever(() => api.setExpireReminders(any()));
      verifyNever(() => api.setPromiseReminders(any()));
      verifyNever(() => api.deleteExpireReminders(any()));
      verifyNever(() => api.deletePromiseReminders(any()));
    });

    test(
      'нормализация: "2025-08-10 00:00:00" == "2025-08-10" → вызова нет',
      () async {
        await storage.saveCreditDate('2025-08-10');

        final user = _FakeUser(uid: 'u1', creditDate: '2025-08-10 00:00:00');

        await ReminderService.syncRemindersWithServer(user);

        verifyNever(() => api.setPromiseReminders(any()));
        verifyNever(() => api.deletePromiseReminders(any()));
      },
    );
  });
}
