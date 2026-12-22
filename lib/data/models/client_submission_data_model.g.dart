// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_submission_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientSubmissionDataModel _$ClientSubmissionDataModelFromJson(
  Map<String, dynamic> json,
) => _ClientSubmissionDataModel(
  status: json['status'] as String?,
  infoSubmissionId: json['infoSubmissionId'] as String?,
  passportUrl: json['passportUrl'] as String?,
  recepisseUrl: json['recepisseUrl'] as String?,
  domicileUrl: json['domicileUrl'] as String?,
);

Map<String, dynamic> _$ClientSubmissionDataModelToJson(
  _ClientSubmissionDataModel instance,
) => <String, dynamic>{
  'status': ?instance.status,
  'infoSubmissionId': ?instance.infoSubmissionId,
  'passportUrl': ?instance.passportUrl,
  'recepisseUrl': ?instance.recepisseUrl,
  'domicileUrl': ?instance.domicileUrl,
};
