import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';

class UserStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final service = context.watch<PushDeveloperService>();

    final isLoggedIn = service.isLoggedIn;
    final userUID = service.currentUserUID;

    return Card(
      color: isLoggedIn
          ? (isDark ? Colors.green.withOpacity(0.15) : Colors.green.shade50)
          : (isDark ? Colors.red.withOpacity(0.15) : Colors.red.shade50),
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isLoggedIn
              ? (isDark
                    ? Colors.green.withOpacity(0.3)
                    : Colors.green.withOpacity(0.2))
              : (isDark
                    ? Colors.red.withOpacity(0.3)
                    : Colors.red.withOpacity(0.2)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              isLoggedIn ? Icons.check_circle : Icons.error,
              color: isLoggedIn
                  ? (isDark ? Colors.green.shade400 : Colors.green.shade700)
                  : (isDark ? Colors.red.shade400 : Colors.red.shade700),
              size: 24,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLoggedIn ? 'Пользователь авторизован' : 'Нет авторизации',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isLoggedIn
                          ? (isDark
                                ? Colors.green.shade300
                                : Colors.green.shade700)
                          : (isDark
                                ? Colors.red.shade300
                                : Colors.red.shade700),
                    ),
                  ),
                  if (userUID != null)
                    Text(
                      'UID: $userUID',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(
                          0.7,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
