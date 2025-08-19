class Tariff {
  final String id;
  final String name;
  final int price;
  final String period;
  final String speed;
  final String? turboSpeed;
  final bool unlimited;
  final bool promisedPayment;
  final bool pauseFree;
  final bool supportFree;
  final String tvPackage;
  final int tvChannels;
  final int tvDevices;
  final List<String> description;

  Tariff({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.speed,
    this.turboSpeed,
    required this.unlimited,
    required this.promisedPayment,
    required this.pauseFree,
    required this.supportFree,
    required this.tvPackage,
    required this.tvChannels,
    required this.tvDevices,
    required this.description,
  });

  factory Tariff.fromJson(Map<String, dynamic> json) {
    return Tariff(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      period: json['period'],
      speed: json['speed'],
      turboSpeed: json['turbo_speed'],
      unlimited: json['unlimited'],
      promisedPayment: json['promised_payment'],
      pauseFree: json['pause_free'],
      supportFree: json['support_free'],
      tvPackage: json['tv_package'],
      tvChannels: json['tv_channels'],
      tvDevices: json['tv_devices'],
      description: List<String>.from(json['description']),
    );
  }
}
