import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../services/push_developer_service.dart';
import '../../../constants.dart';

class DiagnosticTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.watch<PushDeveloperService>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDiagnosticCard(service, theme, context),
          SizedBox(height: 16),
          _buildSystemInfoCard(theme),
        ],
      ),
    );
  }

  Widget _buildDiagnosticCard(
    PushDeveloperService service,
    ThemeData theme,
    BuildContext context,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '⚙️ Диагностическая информация',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.copy, size: 20),
                  onPressed: () => _copyDiagnostics(service, context),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (service.diagnosticInfo == null)
              Center(child: CircularProgressIndicator())
            else
              _buildDiagnosticContent(service.diagnosticInfo!),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticContent(Map<String, dynamic> info) {
    return Column(
      children: [
        _buildDiagnosticItem('User UID', info['userUID'] ?? 'Не авторизован'),
        _buildDiagnosticItem('Device ID', info['deviceId'] ?? 'Неизвестно'),
        _buildDiagnosticItem('FCM Token', info['fcmToken'] ?? 'Отсутствует'),
        _buildDiagnosticItem(
          'OneSignal ID',
          info['oneSignalId'] ?? 'Отсутствует',
        ),
        _buildDiagnosticItem(
          'Разрешения',
          info['hasPermission'] == true ? 'Есть' : 'Нет',
        ),
        _buildDiagnosticItem('Платформа', info['platform'] ?? 'Неизвестно'),
        _buildDiagnosticItem('API URL', info['apiBaseUrl'] ?? 'Не настроен'),
      ],
    );
  }

  Widget _buildDiagnosticItem(String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInfoCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '🖥️ Системная информация',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            _buildDiagnosticItem('API Base URL', apiBaseUrl),
            _buildDiagnosticItem('Debug Mode', 'true'),
            _buildDiagnosticItem('Flutter Version', 'SDK dependent'),
          ],
        ),
      ),
    );
  }

  void _copyDiagnostics(PushDeveloperService service, BuildContext context) {
    if (service.diagnosticInfo != null) {
      Clipboard.setData(
        ClipboardData(text: jsonEncode(service.diagnosticInfo)),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Диагностика скопирована')));
    }
  }
}
