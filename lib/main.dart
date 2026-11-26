import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'auth_gate.dart';
import 'notification_service.dart';
import 'notification_recommendations_page.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TrueNikaahApp());
}

class TrueNikaahApp extends StatelessWidget {
  const TrueNikaahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'TrueNikaah',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xffE91E63),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xffE91E63),
      ),
      home: const StartupGate(),
    );
  }
}

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  Timer? _timer;
  bool _ready = false;
  bool _permissionGranted = false;
  bool _permissionPromptShown = false;

  @override
  void initState() {
    super.initState();
    _startNotificationTimer();
  }

  void _openRecommendationsPage(String? payload) {
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;

    navigator.push(
      MaterialPageRoute(
        builder: (_) => NotificationRecommendationsPage(payload: payload),
      ),
    );
  }

  Future<void> _bootstrap() async {
    try {
      await NotificationService().ensureInitialized(onNotificationTap: _openRecommendationsPage);
      if (!mounted) return;

      final androidPlugin = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final permissionGranted = await androidPlugin?.areNotificationsEnabled() ?? true;

      setState(() {
        _permissionGranted = permissionGranted;
      });

      if (!mounted) return;
      setState(() {
        _ready = true;
      });

      if (!_permissionGranted && !_permissionPromptShown) {
        _permissionPromptShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showPermissionDialog();
          }
        });
      }
    } catch (e) {
      debugPrint('StartupGate bootstrap error: $e');
      if (!mounted) return;
      setState(() {
        _ready = true;
      });
    }
  }

  Future<void> _startNotificationTimer() async {
    await _bootstrap();
    if (!mounted) return;
    if (!_permissionGranted) return;

    _timer?.cancel();
    _timer = Timer(const Duration(minutes: 10), () async {
      await NotificationService().showDemoNotification();
    });
  }

  Future<void> _requestPermissionAndRetry() async {
    try {
      await NotificationService().ensureInitialized(onNotificationTap: _openRecommendationsPage);
      if (!mounted) return;

      final androidPlugin = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission() ?? true;

      if (!mounted) return;
      setState(() {
        _permissionGranted = granted;
        _ready = true;
      });

      if (granted) {
        await NotificationService().showDemoNotification();
      }
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Permission request failed: $e');
    }
  }

  Future<void> _showPermissionDialog() async {
    if (!mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final bg = isDark ? const Color(0xFF1A1022) : Colors.white;
        final primaryText = isDark ? Colors.white : const Color(0xFF1F1F1F);
        final secondaryText = isDark ? Colors.white70 : const Color(0xFF5B5B5B);
        final border = isDark ? Colors.white.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.06);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: border),
            ),
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDE1C51), Color(0xFF632D8B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 18),
                Text(
                  'Turn on notifications',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Allow notifications so TrueNikaah can send tailored profile suggestions, interest updates, and important account alerts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _requestPermissionAndRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Allow notifications'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext, rootNavigator: true).pop(),
                    child: Text(
                      'Not now',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_ready) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF120A17), Color(0xFF1A1022), Color(0xFF0E0F14)]
                  : const [Color(0xFFFFF3F7), Color(0xFFFFE7EF), Color(0xFFFFFFFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Starting TrueNikaah...'),
              ],
            ),
          ),
        ),
      );
    }

    return const AuthGate();
  }
}