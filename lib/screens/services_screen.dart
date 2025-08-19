import 'package:flutter/material.dart';
import 'package:gigabyte/screens/iptv_tariffs_screen.dart';
import '../models/user.dart';
import 'tariffs_screen.dart';
import 'left_your_scream.dart';

class ServicesScreen extends StatelessWidget {
  final User user;
  const ServicesScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final borderRadius = BorderRadius.circular(18);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Услуги'),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: textColor,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ServiceCard(
            icon: Icons.swap_horiz,
            title: 'Сменить пакет Интернета',
            subtitle: 'Оставить заявку на смену тарифа.',
            color: cardColor,
            borderRadius: borderRadius,
            textColor: textColor,
            subTextColor: subTextColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TariffsScreen(currentTariff: user.tariff),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _ServiceCard(
            icon: Icons.tv,
            title: 'Сменить пакет IPTV',
            subtitle: 'Подберите оптимальный пакет IPTV.',
            color: cardColor,
            borderRadius: borderRadius,
            textColor: textColor,
            subTextColor: subTextColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => IPTVScreen(currentTariff: user.tariff),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _ServiceCard(
            icon: Icons.assignment_outlined,
            title: 'Оставить заявку',
            subtitle: 'Свяжитесь с поддержкой или оставьте обращение.',
            color: cardColor,
            borderRadius: borderRadius,
            textColor: textColor,
            subTextColor: subTextColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LeftYourScreamScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final BorderRadius borderRadius;
  final Color textColor;
  final Color subTextColor;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.borderRadius,
    required this.textColor,
    required this.subTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arrowColor = theme.brightness == Brightness.dark
        ? Colors.white54
        : Colors.grey[600];

    return Material(
      color: color,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 28),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(color: subTextColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: arrowColor, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
