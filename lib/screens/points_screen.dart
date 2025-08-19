import 'package:flutter/material.dart';

class PointsScreen extends StatefulWidget {
  const PointsScreen({Key? key}) : super(key: key);

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  final int points = 1234; // Баллы (заглушка)
  String search = "";

  final List<Map<String, String>> cafes = [
    {'name': 'Эфсане', 'desc': 'Аутентичное кафе с домашней кухней.'},
    {'name': 'Алие', 'desc': 'Современное кафе для встреч и уюта.'},
    {'name': 'Ашлама', 'desc': 'Традиционный интерьер и крымские блюда.'},
  ];

  final List<Map<String, String>> shops = [
    {'name': 'DNS', 'desc': 'Сеть магазинов техники и электроники.'},
    {'name': 'Профит', 'desc': 'Техника для дома и офиса, выгодные цены.'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.primaryColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;
    final background = theme.scaffoldBackgroundColor;

    // Фильтрация заведений по поиску
    List<Map<String, String>> filteredCafes = cafes
        .where(
          (item) =>
              item['name']!.toLowerCase().contains(search.toLowerCase()) ||
              item['desc']!.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();

    List<Map<String, String>> filteredShops = shops
        .where(
          (item) =>
              item['name']!.toLowerCase().contains(search.toLowerCase()) ||
              item['desc']!.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Мои баллы'),
        centerTitle: true,
        backgroundColor: background,
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        children: [
          // Баллы и кнопка
          Card(
            color: cardColor,
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Ваш баланс баллов',
                    style: TextStyle(fontSize: 19, color: subTextColor),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$points',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: accent,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'В будущем: оплата баллами и QR-сканер!',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: const Text('Оплатить баллами'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Поиск
          TextField(
            style: TextStyle(color: textColor, fontSize: 16),
            cursorColor: accent,
            decoration: InputDecoration(
              hintText: 'Поиск по заведению',
              hintStyle: TextStyle(color: subTextColor.withOpacity(0.7)),
              prefixIcon: Icon(Icons.search, color: accent),
              filled: true,
              fillColor: cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() => search = value);
            },
          ),
          const SizedBox(height: 18),
          // Кафе
          if (filteredCafes.isNotEmpty) ...[
            _CategoryHeader(
              title: 'Кафе',
              icon: Icons.local_cafe_rounded,
              accent: accent,
            ),
            ...filteredCafes
                .map(
                  (item) => _PlaceCard(
                    name: item['name']!,
                    desc: item['desc']!,
                    accent: accent,
                    cardColor: cardColor,
                    textColor: textColor,
                    subTextColor: subTextColor,
                  ),
                )
                .toList(),
            const SizedBox(height: 20),
          ],
          // Техника
          if (filteredShops.isNotEmpty) ...[
            _CategoryHeader(
              title: 'Техника',
              icon: Icons.devices_other_rounded,
              accent: accent,
            ),
            ...filteredShops
                .map(
                  (item) => _PlaceCard(
                    name: item['name']!,
                    desc: item['desc']!,
                    accent: accent,
                    cardColor: cardColor,
                    textColor: textColor,
                    subTextColor: subTextColor,
                  ),
                )
                .toList(),
          ],
          if (filteredCafes.isEmpty && filteredShops.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Нет заведений по вашему запросу',
                  style: TextStyle(color: subTextColor.withOpacity(0.85)),
                ),
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  const _CategoryHeader({
    required this.title,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final String name;
  final String desc;
  final Color accent;
  final Color cardColor;
  final Color textColor;
  final Color subTextColor;

  const _PlaceCard({
    required this.name,
    required this.desc,
    required this.accent,
    required this.cardColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardColor,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.image, color: accent, size: 28),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 16.5,
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            desc,
            style: TextStyle(fontSize: 13.2, color: subTextColor, height: 1.18),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          color: accent,
          size: 21,
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('В будущем: подробности по "$name"!')),
          );
        },
      ),
    );
  }
}
