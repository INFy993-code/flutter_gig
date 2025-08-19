import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../services/local_notifications_service.dart';

class DebugNotificationsScreen extends StatefulWidget {
  const DebugNotificationsScreen({Key? key}) : super(key: key);

  @override
  State<DebugNotificationsScreen> createState() =>
      _DebugNotificationsScreenState();
}

class _DebugNotificationsScreenState extends State<DebugNotificationsScreen> {
  List<PendingNotificationRequest> _pending = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  Future<void> _refreshList() async {
    setState(() => _loading = true);
    final list = await LocalNotificationsService.getPendingNotifications();
    setState(() {
      _pending = list;
      _loading = false;
    });
  }

  Future<void> _removeNotif(int id) async {
    await LocalNotificationsService.cancel(id);
    await _refreshList();
  }

  Future<void> _removeAll() async {
    await LocalNotificationsService.cancelAll();
    await _refreshList();
  }

  // --- Хелпер для красивой даты на русском ---
  String formatRu(DateTime dt) {
    const months = [
      '',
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
    return '${dt.day} ${months[dt.month]}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _parsePayload(String? payload) {
    if (payload == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(payload));
    } catch (e) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- Разделение по типу уведомления ---
    List<PendingNotificationRequest> promises = [];
    List<PendingNotificationRequest> ordinary = [];

    for (var n in _pending) {
      final data = _parsePayload(n.payload);
      final type = data['notifType'] ?? '';
      if (type.toString().startsWith('promise')) {
        promises.add(n);
      } else {
        ordinary.add(n);
      }
    }

    Widget buildCard(PendingNotificationRequest n) {
      final data = _parsePayload(n.payload);
      DateTime? scheduledAt;
      if (data['scheduledAt'] != null) {
        scheduledAt = DateTime.tryParse(data['scheduledAt'])?.toLocal();
      }
      final notifType = data['notifType'] ?? '';
      String dateStr = scheduledAt != null ? formatRu(scheduledAt) : '';

      return Card(
        color: notifType.toString().startsWith('promise')
            ? (isDark ? Colors.blueGrey[800] : Colors.blue[50])
            : (isDark ? Colors.grey[850] : Colors.grey[100]),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        elevation: 2,
        child: ListTile(
          title: Text(
            n.title ?? 'Без заголовка',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ID: ${n.id}',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                  fontSize: 13,
                ),
              ),
              if (notifType.isNotEmpty)
                Text(
                  notifType,
                  style: TextStyle(
                    color: isDark ? Colors.blue[200] : Colors.blue[900],
                    fontSize: 13,
                  ),
                ),
              if (dateStr.isNotEmpty)
                Text(
                  dateStr,
                  style: TextStyle(
                    color: isDark ? Colors.orange[200] : Colors.orange[900],
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (n.body != null)
                Text(
                  n.body!,
                  style: TextStyle(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              Icons.delete,
              color: isDark ? Colors.red[300] : Colors.red,
            ),
            tooltip: 'Удалить',
            onPressed: () => _removeNotif(n.id),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Локальные уведомления'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Удалить все',
            onPressed: _pending.isEmpty ? null : _removeAll,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
            onPressed: _refreshList,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pending.isEmpty
          ? Center(
              child: Text(
                'Нет запланированных уведомлений',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 18,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (promises.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Обещанный платёж',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: isDark ? Colors.blue[200] : Colors.blue[900],
                      ),
                    ),
                  ),
                  ...promises.map(buildCard),
                ],
                if (ordinary.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Обычные уведомления',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: isDark ? Colors.orange[200] : Colors.orange[900],
                      ),
                    ),
                  ),
                  ...ordinary.map(buildCard),
                ],
              ],
            ),
    );
  }
}
