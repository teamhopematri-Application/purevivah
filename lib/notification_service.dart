import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._privateConstructor();
  static final NotificationService _instance = NotificationService._privateConstructor();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  int _idCounter = 0;
  Future<void>? _initFuture;
  void Function(String? payload)? _onNotificationTap;

  Future<void> ensureInitialized({void Function(String? payload)? onNotificationTap}) {
    if (onNotificationTap != null) {
      _onNotificationTap = onNotificationTap;
    }
    return _initFuture ??= init();
  }

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('notification_icon');
    final iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final settings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _onNotificationTap?.call(response.payload);
      },
    );

    if (!kIsWeb && Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      const androidDetails = AndroidNotificationChannel(
        'demo_channel',
        'Demo Notifications',
        description: 'Channel for demo periodic notifications',
        importance: Importance.max,
      );
      await androidPlugin?.createNotificationChannel(androidDetails);
    }
  }

  Future<void> showDemoNotification() async {
    try {
      await ensureInitialized();
      final id = _idCounter++;
      const androidDetails = AndroidNotificationDetails(
        'demo_channel',
        'Demo Notifications',
        channelDescription: 'Demo channel',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );
      const iosDetails = DarwinNotificationDetails();
      final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

      await _plugin.show(
        id: id,
        title: 'Your curated matches by our team are ready to be viewed!',
        body: 'Show Matches!',
        notificationDetails: details,
        payload: 'recommendations',
      );
    } catch (e) {
      debugPrint('NotificationService.showDemoNotification error: $e');
    }
  }
}
