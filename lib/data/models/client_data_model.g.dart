// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientDataModel _$ClientDataModelFromJson(Map<String, dynamic> json) =>
    _ClientDataModel(
      username: json['username'] as String?,
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      bikeNumber: json['bikeNumber'] as String?,
      battery1: ClientBatteryCodec.readLegacySlot(json, 'battery1') as String?,
      battery2: ClientBatteryCodec.readLegacySlot(json, 'battery2') as String?,
      batteries: (ClientBatteryCodec.readList(
        json,
        'batteries',
      ) as List<dynamic>?)?.map((e) => e as String).toList(),
      hasMalformedBatteryData:
          ClientBatteryCodec.readHasMalformedBatteryData(
            json,
            'hasMalformedBatteryData',
          ) as bool? ??
          false,
      rentalAmount: json['rentalAmount'] as String?,
      showRentalAmount: _boolFlag(json['showRentalAmount']),
      referrerName: json['referrerName'] as String?,
      referrerPhone: json['referrerPhone'] as String?,
      address: json['address'] as String?,
      passportUrl: json['passportUrl'] as String?,
      recepisseUrl: json['recepisseUrl'] as String?,
      domicileUrl: json['domicileUrl'] as String?,
      infoSubmissionId: json['infoSubmissionId'] as String?,
      nextPaymentDate: const FirestoreTimestampConverter().fromJson(
        json['nextPaymentDate'],
      ),
      status: json['status'] as String?,
      fcmToken: _optionalString(json['fcmToken']),
    );

Map<String, dynamic> _$ClientDataModelToJson(_ClientDataModel instance) =>
    <String, dynamic>{
      'username': ?instance.username,
      'fullName': ?instance.fullName,
      'phone': ?instance.phone,
      'bikeNumber': ?instance.bikeNumber,
      'battery1': ?instance.battery1,
      'battery2': ?instance.battery2,
      'batteries': ?instance.batteries,
      'rentalAmount': ?instance.rentalAmount,
      'showRentalAmount': ?instance.showRentalAmount,
      'referrerName': ?instance.referrerName,
      'referrerPhone': ?instance.referrerPhone,
      'address': ?instance.address,
      'passportUrl': ?instance.passportUrl,
      'recepisseUrl': ?instance.recepisseUrl,
      'domicileUrl': ?instance.domicileUrl,
      'infoSubmissionId': ?instance.infoSubmissionId,
      'nextPaymentDate': ?const FirestoreTimestampConverter().toJson(
        instance.nextPaymentDate,
      ),
      'status': ?instance.status,
      'fcmToken': ?instance.fcmToken,
    };
