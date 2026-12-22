// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_device_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PushDeviceDataModel _$PushDeviceDataModelFromJson(Map<String, dynamic> json) =>
    _PushDeviceDataModel(
      clientId: json['clientId'] as String?,
      token: json['token'] as String?,
      platform: json['platform'] as String?,
      deviceModel: json['deviceModel'] as String?,
      osVersion: json['osVersion'] as String?,
      appVersion: json['appVersion'] as String?,
      enabled: json['enabled'] as bool?,
      updatedAt: const FirestoreTimestampConverter().fromJson(
        json['updatedAt'],
      ),
    );

Map<String, dynamic> _$PushDeviceDataModelToJson(
  _PushDeviceDataModel instance,
) => <String, dynamic>{
  'clientId': ?instance.clientId,
  'token': ?instance.token,
  'platform': ?instance.platform,
  'deviceModel': ?instance.deviceModel,
  'osVersion': ?instance.osVersion,
  'appVersion': ?instance.appVersion,
  'enabled': ?instance.enabled,
  'updatedAt': ?const FirestoreTimestampConverter().toJson(instance.updatedAt),
};
