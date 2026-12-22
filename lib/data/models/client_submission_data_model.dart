// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
part 'client_submission_data_model.freezed.dart';
part 'client_submission_data_model.g.dart';

@freezed
abstract class ClientSubmissionDataModel with _$ClientSubmissionDataModel {
  const ClientSubmissionDataModel._();
  @JsonSerializable(includeIfNull: false)
  const factory ClientSubmissionDataModel({
    String? status,
    String? infoSubmissionId,
    String? passportUrl,
    String? recepisseUrl,
    String? domicileUrl,
  }) = _ClientSubmissionDataModel;

  factory ClientSubmissionDataModel.fromJson(Map<String, dynamic> json) =>
      _$ClientSubmissionDataModelFromJson(json);

  Map<String, String> get documentUrls => {
        'passportUrl': passportUrl ?? '',
        'recepisseUrl': recepisseUrl ?? '',
        'domicileUrl': domicileUrl ?? ''
      };

  /// Keep this partial update separate from full document serialization.
  static Map<String, dynamic> submissionPatch(
          Map<String, dynamic> fields, String submissionId) =>
      {
        ...fields,
        'status': 'pendingConfirmation',
        'infoUpdatedAt': FieldValue.serverTimestamp(),
        'infoSubmissionId': submissionId
      };
}
