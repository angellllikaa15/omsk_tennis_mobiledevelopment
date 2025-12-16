import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  bool _pushNotificationsEnabled = true;

  bool get pushNotificationsEnabled => _pushNotificationsEnabled;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _pushNotificationsEnabled = prefs.getBool('push_notifications_enabled') ?? true;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      const androidChannel = AndroidNotificationChannel(
        'tournament_channel',
        'Tournament Notifications',
        description: 'Уведомления о турнирах',
        importance: Importance.high,
      );
      
      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      await androidImplementation?.createNotificationChannel(androidChannel);
      
      if (_pushNotificationsEnabled) {
        await androidImplementation?.requestNotificationsPermission();
      }
    }

    if (defaultTargetPlatform == TargetPlatform.iOS && _pushNotificationsEnabled) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  Future<void> setPushNotificationsEnabled(bool enabled) async {
    _pushNotificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_notifications_enabled', enabled);
    
    if (enabled) {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImplementation = _notifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidImplementation?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _notifications
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
      }
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleNotification24HoursBefore({
    required String title,
    required String body,
    required DateTime tournamentDate,
  }) async {
    await showNotificationNow(title: title, body: body);
  }

  Future<void> scheduleNotification3HoursBefore({
    required String title,
    required String body,
    required DateTime tournamentDate,
  }) async {
    await showNotificationNow(title: title, body: body);
  }

  Future<void> showNotificationNow({
    required String title,
    required String body,
    int? id,
  }) async {
    if (!_pushNotificationsEnabled) {
      debugPrint('Уведомления отключены пользователем');
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImplementation?.requestNotificationsPermission();
      if (granted != true) {
        debugPrint('Уведомления: разрешение не предоставлено');
        return;
      }
    }

    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch % 2147483647;
    
    try {
      await _notifications.show(
        notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'tournament_channel',
            'Tournament Notifications',
            channelDescription: 'Уведомления о турнирах',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      debugPrint('Уведомление отправлено: $title');
    } catch (e) {
      debugPrint('Ошибка отправки уведомления: $e');
    }
  }

}

