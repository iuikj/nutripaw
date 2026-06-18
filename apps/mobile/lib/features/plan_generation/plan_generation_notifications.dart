import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../app_navigation.dart';

class PlanGenerationNotifications {
  PlanGenerationNotifications._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static var _initialized = false;
  static var _enabled = true;

  static void debugSetEnabledForTests(bool value) {
    _enabled = value;
  }

  static Future<void> initialize() async {
    if (!_enabled) {
      return;
    }
    if (_initialized) {
      return;
    }

    try {
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _handleResponse,
      );

      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      final payload = launchDetails?.notificationResponse?.payload;
      if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
        _openRoute(payload);
      }
    } catch (_) {
      // Notifications are best-effort outside a real Android runtime.
    }

    _initialized = true;
  }

  static Future<void> showCompletion({String? planId}) async {
    if (!_enabled) {
      return;
    }
    try {
      await initialize();
      final route = planId == null || planId.isEmpty
          ? '/plan/summary'
          : '/plan/summary?planId=${Uri.encodeComponent(planId)}';
      await _plugin.show(
        100,
        'Nutrition plan ready',
        'Tap to review your pet plan summary.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'plan_generation',
            'Plan generation',
            channelDescription:
                'Completion alerts for generated nutrition plans',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: route,
      );
    } catch (_) {}
  }

  static Future<void> cancelCompletion() async {
    if (!_enabled) {
      return;
    }
    try {
      await initialize();
      await _plugin.cancel(100);
    } catch (_) {}
  }

  static void _handleResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      return;
    }
    _openRoute(payload);
  }

  static void _openRoute(String route) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) {
      return;
    }
    context.go(route);
  }
}
