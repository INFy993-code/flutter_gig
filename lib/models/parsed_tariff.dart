class ParsedTariff {
  final String inetTariff;
  final String iptvTariff;
  final String speed;
  final int price;
  final bool isUltraVip; // для исключения

  @override
  String toString() {
    return 'ParsedTariff(inetTariff: $inetTariff, iptvTariff: $iptvTariff, speed: $speed, price: $price, isUltraVip: $isUltraVip)';
  }

  ParsedTariff({
    required this.inetTariff,
    required this.iptvTariff,
    required this.speed,
    required this.price,
    this.isUltraVip = false,
  });
}

ParsedTariff parseTariffString(String rawTariff) {
  // Особое исключение
  if (rawTariff.startsWith('ULTRA + TV1000 VIP')) {
    final regex = RegExp(r'ULTRA \+ TV1000 VIP - ([^ ]+) - (\d+)руб');
    final match = regex.firstMatch(rawTariff);
    final speed = match?.group(1) ?? '';
    final price = int.tryParse(match?.group(2) ?? '') ?? 0;
    return ParsedTariff(
      inetTariff: 'ULTRA',
      iptvTariff: 'TV1000 VIP',
      speed: speed,
      price: price,
      isUltraVip: true,
    );
  }

  // Общий случай
  // "Премиум + Премиум HDTV - 500мбит - 1150руб"
  final regex = RegExp(r'(.+?) \+ (.+?) - (.+?) - (\d+)руб');
  final match = regex.firstMatch(rawTariff);

  if (match != null) {
    final inetTariff = match.group(1)!.trim();
    final iptvTariff = match.group(2)!.trim();
    final speed = match.group(3)!.trim();
    final price = int.tryParse(match.group(4) ?? '') ?? 0;

    return ParsedTariff(
      inetTariff: inetTariff,
      iptvTariff: iptvTariff,
      speed: speed,
      price: price,
      isUltraVip: false,
    );
  }

  // Если не распарсилось, возвращаем заглушку
  return ParsedTariff(inetTariff: '', iptvTariff: '', speed: '', price: 0);
}
