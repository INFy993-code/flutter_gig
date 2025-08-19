import 'package:flutter/material.dart';
import '../screens/notification_history_screen.dart';
import '../services/notification_service.dart';

class ProfileHeader extends StatelessWidget {
  final String fio;
  final String uid;
  final int notificationsCount;

  const ProfileHeader({
    super.key,
    required this.fio,
    required this.uid,
    this.notificationsCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final fioColor = theme.textTheme.headlineSmall?.color ?? Colors.white;
    final uidColor =
        theme.textTheme.bodyMedium?.color?.withOpacity(0.65) ??
        Colors.grey[400];
    final notifIconColor = theme.iconTheme.color ?? Colors.white;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ФИО и UID
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fio,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: fioColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "UID: $uid",
                  style: TextStyle(
                    fontSize: 13,
                    color: uidColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ValueListenableBuilder(
            valueListenable: NotificationService().notificationsCount,
            builder: (context, count, _) {
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications_none,
                      color: notifIconColor,
                      size: 28,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              NotificationHistoryScreen(userUID: uid),
                        ),
                      );
                      NotificationService().updateNotificationsCount(uid);
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 7,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          count > 9 ? '9+' : count.toString(),
                          style: TextStyle(
                            color: theme.colorScheme.onError,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
