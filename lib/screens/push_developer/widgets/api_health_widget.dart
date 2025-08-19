import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';

class ApiHealthWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.watch<PushDeveloperService>();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(theme, service),
            SizedBox(height: 12),
            _buildContent(service),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, PushDeveloperService service) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '🏥 Состояние Push API',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (service.isLoadingHealth)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          IconButton(
            icon: Icon(Icons.refresh, size: 20),
            onPressed: service.loadHealthStatus,
          ),
      ],
    );
  }

  Widget _buildContent(PushDeveloperService service) {
    if (service.healthStatus == null) {
      return Center(child: CircularProgressIndicator());
    }

    final isHealthy = service.healthStatus!['success'] == true;
    final status = service.healthStatus!['status'] ?? 'unknown';
    final responseTime = service.healthStatus!['response_time'];

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHealthy ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isHealthy ? Icons.check_circle : Icons.error,
            color: isHealthy ? Colors.green : Colors.red,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHealthy ? 'API работает нормально' : 'Проблемы с API',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isHealthy
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
                Text(
                  'Статус: $status',
                  style: TextStyle(
                    color: isHealthy
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
                if (responseTime != null)
                  Text(
                    'Время ответа: ${responseTime}ms',
                    style: TextStyle(
                      color: isHealthy
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
