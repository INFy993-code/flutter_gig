import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:gigabyte/models/parsed_tariff.dart';
import '../models/iptv_tariff.dart';

class IPTVScreen extends StatefulWidget {
  final String? currentTariff;

  const IPTVScreen({super.key, required this.currentTariff});

  @override
  State<IPTVScreen> createState() => _IPTVScreenState();
}

class _IPTVScreenState extends State<IPTVScreen> {
  late Future<List<IPTVTariff>> _tariffsFuture;

  @override
  void initState() {
    super.initState();
    _tariffsFuture = loadTariffs();
  }

  Future<List<IPTVTariff>> loadTariffs() async {
    final jsonStr = await rootBundle.loadString('assets/iptv_tariffs.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => IPTVTariff.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.primaryColor;
    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        title: Text(
          'Пакеты IPTV',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: textColor,
          ),
        ),
      ),
      body: FutureBuilder<List<IPTVTariff>>(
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
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            itemCount: tariffs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 18),
            itemBuilder: (context, i) {
              final tariff = tariffs[i];
              final parsedIPTVTariff = parseTariffString(
                widget.currentTariff.toString(),
              );
              final isCurrent =
                  parsedIPTVTariff != null &&
                  parsedIPTVTariff.iptvTariff == tariff.name;

              return Container(
                decoration: BoxDecoration(
                  color: isCurrent
                      ? cardColor.withOpacity(
                          theme.brightness == Brightness.dark ? 1.0 : 0.92,
                        )
                      : cardColor.withOpacity(
                          theme.brightness == Brightness.dark ? 0.93 : 0.85,
                        ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isCurrent ? accent : Colors.transparent,
                    width: isCurrent ? 2.1 : 1.1,
                  ),
                  boxShadow: [
                    if (!isCurrent)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Название + иконка + ярлык
                      Row(
                        children: [
                          Icon(
                            Icons.tv,
                            color: isCurrent
                                ? accent
                                : subTextColor.withOpacity(0.33),
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tariff.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: textColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrent)
                            Container(
                              margin: const EdgeInsets.only(left: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.13),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Текущий',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.confirmation_number,
                            color: subTextColor.withOpacity(0.6),
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Каналов: ${tariff.channels}',
                            style: TextStyle(color: subTextColor, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...tariff.features.map(
                        (d) => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check,
                                color: Colors.greenAccent,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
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
                      const SizedBox(height: 18),
                      // Цена и кнопка внизу
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '${tariff.price}₽',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                          Text(
                            ' /мес',
                            style: TextStyle(color: subTextColor, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (!isCurrent)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.public, size: 19),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              _showChangeDialog(
                                context,
                                tariff,
                                cardColor,
                                subTextColor,
                                accent,
                              );
                            },
                            label: const Text(
                              'Подключить',
                              style: TextStyle(fontWeight: FontWeight.w700),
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
      ),
    );
  }

  void _showChangeDialog(
    BuildContext context,
    IPTVTariff tariff,
    Color cardColor,
    Color subTextColor,
    Color accent,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Подтвердите смену пакета',
          style: TextStyle(color: accent, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Вы точно хотите выбрать пакет "${tariff.name}" за ${tariff.price}₽/мес?',
          style: TextStyle(color: subTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Отмена',
              style: TextStyle(color: subTextColor.withOpacity(0.7)),
            ),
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
              // TODO: логика смены пакета
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: accent,
                  content: Text(
                    'Пакет "${tariff.name}" выбран!',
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
}
