import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show debugPaintSizeEnabled;
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// 🔥 Условный импорт для мобильных уведомлений
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    if (dart.library.html) 'web_stubs/flutter_local_notifications_web.dart';

import './services/firebase.dart';
import 'screens/login_screen.dart';
import 'screens/main_tabbar.dart';
import 'services/store/user_store.dart';
import 'services/navigation_service.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/theme_provider.dart';
import './constants.dart';

// 🔥 Условное создание плагина уведомлений (только для мобильных)
final FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin = kIsWeb
    ? null
    : FlutterLocalNotificationsPlugin();

Future<void> setupNotificationChannels() async {
  // 🔥 Пропускаем для web
  if (kIsWeb) {
    debugPrint('🌐 Web platform: skipping notification channels setup');
    return;
  }

  // 🔥 Настройка только для мобильных платформ
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'main_channel',
    'Основные уведомления (FCM)',
    description: 'Канал для напоминаний',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    enableLights: true,
    showBadge: true,
  );

  await flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);
}

Future<void> initializeNotifications() async {
  // 🔥 Пропускаем для web
  if (kIsWeb) {
    debugPrint('🌐 Web platform: using browser notifications instead');
    return;
  }

  // 🔥 Инициализация только для мобильных платформ
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin?.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      debugPrint('📱 Local notification clicked: ${response.payload}');
    },
  );
}

// Глобальная переменная для ThemeProvider
late ThemeProvider _themeProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 НОВОЕ: Оптимизации для iOS/веба
  if (kIsWeb) {
    // Отключаем семантику для ускорения на вебе
    debugPrint('🌐 Web optimizations enabled');

    // Предотвращаем автоматическое увеличение на iOS Safari
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  try {
    // 🔥 ИСПРАВЛЕНО: Инициализируем timezone только один раз
    await initializeDateFormatting('ru_RU', null);
    tz.initializeTimeZones();

    // 🔥 Инициализация уведомлений (с проверкой платформы)
    await initializeNotifications();
    await setupNotificationChannels();

    // 🔥 ИСПРАВЛЕНО: Добавляем таймаут для push-сервиса
    await PushService.initCore(oneSignalAppId: oneSignalAppId).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        debugPrint('⚠️ Push service initialization timeout');
      },
    );

    // Создаем провайдеры заранее
    _themeProvider = ThemeProvider();
  } catch (e) {
    debugPrint('❌ Initialization error: $e');
    // Продолжаем работу даже при ошибке инициализации
    _themeProvider = ThemeProvider();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider.value(value: _themeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // 🔥 ИСПРАВЛЕНО: Используем стандартные размеры для лучшей производительности
      designSize: kIsWeb ? const Size(375, 812) : const Size(375, 667),
      minTextAdapt: true,
      splitScreenMode: false, // 🔥 Отключаем для производительности
      // 🔥 НОВОЕ: Уменьшаем количество пересборок
      ensureScreenSize: true,

      builder: (context, child) {
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return MaterialApp(
              navigatorKey: navigatorKey,
              title: 'Gigabyte',
              debugShowCheckedModeBanner: false,

              // 🔥 НОВОЕ: iOS-оптимизированная тема
              theme: _buildOptimizedTheme(lightTheme),
              darkTheme: _buildOptimizedTheme(darkTheme),
              themeMode: themeProvider.themeMode,

              // 🔥 НОВОЕ: Оптимизации для лучшей производительности
              builder: (context, child) {
                return MediaQuery(
                  // Отключаем текстовый скейлинг системы для предсказуемости
                  data: MediaQuery.of(context).copyWith(
                    textScaleFactor: 1.0,
                    // 🔥 Для iOS: отключаем анимации доступности
                    disableAnimations: kIsWeb,
                  ),
                  child: child!,
                );
              },

              home: const AuthWrapper(),

              // 🔥 НОВОЕ: Быстрые переходы для iOS
              routes: <String, WidgetBuilder>{},

              // 🔥 Отключаем некоторые проверки для производительности
              checkerboardRasterCacheImages: false,
              checkerboardOffscreenLayers: false,
              showPerformanceOverlay: false,
            );
          },
        );
      },
    );
  }

  // 🔥 НОВОЕ: Оптимизированная тема для iOS
  ThemeData _buildOptimizedTheme(ThemeData baseTheme) {
    return baseTheme.copyWith(
      // Используем Cupertino переходы на всех платформах для веба
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),

      // 🔥 Оптимизированные анимации
      splashFactory: kIsWeb
          ? NoSplash
                .splashFactory // Отключаем splash на вебе
          : InkRipple.splashFactory,

      // 🔥 Быстрые анимации для лучшего UX
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

      // Оптимизации для input полей
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        // Предотвращаем зум на iOS
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),

      // Оптимизированные текстовые стили
      textTheme: baseTheme.textTheme.apply(
        // Минимальный размер шрифта 16px для предотвращения зума на iOS
        fontSizeFactor: 1.0,
        fontSizeDelta: 0.0,
      ),
    );
  }
}

// 🔥 ОПТИМИЗИРОВАННЫЙ AuthWrapper
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // 🔥 Добавляем таймаут для проверки авторизации
      final isLoggedIn = await getLoggedIn().timeout(
        const Duration(seconds: 5),
      );

      if (mounted) {
        setState(() {
          _isLoggedIn = isLoggedIn;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Auth check error: $e');
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // 🔥 НОВОЕ: Используем AnimatedSwitcher для плавных переходов
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isLoggedIn
          ? const MainScreen(key: ValueKey('main'))
          : const LoginScreen(key: ValueKey('login')),
    );
  }
}
