import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

//top-level function to handle background notification taps on Android ( required by the plugin)
@pragma("vm:entry-point")
void flutterLocalNotificationsBackgroundHandler(NotificationResponse response) {
  final payload = response.payload;
  if (payload == null) return;
  NotificationService._storeBackgroundPayload(payload);
}

//Singleton to handle all notifications
class NotificationService {
  NotificationService._private();
  static final NotificationService instance = NotificationService._private();

  final FlutterLocalNotificationsPlugin _fln =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'alerts_channel',
    'Alerts',
    description: 'Sensor alerts',
    importance: Importance.max,
  );

  //Intent bus for taps (UI can listen to this stream)
  final StreamController<String> _intentCtrl =
      StreamController<String>.broadcast();
  Stream<String> get intents => _intentCtrl.stream;

  //background-stored payloads ( static because accessed from top-level function)
  static final List<String> _backgroundPending = [];
  static void _storeBackgroundPayload(String payload) {
    try {
      _backgroundPending.add(payload);
    } catch (e) {
      //ignore
    }
  }

  void _drainPendingBackgroundPayloads() {
    if (_backgroundPending.isEmpty) return;
    for (final payload in _backgroundPending) {
      try {
        _intentCtrl.add(payload);
      } catch (_) {
        //ignore
      }
      _backgroundPending.remove(payload);
    }
  }

  //Navigation guard
  String? _lastNavKey;
  DateTime _lastNavAt = DateTime.fromMillisecondsSinceEpoch(0);
  // ignore: constant_identifier_names
  static const int _NAV_DEDUP_MS = 1500; // 1.5 s

  //init the local notif plugin and wire FCM event listeners
  Future<void> init({required GlobalKey<NavigatorState> navigatorKey}) async {
    if (_initialized) return;
    debugPrint('NotificationService.init start');

    const androidInit = AndroidInitializationSettings('@drawable/greeny_logo');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _fln.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse resp) {
        //tapped while UI isolate running
        _onNotificationTap(resp.payload, navigatorKey);
      },
      onDidReceiveBackgroundNotificationResponse:
          flutterLocalNotificationsBackgroundHandler,
    );

    //create android channel
    await _fln
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    //req permissions
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    await _fln
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // FCM listeners

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint(
        '📥 [onMessage] ${message.data} notification=${message.notification}',
      );
      await handleRemoteMessage(
        message,
        navigatorKey: navigatorKey,
        navigate: false,
      );
    });

    //app in background, user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      debugPrint('📥 [onMessageOpenedApp] ${message.data}');
      await handleRemoteMessage(
        message,
        navigatorKey: navigatorKey,
        navigate: true,
      );
    });

    // If app is terminated and launched by notification tap
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('📥 [getInitialMessage] ${initialMessage.data}');
      await handleRemoteMessage(
        initialMessage,
        navigatorKey: navigatorKey,
        navigate: true,
      );
    }

    // Drain any background-stored payloads (taps handled while app was not running)
    _drainPendingBackgroundPayloads();

    _initialized = true;
    debugPrint('NotificationService.init complete');
  }

  //The main entry-point for handling incoming FCM messages
  Future<void> handleRemoteMessage(
    RemoteMessage msg, {
    required GlobalKey<NavigatorState> navigatorKey,
    bool navigate = false,
  }) async {
    final data = msg.data;
    final kind = (data['kind'] ?? '').toString();
    final id =
        int.tryParse((data['notificationId'] ?? '0').toString()) ??
        msg.hashCode;

    if (kind == 'alert_active' || kind == 'active') {
      final roomName = data['roomName'] ?? 'Greeny';
      final sensor = data['sensorName'] ?? '';
      final title =
          '$roomName • ${(data['type'] ?? 'ALERT').toString().toUpperCase()}';
      final body = data['message'] ?? '$sensor threshold exceeded';

      final payload = jsonEncode({
        'roomId': data['roomId'],
        'initialTab': 3,
        'kind': 'alert_active',
      });

      // For foreground we show a local system-style notification.
      if (!navigate) {
        await _showLocal(id, title, body, payload: payload);
      }

      // If the user tapped the notification (background/terminated), navigate.
      if (navigate) {
        _navigateToPayload(payload, navigatorKey);
      } else {
        _intentCtrl.add(payload);
      }
      return;
    }

    // if alert is resolved cancel notif
    if (kind == 'alert_resolved' || kind == 'resolved') {
      debugPrint('Cancelling notification id=$id');
      await _fln.cancel(id);
      final payload = jsonEncode({
        'roomId': data['roomId'],
        'initialTab': 3,
        'kind': 'alert_resolved',
      });
      if (navigate) {
        _navigateToPayload(payload, navigatorKey);
      } else {
        _intentCtrl.add(payload);
      }
      return;
    }
    // Fallback: if backend sent notification fields, show them.
    if (msg.notification != null) {
      if (!navigate) {
        await _showLocal(
          id,
          msg.notification!.title ?? "Greeny",
          msg.notification!.body ?? '',
          payload: jsonEncode(msg.data),
        );
      } else {
        _navigateToPayload(msg.data.toString(), navigatorKey);
      }
      return;
    }
    debugPrint('Unknown message kind: $kind data=${msg.data}');
  }

  Future<void> _showLocal(
    int id,
    String title,
    String body, {
    String? payload,
  }) async {
    debugPrint('Showing local notification id=$id title="$title" body="$body"');
    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    final iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _fln.show(id, title, body, details, payload: payload);
  }

  void _onNotificationTap(
    String? payload,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    if (payload == null) return;
    // forward to intent bus & navigate
    _intentCtrl.add(payload);
    _navigateToPayload(payload, navigatorKey);
  }

  void _navigateToPayload(
    String payload,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      final roomId = map['roomId'] as String?;
      final initialTab = (map['initialTab'] as int?) ?? 3;
      if (roomId == null) return;

      final routeName = "/room_details_screen";
      final args = {'roomId': roomId, 'initialTab': initialTab};
      final navKey = '$routeName|$roomId|$initialTab';
      final now = DateTime.now();

      //prevent multi push navigations
      if (_lastNavKey == navKey &&
          now.difference(_lastNavAt).inMilliseconds < _NAV_DEDUP_MS) {
        debugPrint('[NotifNav] Skipping duplicate navigation for $navKey');
        return;
      }
      _lastNavKey = navKey;
      _lastNavAt = now;

      final state = navigatorKey.currentState;
      if (state == null) {
        debugPrint('⚠️ navigatorKey.currentState is null, cannot navigate');
        return;
      }
      if (state.canPop()) {
        state.pushReplacementNamed(routeName, arguments: args);
        debugPrint('[NotifNav] pushReplacement to $routeName args=$args');
      } else {
        state.pushNamed(routeName, arguments: args);
        debugPrint(
          '[NotifNav] pushNamed in cold start to $routeName args=$args',
        );
      }
    } catch (e) {
      debugPrint('payload decode error _navigateToPayload: $e');
    }
  }

  Future<void> debugShowTest() async {
    await _showLocal(
      555555,
      'Greeny TEST',
      'This is a test local notification',
      payload: jsonEncode({'roomId': 'debug', 'initialTab': 3}),
    );
  }

  Future<void> dispose() async {
    await _intentCtrl.close();
  }
}
