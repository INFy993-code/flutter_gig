import 'package:flutter_test/flutter_test.dart';
import '../lib/services/redmine_service.dart';
import '../lib/models/user.dart';

void main() {
  group('RedmineService stub', () {
    final service = const RedmineService();

    final user = User(
      uid: 123,
      fio: 'Тестовый Пользователь',
      expire: DateTime.now().add(Duration(days: 1)),
      deposit: 1,
      credit: 0,
      creditDate: DateTime(0, 0, 0),
      tariff: 'Тариф',
      tariff_sum: 1000,
    );

    test('successful submit', () async {
      await service.submitTicket(
        user: user,
        subject: 'subject',
        message: 'hello',
      );
    });

    test('submit error when subject contains error', () async {
      expect(
        () => service.submitTicket(
          user: user,
          subject: 'some error happened',
          message: 'hello',
        ),
        throwsException,
      );
    });
  });
}
