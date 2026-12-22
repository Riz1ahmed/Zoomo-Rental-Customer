// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MessageDataModel _$MessageDataModelFromJson(Map<String, dynamic> json) =>
    _MessageDataModel(
      clientId: _optionalString(json['clientId']),
      username: _optionalString(json['username']),
      clientName: _optionalString(json['clientName']),
      title: json['title'] as String?,
      message: json['message'] as String?,
      type: _optionalString(json['type']),
      legacyNotificationId: json['legacyNotificationId'] as String?,
      legacyPath: _optionalString(json['legacyPath']),
      createdAt: const LegacyFirestoreTimestampConverter().fromJson(
        json['createdAt'],
      ),
      pushRequested: _optionalBool(json['pushRequested']),
    );

Map<String, dynamic> _$MessageDataModelToJson(_MessageDataModel instance) =>
    <String, dynamic>{
      'clientId': ?instance.clientId,
      'username': ?instance.username,
      'clientName': ?instance.clientName,
      'title': ?instance.title,
      'message': ?instance.message,
      'type': ?instance.type,
      'legacyNotificationId': ?instance.legacyNotificationId,
      'legacyPath': ?instance.legacyPath,
      'createdAt': ?const LegacyFirestoreTimestampConverter().toJson(
        instance.createdAt,
      ),
      'pushRequested': ?instance.pushRequested,
    };
