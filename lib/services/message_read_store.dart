import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local read receipts, isolated by client ID. No Firestore writes.
class MessageReadStore extends ChangeNotifier {
  static final instance = MessageReadStore();
  final _read = <String, Set<String>>{};
  final _loading = <String, Future<void>>{};
  Future<void> _writes = Future.value();

  String _key(String clientId) =>
      'message_reads_v1_${base64Url.encode(utf8.encode(clientId))}';

  Future<void> load(String clientId) =>
      _loading.putIfAbsent(clientId, () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          _read[clientId] = (prefs.getStringList(_key(clientId)) ?? []).toSet();
          notifyListeners();
        } catch (_) {
          _loading.remove(clientId);
          rethrow;
        }
      });

  bool isRead(String clientId, String messageId) =>
      _read[clientId]?.contains(messageId) ?? false;

  Future<void> markRead(String clientId, String messageId) {
    if (messageId.isEmpty) return Future.value();
    final operation = _writes.then((_) async {
      await load(clientId);
      if (isRead(clientId, messageId)) return;
      final updated = {...?_read[clientId], messageId};
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setStringList(_key(clientId), updated.toList())) {
        throw StateError('Unable to save message read state');
      }
      _read[clientId] = updated;
      notifyListeners();
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }
}
