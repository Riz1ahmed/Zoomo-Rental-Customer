import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/client_model.dart';

abstract final class ClientMapper {
  static ClientStatus statusFromString(String? value) {
    switch (value) {
      case 'pendingConfirmation':
        return ClientStatus.pendingConfirmation;
      case 'active':
        return ClientStatus.active;
      case 'inactive':
        return ClientStatus.inactive;
      case 'blocked':
        return ClientStatus.blocked;
      default:
        return ClientStatus.pendingInfo;
    }
  }

  static ClientModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ClientModel(
      id: doc.id,
      username: data['username'] ?? '',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      bikeNumber: data['bikeNumber'] ?? '',
      battery1: data['battery1'] ?? '',
      battery2: data['battery2'] ?? '',
      rentalAmount: data['rentalAmount'] ?? '',
      showRentalAmount: data['showRentalAmount'] == true,
      referrerName: data['referrerName'] ?? '',
      referrerPhone: data['referrerPhone'] ?? '',
      address: data['address'] ?? '',
      passportUrl: data['passportUrl'] ?? '',
      recepisseUrl: data['recepisseUrl'] ?? '',
      domicileUrl: data['domicileUrl'] ?? '',
      infoSubmissionId: data['infoSubmissionId'] as String?,
      nextPaymentDate: (data['nextPaymentDate'] as Timestamp?)?.toDate(),
      status: statusFromString(data['status']),
    );
  }
}
