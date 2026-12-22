// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../converters/firestore_timestamp_converter.dart';
part 'push_device_data_model.freezed.dart';
part 'push_device_data_model.g.dart';

@freezed
abstract class PushDeviceDataModel with _$PushDeviceDataModel {
  const PushDeviceDataModel._();
  @JsonSerializable(includeIfNull: false)
  const factory PushDeviceDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? clientId,
    String? token,
    String? platform,
    String? deviceModel,
    String? osVersion,
    String? appVersion,
    bool? enabled,
    @FirestoreTimestampConverter() Timestamp? updatedAt,
  }) = _PushDeviceDataModel;

  factory PushDeviceDataModel.fromJson(Map<String, dynamic> json) =>
      _$PushDeviceDataModelFromJson(json);

  /// Registration uses the authoritative server timestamp, not device clock.
  Map<String, dynamic> registrationPatch() => {
    ...toJson(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
  static Map<String, dynamic> disablePatch() => {
    'enabled': false,
    'token': FieldValue.delete(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
