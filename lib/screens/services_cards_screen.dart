import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../components/service_card.dart';
import '../models/user.dart';
import 'payment_screen.dart';
import 'promise_payment_screen.dart';
import 'services_screen.dart';

class ServicesCardsScreen extends StatelessWidget {
  final DateTime? creditDate;
  final User user;
  final Future<void> Function()? onPromisePaymentOpened;

  const ServicesCardsScreen({
    super.key,
    this.creditDate,
    required this.user,
    this.onPromisePaymentOpened,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final creditDateStr = creditDate != null
        ? "до ${DateFormat('d MMMM', 'ru_RU').format(creditDate!)}"
        : "Открыть обещанный платёж";

    final cardWidth = 180.w;

    // Пример градиентов — слегка меняются в зависимости от темы
    final bool isDark = theme.brightness == Brightness.dark;
    final gradients = isDark
        ? [
            // Темная тема
            [Color(0xFF24273A), Color(0xFF23293A)],
            [Color(0xFF6D56A8), Color(0xFF463475)],
            [Color(0xFF245B78), Color(0xFF162C3A)],
            [Color(0xFF16776B), Color(0xFF153D38)],
          ]
        : [
            // Светлая тема — ярче, насыщеннее!
            [Color(0xFF90B9F6), Color(0xFF6595E9)],
            [Color(0xFFB6A4F7), Color(0xFF9D82D8)],
            [Color(0xFF60B9E5), Color(0xFF3995C6)],
            [Color(0xFF60E0BD), Color(0xFF29C9A5)],
          ];

    final iconColors = [
      theme.primaryColor, // Оплата
      theme.primaryColorDark, // Аванс (используй Accent, если определён)
      Colors.amber, // Услуги
      Colors.green[700]!, // История
    ];

    final cards = <Widget>[
      ServiceCard(
        icon: Icons.account_balance_wallet_rounded,
        iconColor: iconColors[0],
        title: 'Оплата',
        subtitle: 'Быстрое пополнение счёта',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentScreen()),
          );
        },
        gradient: gradients[0],
      ),
      ServiceCard(
        icon: Icons.event_note_rounded,
        iconColor: iconColors[1],
        title: 'Аванс',
        subtitle: creditDateStr,
        onTap: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => PromisePaymentScreen(
                uid: user.uid.toString(),
                creditDate: creditDate,
              ),
            ),
          );
          if (result == true) await onPromisePaymentOpened?.call();
        },
        gradient: gradients[1],
      ),
      ServiceCard(
        icon: Icons.view_list_rounded,
        iconColor: iconColors[2],
        title: 'Услуги',
        subtitle: 'Выбрать тариф или IPTV',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ServicesScreen(user: user)),
          );
        },
        gradient: gradients[2],
      ),
      ServiceCard(
        icon: Icons.history_rounded,
        iconColor: iconColors[3],
        title: 'История',
        subtitle: 'Посмотреть транзакции',
        onTap: () {},
        gradient: gradients[3],
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Сервисы",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20.sp,
                    color: theme.textTheme.bodyLarge?.color ?? Colors.white,
                  ),
                ),
                Icon(
                  Icons.swipe,
                  color:
                      theme.textTheme.bodyMedium?.color?.withOpacity(0.6) ??
                      Colors.white54,
                  size: 20.sp,
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 140.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 1.w),
              itemCount: cards.length,
              separatorBuilder: (_, __) => SizedBox(width: 14.w),
              itemBuilder: (_, i) =>
                  SizedBox(width: cardWidth, child: cards[i]),
            ),
          ),
        ],
      ),
    );
  }
}
