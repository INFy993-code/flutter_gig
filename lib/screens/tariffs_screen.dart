import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/parsed_tariff.dart';
import '../models/tariffs.dart';
import '../models/iptv_tariff.dart';

class TariffsScreen extends StatefulWidget {
  final String? currentTariff;

  const TariffsScreen({super.key, required this.currentTariff});

  @override
  State<TariffsScreen> createState() => _TariffsScreenState();
}

class _TariffsScreenState extends State<TariffsScreen> {
  late Future<List<Tariff>> _tariffsFuture;
  late Future<List<IPTVTariff>> _iptvTariffsFuture;

  @override
  void initState() {
    super.initState();
    _tariffsFuture = loadTariffs();
    _iptvTariffsFuture = loadIptvTariffs();
  }

  Future<List<Tariff>> loadTariffs() async {
    final jsonStr = await rootBundle.loadString('assets/tariffs.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => Tariff.fromJson(e)).toList();
  }

  Future<List<IPTVTariff>> loadIptvTariffs() async {
    final jsonStr = await rootBundle.loadString('assets/iptv_tariffs.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => IPTVTariff.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final accent = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        title: Text(
          'Выбор тарифа',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: textColor,
          ),
        ),
        centerTitle: false,
      ),
      body: FutureBuilder<List<Tariff>>(
        future: _tariffsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: accent));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Ошибка загрузки тарифов :(\n${snapshot.error}',
                style: TextStyle(color: textColor),
              ),
            );
          }
          final tariffs = snapshot.data!;
          return FutureBuilder<List<IPTVTariff>>(
            future: _iptvTariffsFuture,
            builder: (context, iptvSnapshot) {
              if (iptvSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: accent));
              }
              if (iptvSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Ошибка IPTV: ${iptvSnapshot.error}',
                    style: TextStyle(color: textColor),
                  ),
                );
              }
              final iptvTariffs = iptvSnapshot.data!;

              final parsedTariff = parseTariffString(
                widget.currentTariff ?? '',
              );
              final IPTVTariff currentIptvTariff = iptvTariffs.firstWhere(
                (iptv) => iptv.name == parsedTariff.iptvTariff,
                orElse: () => iptvTariffs.firstWhere(
                  (iptv) => iptv.name == "Старт TV",
                  orElse: () => iptvTariffs.first,
                ),
              );

              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                itemCount: tariffs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemBuilder: (context, i) {
                  final tariff = tariffs[i];
                  final isCurrent =
                      parsedTariff != null &&
                      parsedTariff.inetTariff == tariff.name;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.ease,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isCurrent ? accent : Colors.transparent,
                        width: isCurrent ? 2.2 : 1.1,
                      ),
                      boxShadow: [
                        if (isCurrent)
                          BoxShadow(
                            color: accent.withOpacity(0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: isCurrent ? accent : subTextColor,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                tariff.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  color: textColor,
                                ),
                              ),
                              const Spacer(),
                              if (isCurrent)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Текущий',
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // --- Цена
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${tariff.price}₽',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                              Text(
                                ' /${tariff.period}',
                                style: TextStyle(
                                  color: subTextColor,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // --- Особенности тарифа
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _iconText(
                                Icons.speed,
                                '${tariff.speed}',
                                color: Colors.blue[200],
                                textColor: textColor,
                              ),
                              if (tariff.turboSpeed != null)
                                _iconText(
                                  Icons.flash_on,
                                  'ТУРБО: ${tariff.turboSpeed!}',
                                  color: Colors.greenAccent[100],
                                  textColor: textColor,
                                ),
                              _iconText(
                                Icons.tv,
                                'ТВ: x${tariff.tvDevices}',
                                color: subTextColor,
                                textColor: textColor,
                              ),
                              _iconText(
                                Icons.live_tv,
                                'Каналы: ${tariff.tvChannels}',
                                color: subTextColor,
                                textColor: textColor,
                              ),
                              _iconText(
                                Icons.verified_user,
                                tariff.tvPackage,
                                color: accent,
                                textColor: textColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // --- Преимущества
                          ...tariff.description.map(
                            (d) => Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.greenAccent,
                                  size: 18,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      color: subTextColor,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          // --- Кнопка выбора
                          if (!isCurrent)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  _showChangeDialog(
                                    context,
                                    tariff,
                                    currentIptvTariff,
                                    theme,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                child: const Text(
                                  'Выбрать тариф',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _iconText(
    IconData icon,
    String text, {
    Color? color,
    Color? textColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color ?? Colors.white54),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  void _showChangeDialog(
    BuildContext context,
    Tariff selectedTariff,
    IPTVTariff currentIptv,
    ThemeData theme,
  ) {
    final accent = theme.primaryColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    final totalFee = calculateTotalFee(
      selectedTariff: selectedTariff,
      currentIptv: currentIptv,
    );

    String text =
        'Вы точно хотите выбрать тариф "${selectedTariff.name}" за ${selectedTariff.price}₽/мес?';

    if (selectedTariff.name != "ULTRA + Премиум TV" && currentIptv.price > 0) {
      text +=
          '\n\n+ Ваш текущий IPTV: "${currentIptv.name}" (${currentIptv.price}₽/мес)'
          '\n——————\nИтого к оплате: ';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Подтвердите смену тарифа',
          style: TextStyle(color: textColor),
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: subTextColor, fontSize: 16),
            children: [
              TextSpan(text: text),
              if (selectedTariff.name != "ULTRA + Премиум TV" &&
                  currentIptv.price > 0)
                TextSpan(
                  text: '$totalFee₽/мес',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена', style: TextStyle(color: subTextColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: accent,
                  content: Text(
                    'Тариф "${selectedTariff.name}" выбран!',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );
  }

  int calculateTotalFee({
    required Tariff selectedTariff,
    required IPTVTariff currentIptv,
  }) {
    if (selectedTariff.name == "ULTRA + Премиум TV") {
      return selectedTariff.price;
    }
    if (currentIptv.name == "Старт TV" || currentIptv.price == 0) {
      return selectedTariff.price;
    }
    return selectedTariff.price + currentIptv.price;
  }

  String _tariffToString(Tariff t) =>
      '${t.name} + ${t.tvPackage} - ${t.speed} - ${t.price}руб';
}
