// lib/web_stubs/html_stub.dart
// Стаб для мобилок, имитирующий API dart:html
class FakeDocument {
  String? cookie;
}

class FakeScreen {
  int? width;
  int? height;
}

class FakeNavigator {
  String? userAgent = 'flutter-mobile';
  List<String>? languages = const ['ru'];
  String? platform = 'mobile';
}

class FakeLocation {
  String? protocol = 'https:';
}

class FakeWindow {
  final FakeNavigator navigator = FakeNavigator();
  final FakeLocation location = FakeLocation();
  final Map<String, String> localStorage = {};
  final FakeScreen? screen = FakeScreen();
}

// 🔹 Глобальные переменные, как в dart:html
final FakeWindow window = FakeWindow();
final FakeDocument document = FakeDocument();
