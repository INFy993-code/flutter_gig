import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';
import '../widgets/device_list_widget.dart';
import '../widgets/delivery_stats_widget.dart';
import '../widgets/notification_list_widget.dart';
import '../widgets/api_health_widget.dart';

class StatsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final service = context.watch<PushDeveloperService>();

    return RefreshIndicator(
      onRefresh: () async {
        await service.loadUserDevices();
        await service.loadDeliveryStats();
        await service.loadRecentNotifications();
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeviceListWidget(),
            SizedBox(height: 16),
            DeliveryStatsWidget(),
            SizedBox(height: 16),
            NotificationListWidget(),
            SizedBox(height: 16),
            ApiHealthWidget(),
          ],
        ),
      ),
    );
  }
}
