import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Firestore accepts Timestamp values directly. Preserve the original value,
/// including nanosecond precision, instead of serializing ISO text.
class FirestoreTimestampConverter
    implements JsonConverter<Timestamp?, Object?> {
  const FirestoreTimestampConverter();
  @override
  Timestamp? fromJson(Object? json) => json as Timestamp?;
  @override
  Object? toJson(Timestamp? value) => value;
}

/// Message fixtures and historical imports may supply DateTime.
class LegacyFirestoreTimestampConverter
    implements JsonConverter<Timestamp?, Object?> {
  const LegacyFirestoreTimestampConverter();
  @override
  Timestamp? fromJson(Object? json) => switch (json) {
        Timestamp value => value,
        DateTime value => Timestamp.fromDate(value),
        _ => null,
      };
  @override
  Object? toJson(Timestamp? value) => value;
}
