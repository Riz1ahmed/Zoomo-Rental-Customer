// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/rental_message.dart';
import '../converters/firestore_timestamp_converter.dart';
part 'message_data_model.freezed.dart';
part 'message_data_model.g.dart';

@freezed
abstract class MessageDataModel with _$MessageDataModel {
  const MessageDataModel._();
  @JsonSerializable(includeIfNull: false)
  const factory MessageDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    @JsonKey(fromJson: _optionalString) String? clientId,
    @JsonKey(fromJson: _optionalString) String? username,
    @JsonKey(fromJson: _optionalString) String? clientName,
    String? title,
    String? message,
    @JsonKey(fromJson: _optionalString) String? type,
    String? legacyNotificationId,
    @JsonKey(fromJson: _optionalString) String? legacyPath,
    @LegacyFirestoreTimestampConverter() Timestamp? createdAt,
    @JsonKey(fromJson: _optionalBool) bool? pushRequested,
  }) = _MessageDataModel;

  factory MessageDataModel.fromJson(Map<String, dynamic> json) =>
      _$MessageDataModelFromJson(json);

  RentalMessage toEntity() => RentalMessage(
    id: legacyNotificationId ?? id,
    title: title ?? '',
    message: message ?? '',
    createdAt: createdAt?.toDate(),
    type: switch (type) {
      'bikeAssignment' => RentalMessageType.bikeAssignment,
      'battery' => RentalMessageType.battery,
      'payment' => RentalMessageType.payment,
      'account' || 'statusChange' => RentalMessageType.account,
      'manual' => RentalMessageType.manual,
      _ => RentalMessageType.unknown,
    },
  );
}

String? _optionalString(Object? value) => value is String ? value : null;
bool? _optionalBool(Object? value) => value is bool ? value : null;
