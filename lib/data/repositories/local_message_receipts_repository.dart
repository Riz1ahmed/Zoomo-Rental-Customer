import 'dart:convert';
import '../../domain/repositories/message_receipts_repository.dart';
import '../datasources/local/preferences_store.dart';

class LocalMessageReceiptsRepository implements MessageReceiptsRepository {
  final PreferencesStore _preferences;
  LocalMessageReceiptsRepository(this._preferences);
  String _key(String clientId) =>
      'message_reads_v1_${base64Url.encode(utf8.encode(clientId))}';

  @override
  Future<Set<String>> load(String clientId) async =>
      (await _preferences.getStringList(_key(clientId)) ?? []).toSet();

  @override
  Future<void> save(String clientId, Set<String> ids) async {
    if (!await _preferences.setStringList(_key(clientId), ids.toList())) {
      throw StateError('Unable to save message read state');
    }
  }
}
