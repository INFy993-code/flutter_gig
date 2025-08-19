import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import '../components/web_view.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../providers/user_provider.dart';
import 'instruction_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late TextEditingController sumController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    sumController = TextEditingController();
    emailController = TextEditingController();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('payberry_email') ?? '';
    setState(() {
      emailController.text = savedEmail;
    });
  }

  Future<void> _saveEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payberry_email', email);
  }

  void _openPayberry(String uid, int sum, String email) async {
    await _saveEmail(email);

    final url = Uri.parse(
      'https://payberry.ru/pay/1043?acc=$uid&sum=$sum&email=${Uri.encodeComponent(email)}',
    );

    if (kIsWeb) {
      // 🔥 На вебе открываем в новой вкладке. Встроить нельзя из-за X-Frame-Options.
      final ok = await launchUrl(
        url,
        mode: LaunchMode.externalApplication, // на вебе — новая вкладка
        webOnlyWindowName: '_blank',
      );
      if (!ok) {
        // запасной вариант
        await launchUrl(url, webOnlyWindowName: '_self');
      }
      return; // не пушим WebView-экран
    }

    // 📱 Мобилки — открываем внутри приложения
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PaymentWebViewScreen(url: url.toString(), title: 'Оплата'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = Provider.of<UserProvider>(context).user;

    if (user == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final int recommendSum = user.deposit < 0
        ? (-user.deposit).ceil() + 1
        : (user.tariff_sum - user.deposit).ceil() + 1;

    if (sumController.text.isEmpty) {
      sumController.text = recommendSum.toString();
    }

    final cardColor = theme.cardColor;
    final accent = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white54;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Пополнение',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Информ-блок
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(
                      'UID',
                      user.uid.toString(),
                      textColor,
                      subTextColor,
                    ),
                    _infoRow('ФИО', user.fio, textColor, subTextColor),
                    _infoRow(
                      'Срок действия до',
                      user.expire != null
                          ? DateFormat('d MMMM', 'ru_RU').format(user.expire!)
                          : '—',
                      textColor,
                      subTextColor,
                    ),
                    _infoRow(
                      'Баланс',
                      '${user.deposit} ₽',
                      textColor,
                      subTextColor,
                    ),
                    _infoRow(
                      'Тариф',
                      '${user.tariff}',
                      textColor,
                      subTextColor,
                    ),
                    _infoRow(
                      'Рекомендуемая сумма',
                      '$recommendSum ₽',
                      textColor,
                      subTextColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Поле суммы
              TextField(
                controller: sumController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Сумма к оплате, ₽',
                  filled: true,
                  fillColor: cardColor,
                  labelStyle: TextStyle(color: subTextColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                style: TextStyle(color: textColor, fontSize: 18),
              ),
              const SizedBox(height: 14),

              // Email
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Ваш e-mail для чека',
                  filled: true,
                  fillColor: cardColor,
                  labelStyle: TextStyle(color: subTextColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                style: TextStyle(color: textColor, fontSize: 18),
                onChanged: _saveEmail,
              ),
              const SizedBox(height: 18),

              // Кнопка оплаты
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.payments_rounded, color: Colors.white),
                label: const Text(
                  'Оплатить',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () {
                  final int sum =
                      int.tryParse(sumController.text) ?? recommendSum;
                  _openPayberry(user.uid.toString(), sum, emailController.text);
                },
              ),
              const SizedBox(height: 20),

              // Остальные карточки
              /*  _PaymentCard(
                icon: Icons.account_balance_rounded,
                title: 'Через РНКБ Банк',
                subtitle:
                    'Быстрое пополнение в мобильном приложении РНКБ по UID.',
                onTap: () {
                  // переход на нужный экран/ссылку
                },
                cardColor: cardColor,
                textColor: textColor,
                subTextColor: subTextColor,
              ),
              const SizedBox(height: 12),
              _PaymentCard(
                icon: Icons.info_outline_rounded,
                title: 'Инструкция по оплате',
                subtitle:
                    'Пошаговая инструкция для оплаты через РНКБ и Payberry.',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InstructionScreen(),
                    ),
                  );
                },
                cardColor: cardColor,
                textColor: textColor,
                subTextColor: subTextColor,
              ), */
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
    Color textColor,
    Color subTextColor, {
    bool isMonospace = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: subTextColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              fontFamily: isMonospace ? 'RobotoMono' : null,
              letterSpacing: isMonospace ? 1.2 : 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color cardColor;
  final Color textColor;
  final Color subTextColor;

  const _PaymentCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.cardColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arrowColor = theme.brightness == Brightness.dark
        ? Colors.white38
        : Colors.grey[600];
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
          child: Row(
            children: [
              Icon(icon, size: 32, color: subTextColor.withOpacity(0.6)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: arrowColor),
            ],
          ),
        ),
      ),
    );
  }
}
