# Тесты для ReminderApi и ReminderService

## Добавь зависимости

```yaml
dependencies:
  meta: ^1.12.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  test: ^1.25.0
  mocktail: ^1.0.3
```

## Хук для тестов

В `lib/services/reminder_service.dart`:

```dart
import 'package:meta/meta.dart';

class ReminderService {
  static ReminderApi _api = ReminderApi();
  static ReminderStorage _storage = ReminderStorage();

  @visibleForTesting
  static void configureForTests({
    ReminderApi? api,
    ReminderStorage? storage,
  }) {
    if (api != null) _api = api;
    if (storage != null) _storage = storage;
  }
}
```

## Запуск

```bash
flutter test -r expanded
```
