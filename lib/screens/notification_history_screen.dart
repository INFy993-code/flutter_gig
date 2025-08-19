import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';
import '../constants.dart';

class NotificationHistoryScreen extends StatefulWidget {
  final String userUID;
  const NotificationHistoryScreen({super.key, required this.userUID});

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  List notifications = [];
  int unreadCount = 0;
  bool loading = true;

  Future<bool> fetchNotifications() async {
    setState(() => loading = true);
    try {
      // Новый URL через Laravel API
      final url = Uri.parse(
        '$apiBaseUrl/push/test/notifications?userUID=${widget.userUID}',
      );

      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json['success'] == true) {
          setState(() {
            notifications = json['notifications'] ?? [];
            unreadCount = json['unreadCount'] ?? 0;
            loading = false;
          });
          return true;
        } else {
          // API вернул success: false
          setState(() {
            loading = false;
            notifications = [];
            unreadCount = 0;
          });
          print('❌ API error: ${json['message'] ?? 'Unknown error'}');
          return false;
        }
      } else {
        setState(() {
          loading = false;
          notifications = [];
          unreadCount = 0;
        });
        print('❌ HTTP error: ${response.statusCode}');
        return false;
      }
    } catch (e, s) {
      setState(() {
        loading = false;
        notifications = [];
        unreadCount = 0;
      });
      print('❌ Ошибка загрузки уведомлений: $e\n$s');
      return false;
    }
  }

  // 🔥 ОТМЕТКА КАК ПРОЧИТАННОЕ
  Future<bool> markAsRead(int notificationId) async {
    try {
      final url = Uri.parse('$apiBaseUrl/push/test/notifications/read');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'userUID': widget.userUID,
          'notificationId': notificationId,
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final success = json['success'] == true;

        if (success) {
          // Обновляем локальный список без полной перезагрузки
          setState(() {
            notifications = notifications.map((notif) {
              if (notif['id'] == notificationId) {
                return {...notif, 'is_read': 1};
              }
              return notif;
            }).toList();

            // Пересчитываем непрочитанные
            unreadCount = notifications.where((n) => n['is_read'] == 0).length;
          });

          print('✅ Notification $notificationId marked as read');
        } else {
          print('❌ Mark as read failed: ${json['message'] ?? 'Unknown error'}');
        }

        return success;
      } else {
        print('❌ Mark as read HTTP error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Ошибка отметки как прочитанное: $e');
      return false;
    }
  }

  // 🔥 УДАЛЕНИЕ УВЕДОМЛЕНИЯ
  Future<bool> deleteNotification(int notificationId) async {
    try {
      final url = Uri.parse(
        '$apiBaseUrl/push/test/notifications/$notificationId',
      );

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'userUID': widget.userUID}),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final success = json['success'] == true;

        if (success) {
          // Удаляем из локального списка
          setState(() {
            notifications.removeWhere((notif) => notif['id'] == notificationId);
            // Пересчитываем непрочитанные
            unreadCount = notifications.where((n) => n['is_read'] == 0).length;
          });

          print('✅ Notification $notificationId deleted');
        } else {
          print('❌ Delete failed: ${json['message'] ?? 'Unknown error'}');
        }

        return success;
      } else {
        print('❌ Delete HTTP error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Ошибка удаления уведомления: $e');
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final accent = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    return Scaffold(
      appBar: AppBar(
        title: const Text("История уведомлений"),
        backgroundColor: cardColor,
        foregroundColor: textColor,
        elevation: 0.7,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: loading
          ? Center(child: CircularProgressIndicator(color: accent))
          : notifications.isEmpty
          ? Center(
              child: Text(
                "Нет уведомлений",
                style: TextStyle(color: subTextColor, fontSize: 16),
              ),
            )
          : RefreshIndicator(
              color: accent,
              onRefresh: () async {
                final ok = await fetchNotifications();
                if (ok) {
                  await NotificationService().updateNotificationsCount(
                    widget.userUID,
                  );
                }

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(
                          ok ? Icons.check_circle : Icons.error,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          ok
                              ? 'Уведомления обновлены!'
                              : 'Ошибка загрузки уведомлений',
                        ),
                      ],
                    ),
                    backgroundColor: ok ? Colors.green : Colors.redAccent,
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: notifications.length,
                itemBuilder: (context, i) {
                  final notif = notifications[i];
                  return buildNotificationCard(
                    notif,
                    cardColor,
                    accent,
                    textColor,
                    subTextColor,
                  );
                },
              ),
            ),
    );
  }

  Widget buildNotificationCard(
    Map notif,
    Color cardColor,
    Color accent,
    Color textColor,
    Color subTextColor,
  ) {
    final isRead = notif['is_read'] == 1;
    final createdAt = notif['created_at'];
    final raw = createdAt ?? '';
    DateTime date = DateTime.tryParse(raw) ?? DateTime.now();
    if (!raw.contains('+')) date = date.add(const Duration(hours: 3));
    final dateStr = DateFormat('d MMM HH:mm', 'ru').format(date);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: cardColor.withOpacity(isRead ? 0.96 : 1.0),
      elevation: isRead ? 1 : 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isRead ? Icons.notifications_none : Icons.notifications_active,
              color: isRead ? subTextColor.withOpacity(0.33) : accent,
              size: 32,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notif['title'] ?? "—",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isRead ? subTextColor : textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notif['body'] ?? "",
                    style: TextStyle(
                      fontSize: 14,
                      color: isRead
                          ? subTextColor.withOpacity(0.66)
                          : subTextColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 12,
                      color: subTextColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.mark_email_read,
                    color: isRead
                        ? subTextColor.withOpacity(0.3)
                        : Colors.green[600],
                  ),
                  onPressed: isRead ? null : () => markAsRead(notif['id']),
                  tooltip: 'Пометить как прочитанное',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => deleteNotification(notif['id']),
                  tooltip: 'Удалить',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
