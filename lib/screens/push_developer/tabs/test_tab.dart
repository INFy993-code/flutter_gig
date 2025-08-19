import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/push_developer_service.dart';
import '../widgets/user_status_card.dart';

class TestTab extends StatefulWidget {
  @override
  State<TestTab> createState() => _TestTabState();
}

class _TestTabState extends State<TestTab> {
  final _titleController = TextEditingController(text: 'Тестовый пуш');
  final _messageController = TextEditingController(
    text: 'Это тестовое уведомление',
  );
  int _delayMinutes = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.watch<PushDeveloperService>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Статус пользователя
          UserStatusCard(),
          SizedBox(height: 16),

          // Форма отправки
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '📤 Отправка тестового уведомления',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildTitleField(),
                  SizedBox(height: 12),
                  _buildMessageField(),
                  SizedBox(height: 16),
                  _buildDelaySelector(),
                  SizedBox(height: 20),
                  _buildSendButton(service),
                ],
              ),
            ),
          ),
          SizedBox(height: 16),

          // Быстрые действия
          _buildQuickActions(service, theme),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Заголовок',
        border: OutlineInputBorder(),
      ),
      maxLength: 100,
    );
  }

  Widget _buildMessageField() {
    return TextField(
      controller: _messageController,
      decoration: InputDecoration(
        labelText: 'Текст сообщения',
        border: OutlineInputBorder(),
      ),
      maxLines: 3,
      maxLength: 200,
    );
  }

  Widget _buildDelaySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('⏱️ Задержка отправки'),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [0, 1, 2, 5, 10].map((minutes) {
            final isSelected = _delayMinutes == minutes;
            return FilterChip(
              label: Text(minutes == 0 ? 'Сейчас' : '$minutes мин'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _delayMinutes = minutes);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSendButton(PushDeveloperService service) {
    return ElevatedButton.icon(
      onPressed: service.isLoggedIn && !service.isSending
          ? () => _sendTestPush(service)
          : null,
      icon: service.isSending
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.send),
      label: Text(service.isSending ? 'Отправка...' : 'Отправить'),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildQuickActions(PushDeveloperService service, ThemeData theme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '⚡ Быстрые действия',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _syncDevice(service),
                  icon: Icon(Icons.sync, size: 18),
                  label: Text('Синхронизировать'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade100,
                    foregroundColor: Colors.blue.shade700,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: service.loadUserDevices,
                  icon: Icon(Icons.devices, size: 18),
                  label: Text('Обновить устройства'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade100,
                    foregroundColor: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendTestPush(PushDeveloperService service) async {
    final success = await service.sendTestPush(
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      delayMinutes: _delayMinutes,
    );

    if (mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка отправки уведомления'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _syncDevice(PushDeveloperService service) async {
    final success = await service.syncDevice();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Устройство синхронизировано' : 'Ошибка синхронизации',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
