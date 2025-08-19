// lib/config/api_routes.dart
import '../constants.dart'; // const String apiBaseUrl = 'https://...';

class ApiRoutes {
  // reminders
  static const expireSet = '${apiBaseUrl}/push/reminders/expire';
  static const expireDelete =
      '${apiBaseUrl}/push/reminders/expire'; // 👈 без /delete
  static const promiseSet = '${apiBaseUrl}/push/reminders/promise';
  static const promiseDelete =
      '${apiBaseUrl}/push/reminders/promise'; // 👈 без /delete
  static const delayed = '${apiBaseUrl}/push/reminders/delayed';
  static const active = '${apiBaseUrl}/reminders/get-active';
}
