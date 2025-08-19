import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/push_developer_service.dart';
import 'tabs/test_tab.dart';
import 'tabs/stats_tab.dart';
import 'tabs/diagnostic_tab.dart';

// 🔥 ОБЕРТКА С PROVIDER - вызывается снаружи
class PushDeveloperWrapper extends StatelessWidget {
  const PushDeveloperWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PushDeveloperService(),
      child: PushDeveloperScreen(),
    );
  }
}

// 🔥 ОСНОВНОЙ ЭКРАН БЕЗ PROVIDER ЛОГИКИ
class PushDeveloperScreen extends StatefulWidget {
  const PushDeveloperScreen({Key? key}) : super(key: key);

  @override
  State<PushDeveloperScreen> createState() => _PushDeveloperScreenState();
}

class _PushDeveloperScreenState extends State<PushDeveloperScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.bug_report, color: Colors.blueAccent, size: 20),
            SizedBox(width: 8),
            Text('Push Developer'),
          ],
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: theme.textTheme.bodyLarge?.color,
        actions: [
          Consumer<PushDeveloperService>(
            builder: (context, service, _) {
              return IconButton(
                icon: service.isRefreshing
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.textTheme.bodyLarge?.color ?? Colors.black,
                          ),
                        ),
                      )
                    : Icon(Icons.refresh),
                onPressed: service.isRefreshing ? null : service.refreshAll,
                tooltip: 'Обновить все данные',
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          labelColor: isDark ? Colors.white : Colors.black87,
          unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withOpacity(
            0.6,
          ),
          tabs: [
            Tab(text: 'Тест', icon: Icon(Icons.bug_report, size: 18)),
            Tab(text: 'Статистика', icon: Icon(Icons.analytics, size: 18)),
            Tab(text: 'Диагностика', icon: Icon(Icons.settings, size: 18)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [TestTab(), StatsTab(), DiagnosticTab()],
      ),
    );
  }
}
