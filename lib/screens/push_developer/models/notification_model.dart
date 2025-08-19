import 'package:flutter/material.dart';

class NotificationModel {
  final String title;
  final String type;
  final NotificationStatus status;
  final DateTime createdAt;
  final DateTime? deliveredAt;

  NotificationModel({
    required this.title,
    required this.type,
    required this.status,
    required this.createdAt,
    this.deliveredAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      title: json['title'] ?? 'Без заголовка',
      type: json['type'] ?? '',
      status: NotificationStatus.fromString(json['status'] ?? 'unknown'),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      deliveredAt: json['delivered_at'] != null
          ? DateTime.tryParse(json['delivered_at'])
          : null,
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) return 'только что';
    if (diff.inHours < 1) return '${diff.inMinutes} мин назад';
    if (diff.inDays < 1) return '${diff.inHours} ч назад';
    if (diff.inDays < 7) return '${diff.inDays} дн назад';
    return createdAt.toLocal().toString().split(' ')[0];
  }
}

enum NotificationStatus {
  delivered,
  pending,
  processing,
  failed,
  unknown;

  static NotificationStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return NotificationStatus.delivered;
      case 'pending':
        return NotificationStatus.pending;
      case 'processing':
        return NotificationStatus.processing;
      case 'failed':
        return NotificationStatus.failed;
      default:
        return NotificationStatus.unknown;
    }
  }

  Color get color {
    switch (this) {
      case NotificationStatus.delivered:
        return Colors.green;
      case NotificationStatus.pending:
        return Colors.orange;
      case NotificationStatus.processing:
        return Colors.blue;
      case NotificationStatus.failed:
        return Colors.red;
      case NotificationStatus.unknown:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationStatus.delivered:
        return Icons.check_circle;
      case NotificationStatus.pending:
        return Icons.schedule;
      case NotificationStatus.processing:
        return Icons.sync;
      case NotificationStatus.failed:
        return Icons.error;
      case NotificationStatus.unknown:
        return Icons.help;
    }
  }

  String get displayName => name.toUpperCase();
}
