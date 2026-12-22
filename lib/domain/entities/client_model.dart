enum ClientStatus {
  pendingInfo,
  pendingConfirmation,
  active,
  blocked,
  inactive
}

class ClientModel {
  final String id;
  final String username;
  final String fullName;
  final String phone;
  final String bikeNumber;
  final String battery1;
  final String battery2;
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
    this.battery1 = '',
    this.battery2 = '',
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
  });
}
