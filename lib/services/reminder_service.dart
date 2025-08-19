// lib/services/reminder_service.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/reminder_api.dart';
import '../storage/reminder_storage.dart';
import 'package:meta/meta.dart';

class ReminderService {
  static ReminderApi _api = ReminderApi();
  static ReminderStorage _storage = ReminderStorage();

  // Защита от параллельных вызовов (например, при hot restart + pull-to-refresh)
  static bool _expireInFlight = false;
  static bool _promiseInFlight = false;

  @visibleForTesting
  static void configureForTests({ReminderApi? api, ReminderStorage? storage}) {
    if (api != null) _api = api;
    if (storage != null) _storage = storage;
  }

  // --- helpers ---
  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  static String? _normalizeDate(String? raw) {
    if (raw == null) return null;
    final s = raw.trim();
    if (s.isEmpty || s == '0000-00-00') return null;
    try {
      final d = DateTime.parse(s.replaceFirst(' ', 'T'));
      return _fmt.format(DateTime(d.year, d.month, d.day));
    } catch (_) {
      final m = RegExp(r'(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
      if (m != null) return '${m.group(1)}-${m.group(2)}-${m.group(3)}';
      return null;
    }
  }

  // --- EXPIRE ---
  static Future<void> scheduleExpireReminders({
    required String userUID,
    required String expireDate,
  }) async {
    debugPrint(
      '🔄 scheduleExpireReminders START: userUID=$userUID, expireDate="$expireDate"',
    );

    if (_expireInFlight) {
      debugPrint('⚠️ scheduleExpireReminders: already in flight, skipping');
      return;
    }

    _expireInFlight = true;
    try {
      final newDate = _normalizeDate(expireDate);
      final saved = _normalizeDate(await _storage.getExpireDate());

      debugPrint('📅 Dates: newDate="$newDate", saved="$saved"');

      // Если новой даты нет — удаляем расписание (если было)
      if (newDate == null) {
        debugPrint('🗑️ newDate is null');
        if (saved != null) {
          debugPrint('🗑️ Deleting old schedule (saved="$saved")...');
          final ok = await _api.deleteExpireReminders({'userUID': userUID});
          debugPrint('🗑️ Delete result: $ok');
          if (ok) {
            await _storage.saveExpireDate('');
            debugPrint('✅ Storage cleared');
          } else {
            debugPrint('❌ Delete failed, storage not cleared');
          }
        } else {
          debugPrint('ℹ️ No saved date, nothing to delete');
        }
        debugPrint('🏁 scheduleExpireReminders END (newDate null)');
        return;
      }

      // Если дата не изменилась — ничего не делаем
      if (saved == newDate) {
        debugPrint('ℹ️ Date unchanged, nothing to do');
        debugPrint('🏁 scheduleExpireReminders END (no changes)');
        return;
      }

      // ⚠️ Дата ИЗМЕНИЛАСЬ: сначала удаляем старое расписание,
      // затем создаём новое. SP обновляем только при успехе set.
      if (saved != null && saved != newDate) {
        debugPrint('🔄 Date changed: "$saved" -> "$newDate"');
        debugPrint('🗑️ Deleting old schedule...');
        final ok = await _api.deleteExpireReminders({'userUID': userUID});
        debugPrint('🗑️ Delete result: $ok');
        if (ok) {
          await _storage.saveExpireDate('');
          debugPrint('✅ Old storage cleared');
        } else {
          debugPrint('❌ Delete failed, keeping old storage');
        }
      }

      debugPrint('➕ Creating new schedule...');
      final success = await _api.setExpireReminders({
        'userUID': userUID,
        'expireDate': newDate,
      });
      debugPrint('➕ Set result: $success');

      if (success) {
        await _storage.saveExpireDate(newDate);
        debugPrint('✅ New date saved to storage: "$newDate"');
      } else {
        debugPrint('❌ Set failed, storage not updated');
      }

      debugPrint('🏁 scheduleExpireReminders END (completed)');
    } catch (e) {
      debugPrint('💥 scheduleExpireReminders ERROR: $e');
      rethrow;
    } finally {
      _expireInFlight = false;
      debugPrint('🔓 _expireInFlight released');
    }
  }

  static Future<void> removeExpireReminders({required String userUID}) async {
    final ok = await _api.deleteExpireReminders({'userUID': userUID});
    if (ok) await _storage.saveExpireDate('');
  }

  // --- PROMISE ---
  static Future<void> schedulePromiseReminders({
    required String userUID,
    required String creditDate,
  }) async {
    if (_promiseInFlight) return;
    _promiseInFlight = true;
    try {
      final newDate = _normalizeDate(creditDate);
      final saved = _normalizeDate(await _storage.getCreditDate());

      if (newDate == null) {
        if (saved != null) {
          final ok = await _api.deletePromiseReminders({'userUID': userUID});
          if (ok) await _storage.saveCreditDate('');
        }
        return;
      }

      if (saved == newDate) return;

      if (saved != null && saved != newDate) {
        await _api.deletePromiseReminders({'userUID': userUID});
      }

      final success = await _api.setPromiseReminders({
        'userUID': userUID,
        'creditDate': newDate,
      });

      if (success) {
        await _storage.saveCreditDate(newDate);
      }
    } finally {
      _promiseInFlight = false;
    }
  }

  static Future<void> removePromiseReminders({required String userUID}) async {
    final ok = await _api.deletePromiseReminders({'userUID': userUID});
    if (ok) await _storage.saveCreditDate('');
  }

  // --- DELAYED (совместимость со старыми вызовами) ---
  static Future<bool> scheduleDelayedNotification({
    required String uid,
    required String title,
    required String message,
    required int delayMinutes,
  }) async {
    return await _api.setDelayedNotification({
      'userUID': uid,
      'title': title,
      'message': message,
      'delayMinutes': delayMinutes,
    });
  }

  static Future<List<Map<String, dynamic>>> getRemindersSchedule(
    String userUID,
  ) async {
    final list = await _api.getActiveReminders({'userUID': userUID});
    return list ?? [];
  }

  /// Оркестратор: сравнить SP vs сервер и синхронизировать всё
  static Future<void> syncRemindersWithServer(dynamic user) async {
    final userUID = user.uid.toString();

    await scheduleExpireReminders(
      userUID: userUID,
      expireDate: user.expire?.toString() ?? '',
    );

    await schedulePromiseReminders(
      userUID: userUID,
      creditDate: user.creditDate?.toString() ?? '',
    );
  }
}
