import 'package:flutter/material.dart';
import 'package:gigabyte/services/reminder_service.dart';
import '../services/promise_payment_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/user_provider.dart';

class PromisePaymentScreen extends StatefulWidget {
  final String uid;
  final DateTime? creditDate; // если null — платёж неактивен

  const PromisePaymentScreen({super.key, required this.uid, this.creditDate});

  @override
  State<PromisePaymentScreen> createState() => _PromisePaymentScreenState();
}

class _PromisePaymentScreenState extends State<PromisePaymentScreen> {
  bool isAgreed = false;
  bool loading = false;
  late DateTime? creditDate;

  @override
  void initState() {
    super.initState();
    creditDate = widget.creditDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;
    final accent = theme.primaryColor;

    final isActive = creditDate != null;
    final formattedDate = creditDate != null
        ? "${creditDate!.day.toString().padLeft(2, '0')} ${_monthName(creditDate!.month)}"
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Обещанный платёж'),
        backgroundColor: cardColor,
        foregroundColor: textColor,
        elevation: 0.8,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(18),
            child: isActive
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "⏳ Обещанный платёж уже активен!",
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Действует до $formattedDate.\nПожалуйста, пополните счёт до этого срока, чтобы избежать приостановки услуг.",
                        style: TextStyle(
                          color: subTextColor,
                          fontSize: 16,
                          height: 1.35,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Условия услуги:",
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Если закончился срок действия пакета и нет возможности пополнить счёт, а интернет нужен прямо сейчас — активируйте “Обещанный платёж”.\n\n'
                        'Услуга даёт доступ к интернету на 7 дней при отсутствии задолженности. За это время нужно пополнить баланс, иначе доступ будет приостановлен до полного погашения.',
                        style: TextStyle(
                          color: subTextColor,
                          fontSize: 16,
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Checkbox(
                            value: isAgreed,
                            onChanged: (val) {
                              setState(() => isAgreed = val ?? false);
                            },
                            activeColor: accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              'С условиями согласен',
                              style: TextStyle(color: textColor, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (isAgreed)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: loading
                                ? null
                                : () async {
                                    setState(() => loading = true);
                                    try {
                                      final result =
                                          await PromisePaymentService.openPromisePayment(
                                            uid: widget.uid,
                                          );
                                      if (!mounted) return;
                                      setState(() => loading = false);

                                      await showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: cardColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          title: Text(
                                            result['status'] == 1
                                                ? '✅ Успех'
                                                : '❌ Ошибка',
                                            style: TextStyle(
                                              color: result['status'] == 1
                                                  ? Colors.green
                                                  : Colors.redAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          content: Text(
                                            result['message'],
                                            style: TextStyle(color: textColor),
                                          ),
                                          actions: [
                                            TextButton(
                                              child: const Text('OK'),
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (result['status'] == 1) {
                                        Navigator.pop(context, true);
                                      }
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() => loading = false);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Ошибка: $e'),
                                          backgroundColor: Colors.redAccent,
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: loading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Открыть обещанный платёж",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }
}
