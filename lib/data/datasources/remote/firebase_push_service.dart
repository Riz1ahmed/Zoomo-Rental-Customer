import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../local/preferences_store.dart';
import '../local/device_details_source.dart';
import '../../models/push_device_data_model.dart';
import '../../../domain/entities/push_message.dart';
import '../../../domain/repositories/push_repository.dart';

class FirebasePushService implements PushRepository {
  final PreferencesStore _preferences;
  FirebasePushService(this._preferences);
  final _local = FlutterLocalNotificationsPlugin();
  final _deviceDetails = DeviceDetailsSource();
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  static const channel = AndroidNotificationChannel(
    'rental_messages',
    'Rental messages',
    description: 'Messages and rental updates from your admin',
    importance: Importance.high,
  );

  @override
  Future<void> initialize({
    required void Function(PushMessage) onMessage,
    required void Function(Map<String, dynamic>) onTap,
    required void Function(String) onTokenRefresh,
  }) async {
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) {
        try {
          onTap(jsonDecode(response.payload ?? '{}') as Map<String, dynamic>);
        } catch (_) {}
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    FirebaseMessaging.onMessage.listen(
      (message) => onMessage(
        PushMessage(
          message.data,
          title: message.notification?.title ?? 'New message',
          body: message.notification?.body ?? '',
        ),
      ),
    );
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => onTap(message.data),
    );
    _messaging.onTokenRefresh.listen(onTokenRefresh);
  }

  @override
  Future<Map<String, dynamic>?> initialPayload() async {
    final initial = await _messaging.getInitialMessage();
    var pending = initial?.data;
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      try {
        pending = jsonDecode(
          launch!.notificationResponse?.payload ?? '{}',
        ) as Map<String, dynamic>;
      } catch (_) {}
    }
    return pending;
  }

  @override
  Future<bool> requestPermission() async =>
      (await _messaging.requestPermission()).authorizationStatus !=
      AuthorizationStatus.denied;

  @override
  Future<bool> isPermissionGranted() async =>
      (await _messaging.getNotificationSettings()).authorizationStatus !=
      AuthorizationStatus.denied;

  @override
  Future<String?> getToken() => _messaging.getToken();

  Future<String> _deviceId() async {
    var id = await _preferences.getString('push_device_id');
    if (id == null) {
      final random = Random.secure();
      id = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await _preferences.setString('push_device_id', id);
    }
    return id;
  }

  @override
  Future<void> saveToken(
    String clientId,
    String token,
    bool Function() isCurrent,
  ) async {
    final id = await _deviceId();
    if (!isCurrent()) return;
    final details = await _deviceDetails.getDetails();
    if (!isCurrent()) return;
    final db = FirebaseFirestore.instance;
    await db.runTransaction(
      (tx) async {
        final client = await tx.get(db.collection('clients').doc(clientId));
        if (!client.exists || !isCurrent()) return;
        final model = PushDeviceDataModel(
          id: id,
          clientId: clientId,
          token: token,
          enabled: true,
          platform: 'android',
          deviceModel: details.deviceModel,
          osVersion: details.osVersion,
          appVersion: details.appVersion,
        );
        tx.set(db.collection('pushDevices').doc(id), model.registrationPatch());
      },
      timeout: const Duration(seconds: 15),
      maxAttempts: 3,
    );
  }

  @override
  Future<void> disableDevice() async {
    final id = await _deviceId();
    final db = FirebaseFirestore.instance;
    final ref = db.collection('pushDevices').doc(id);
    await db.runTransaction(
      (tx) async {
        if (!(await tx.get(ref)).exists) return;
        tx.update(ref, PushDeviceDataModel.disablePatch());
      },
      timeout: const Duration(seconds: 10),
      maxAttempts: 3,
    );
  }

  @override
  Future<void> clearToken() =>
      _messaging.deleteToken().timeout(const Duration(seconds: 10));

  @override
  Future<void> cancelAll() => _local.cancelAll();

  @override
  Future<void> show(PushMessage message) {
    final id = message.data['messageId'] as String;
    return _local.show(
      id.hashCode & 0x7fffffff,
      message.title,
      message.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_notification',
          tag: id,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }
}
