// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/client_model.dart';
import '../converters/firestore_timestamp_converter.dart';
import '../converters/client_battery_codec.dart';
part 'client_data_model.freezed.dart';
part 'client_data_model.g.dart';

@freezed
abstract class ClientDataModel with _$ClientDataModel {
  const ClientDataModel._();
  @JsonSerializable(includeIfNull: false)
  const factory ClientDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? username,
    String? fullName,
    String? phone,
    String? bikeNumber,
    @JsonKey(readValue: ClientBatteryCodec.readLegacySlot) String? battery1,
    @JsonKey(readValue: ClientBatteryCodec.readLegacySlot) String? battery2,
    @JsonKey(readValue: ClientBatteryCodec.readList) List<String>? batteries,
    @JsonKey(
      readValue: ClientBatteryCodec.readHasMalformedBatteryData,
      includeToJson: false,
    )
    @Default(false)
    bool hasMalformedBatteryData,
    String? rentalAmount,
    @JsonKey(fromJson: _boolFlag) bool? showRentalAmount,
    String? referrerName,
    String? referrerPhone,
    String? address,
    String? passportUrl,
    String? recepisseUrl,
    String? domicileUrl,
    String? infoSubmissionId,
    @FirestoreTimestampConverter() Timestamp? nextPaymentDate,
    String? status,
    @JsonKey(fromJson: _optionalString) String? fcmToken,
  }) = _ClientDataModel;

  factory ClientDataModel.fromJson(Map<String, dynamic> json) =>
      _$ClientDataModelFromJson(json);

  static Map<String, dynamic> legacyTokenPatch(String token) => {
    'fcmToken': token,
  };

  static ClientStatus statusFromString(String? value) => switch (value) {
    'pendingConfirmation' => ClientStatus.pendingConfirmation,
    'active' => ClientStatus.active,
    'inactive' => ClientStatus.inactive,
    'blocked' => ClientStatus.blocked,
    _ => ClientStatus.pendingInfo,
  };
  ClientModel toEntity() {
    final decoded = ClientBatteryCodec.decode(
      batteries,
      battery1: battery1,
      battery2: battery2,
    );
    return ClientModel(
      id: id,
      username: username ?? '',
      fullName: fullName ?? '',
      phone: phone ?? '',
      bikeNumber: bikeNumber ?? '',
      batteries: decoded.batteries,
      hasInvalidBatteryData: hasMalformedBatteryData || decoded.hasInvalidData,
      rentalAmount: rentalAmount ?? '',
      showRentalAmount: showRentalAmount == true,
      referrerName: referrerName ?? '',
      referrerPhone: referrerPhone ?? '',
      address: address ?? '',
      passportUrl: passportUrl ?? '',
      recepisseUrl: recepisseUrl ?? '',
      domicileUrl: domicileUrl ?? '',
      infoSubmissionId: infoSubmissionId,
      nextPaymentDate: nextPaymentDate?.toDate(),
      status: statusFromString(status),
    );
  }
}

bool _boolFlag(Object? value) => value == true;

String? _optionalString(Object? value) => value is String ? value : null;
