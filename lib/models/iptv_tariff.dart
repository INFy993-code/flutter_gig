class IPTVTariff {
  final String id;
  final String name;
  final int price;
  final int channels;
  final bool hd;
  final bool premium;
  final bool tv1000;
  final bool vip;
  final List<String> features;

  IPTVTariff({
    required this.id,
    required this.name,
    required this.price,
    required this.channels,
    required this.hd,
    required this.premium,
    required this.tv1000,
    required this.vip,
    required this.features,
  });

  factory IPTVTariff.fromJson(Map<String, dynamic> json) {
    return IPTVTariff(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      channels: json['channels'],
      hd: json['hd'],
      premium: json['premium'],
      tv1000: json['tv1000'],
      vip: json['vip'],
      features: List<String>.from(json['features']),
    );
  }
}
