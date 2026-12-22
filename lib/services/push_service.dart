import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/message_detail_screen.dart';
import 'session.dart';

class PushService with WidgetsBindingObserver {
  PushService._();
  static final instance = PushService._();
  static final navigatorKey = GlobalKey<NavigatorState>();
  final _local = FlutterLocalNotificationsPlugin();
  final _messaging = FirebaseMessaging.instance;
  String? _clientId;
  Map<String, dynamic>? _pending;
  Future<void> _writes = Future.value();
  Future<void>? _initializing;
  static const channel = AndroidNotificationChannel(
      'rental_messages', 'Rental messages',
      description: 'Messages and rental updates from your admin',
      importance: Importance.high);

  static bool belongsToSession(Map<String, dynamic> data, String? clientId) =>
      clientId != null &&
      data['clientId'] == clientId &&
      data['messageId'] is String &&
      (data['messageId'] as String).isNotEmpty &&
      !(data['messageId'] as String).contains('/');

  Future<void> initialize() => _initializing ??= _initialize();
  Future<void> _initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _local.initialize(
        const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification')),
        onDidReceiveNotificationResponse: (response) {
      try {
        _handleTap(
            jsonDecode(response.payload ?? '{}') as Map<String, dynamic>);
      } catch (_) {}
    });
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    FirebaseMessaging.onMessage.listen((message) {
      unawaited(_showForeground(message));
    });
    FirebaseMessaging.onMessageOpenedApp
        .listen((message) => _handleTap(message.data));
    _messaging.onTokenRefresh.listen((token) {
      final client = _clientId;
      if (client != null) {
        unawaited(_saveToken(client, token).catchError((Object _) {}));
      }
    });
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _pending = initial.data;
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      try {
        _pending = jsonDecode(launch!.notificationResponse?.payload ?? '{}')
            as Map<String, dynamic>;
      } catch (_) {}
    }
    WidgetsBinding.instance.addObserver(this);
  }

  Future<String> _deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('push_device_id');
    if (id == null) {
      final random = Random.secure();
      id = List.generate(
              16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'))
          .join();
      await prefs.setString('push_device_id', id);
    }
    return id;
  }

  Future<void> bindClient(String clientId) async {
    _clientId = clientId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    try {
      await initialize();
      if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
      final settings = await _messaging.requestPermission();
      if (_clientId != clientId) return;
      if (settings.authorizationStatus != AuthorizationStatus.denied) {
        final token = await _messaging.getToken();
        if (token != null) await _saveToken(clientId, token);
      } else {
        await _disableDevice();
      }
    } catch (e) {
      debugPrint('Push registration unavailable: ${e.runtimeType}');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
  }

  Future<void> _saveToken(String clientId, String token) {
    final operation = _writes.then((_) async {
      if (_clientId != clientId || Session.instance.clientId != clientId) {
        return;
      }
      final id = await _deviceId();
      if (_clientId != clientId) return;
      final db = FirebaseFirestore.instance;
      await db.runTransaction((tx) async {
        final client = await tx.get(db.collection('clients').doc(clientId));
        if (!client.exists || _clientId != clientId) return;
        tx.set(db.collection('pushDevices').doc(id), {
          'clientId': clientId,
          'token': token,
          'enabled': true,
          'platform': 'android',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }, timeout: const Duration(seconds: 15), maxAttempts: 3);
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> _disableDevice() async {
    final id = await _deviceId();
    final db = FirebaseFirestore.instance;
    final ref = db.collection('pushDevices').doc(id);
    await db.runTransaction((tx) async {
      if (!(await tx.get(ref)).exists) return;
      tx.update(ref, {
        'enabled': false,
        'token': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }, timeout: const Duration(seconds: 10), maxAttempts: 3);
  }

  Future<void> logout() async {
    _clientId = null;
    _pending = null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _writes;
      await _disableDevice();
    } catch (_) {}
    try {
      await _messaging.deleteToken().timeout(const Duration(seconds: 10));
    } catch (_) {}
    try {
      await _local.cancelAll();
    } catch (_) {}
  }

  Future<void> _showForeground(RemoteMessage message) async {
    if (!belongsToSession(message.data, Session.instance.clientId)) return;
    final id = message.data['messageId'] as String;
    try {
      await _local.show(
          id.hashCode & 0x7fffffff,
          message.notification?.title ?? 'New message',
          message.notification?.body ?? '',
          NotificationDetails(
              android: AndroidNotificationDetails(channel.id, channel.name,
                  channelDescription: channel.description,
                  importance: Importance.high,
                  priority: Priority.high,
                  icon: 'ic_notification',
                  tag: id)),
          payload: jsonEncode(message.data));
    } catch (e) {
      debugPrint('Unable to display push: ${e.runtimeType}');
    }
  }

  void _handleTap(Map<String, dynamic> data) {
    _pending = data;
    _openPending();
  }

  void _openPending() {
    final data = _pending;
    if (data == null || Session.instance.clientId == null) return;
    if (!belongsToSession(data, Session.instance.clientId)) {
      _pending = null;
      return;
    }
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    _pending = null;
    navigator.push(MaterialPageRoute(
        builder: (_) => MessageDetailScreen(
            clientId: Session.instance.clientId!,
            messageId: data['messageId'] as String)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _clientId != null) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh() async {
    final client = _clientId;
    if (client == null) return;
    try {
      final settings = await _messaging.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        await _disableDevice();
        return;
      }
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(client, token);
    } catch (_) {}
  }
}
