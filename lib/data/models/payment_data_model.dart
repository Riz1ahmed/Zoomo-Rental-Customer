// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/payment_record.dart';
import '../converters/firestore_timestamp_converter.dart';
part 'payment_data_model.freezed.dart';
part 'payment_data_model.g.dart';

@freezed
abstract class PaymentDataModel with _$PaymentDataModel {
  const PaymentDataModel._();
  @JsonSerializable(includeIfNull: false)
  const factory PaymentDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? clientId,
    String? username,
    String? clientName,
    String? billingMonth,
    String? amount,
    @FirestoreTimestampConverter() Timestamp? dueDate,
    @FirestoreTimestampConverter() Timestamp? confirmedAt,
    @FirestoreTimestampConverter() Timestamp? nextPaymentDate,
    @JsonKey(fromJson: _optionalString) String? notificationId,
  }) = _PaymentDataModel;

  factory PaymentDataModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentDataModelFromJson(json);

  PaymentRecord toEntity() => PaymentRecord(
    id: id,
    billingMonth: billingMonth ?? '',
    amount: amount ?? '',
    dueDate: dueDate?.toDate(),
    confirmedAt: confirmedAt?.toDate(),
  );
}

String? _optionalString(Object? value) => value is String ? value : null;
