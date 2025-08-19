class User {
  final int uid;
  final String fio;
  final DateTime? expire;
  final double deposit;
  final double credit;
  final DateTime? creditDate;
  final String tariff;
  final int tariff_sum;

  User({
    required this.uid,
    required this.fio,
    required this.expire,
    required this.deposit,
    required this.credit,
    required this.creditDate,
    required this.tariff,
    required this.tariff_sum,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Функция безопасного парсинга даты
    DateTime? tryParseDate(String? value) {
      if (value == null || value == '0000-00-00') return null;
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }

    double parseDouble(dynamic value) {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        // Убираем пробелы и запятые-разделители тысяч
        final clean = value.replaceAll(' ', '').replaceAll(',', '');
        return double.tryParse(clean) ?? 0.0;
      }
      return 0.0;
    }

    return User(
      uid: int.tryParse(json['uid'].toString()) ?? 0,
      fio: json['fio'] ?? '',
      expire: tryParseDate(json['expire']),
      deposit: parseDouble(json['deposit']),
      credit: parseDouble(json['credit']),
      creditDate: tryParseDate(json['credit_date']),
      tariff: json['tariff'] ?? '',
      tariff_sum: int.tryParse(json['tariff_sum'].toString()) ?? 0,
    );
  }
}
