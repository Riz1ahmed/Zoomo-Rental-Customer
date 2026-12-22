import 'battery.dart';

enum ClientStatus {
  pendingInfo,
  pendingConfirmation,
  active,
  blocked,
  inactive,
}

class ClientModel {
  final String id;
  final String username;
  final String fullName;
  final String phone;
  final String bikeNumber;
  final List<Battery> batteries;
  final bool hasInvalidBatteryData;
  final String rentalAmount;
  final bool showRentalAmount;
  final String referrerName;
  final String referrerPhone;
  final String address;
  final String passportUrl;
  final String recepisseUrl;
  final String domicileUrl;
  final String? infoSubmissionId;
  final DateTime? nextPaymentDate;
  final ClientStatus status;

  bool get requiresOnboarding =>
      status == ClientStatus.pendingInfo ||
      status == ClientStatus.pendingConfirmation;
  bool get rentalDetailsVisible => status != ClientStatus.inactive;
  bool get awaitingApproval => status == ClientStatus.pendingConfirmation;

  ClientModel({
    required this.id,
    required this.username,
    this.fullName = '',
    this.phone = '',
    this.bikeNumber = '',
    List<Battery> batteries = const [],
    this.hasInvalidBatteryData = false,
    this.rentalAmount = '',
    this.showRentalAmount = false,
    this.referrerName = '',
    this.referrerPhone = '',
    this.address = '',
    this.passportUrl = '',
    this.recepisseUrl = '',
    this.domicileUrl = '',
    this.infoSubmissionId,
    this.nextPaymentDate,
    this.status = ClientStatus.pendingInfo,
  }) : batteries = List.unmodifiable(batteries);
}
