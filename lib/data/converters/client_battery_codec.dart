import '../../domain/entities/battery.dart';

/// The leading # exists only in persisted new-format assignments. Legacy
/// slots never implied main status. A present empty list is authoritative.
abstract final class ClientBatteryCodec {
  static ({List<Battery> batteries, bool hasInvalidData}) decode(
    List<String>? stored, {
    String? battery1,
    String? battery2,
  }) {
    final entries =
        stored ??
        [
          if (battery1 != null && battery1.trim().isNotEmpty) battery1.trim(),
          if (battery2 != null && battery2.trim().isNotEmpty) battery2.trim(),
        ];
    final result = <Battery>[];
    final seen = <String>{};
    var invalid = false;
    for (final entry in entries) {
      if (stored == null) {
        // Preserve ambiguous legacy literals and order for correction; never
        // interpret a pre-migration # as a main assignment.
        if (!seen.add(entry) || entry.startsWith('#')) invalid = true;
        result.add(Battery(id: entry));
        continue;
      }
      final isMain = entry.startsWith('#');
      final id = isMain ? entry.substring(1) : entry;
      if (id.trim().isEmpty ||
          id != id.trim() ||
          id.startsWith('#') ||
          !seen.add(id)) {
        invalid = true;
        continue;
      }
      result.add(Battery(id: id, isMain: isMain));
    }
    return (batteries: List.unmodifiable(result), hasInvalidData: invalid);
  }

  /// Legacy non-string values cannot be treated as identifiers.
  static Object? readLegacySlot(Map json, String key) {
    final value = json[key];
    return value is String ? value : null;
  }

  /// Absent field is null; malformed-but-present never falls back to legacy.
  static Object? readList(Map json, String key) {
    if (!json.containsKey(key)) return null;
    final value = json[key];
    return value is List ? value.whereType<String>().toList() : <String>[];
  }

  /// Data-only flag from malformed shapes; never serialize it to Firestore.
  static Object? readHasMalformedBatteryData(Map json, String key) {
    if (json.containsKey('batteries')) {
      final value = json['batteries'];
      return value is! List || value.any((element) => element is! String);
    }
    return [
      'battery1',
      'battery2',
    ].any((slot) => json[slot] != null && json[slot] is! String);
  }
}
