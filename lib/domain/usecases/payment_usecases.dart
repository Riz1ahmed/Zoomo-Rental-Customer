import '../entities/payment_record.dart';
import '../repositories/customer_repository.dart';
import '../../core/utils/date_utils.dart';

enum PaymentDueState { upcoming, dueSoon, overdue }

class PaymentUseCases {
  final PaymentsRepository repository;
  const PaymentUseCases(this.repository);

  Stream<List<PaymentRecord>> watch(String clientId) =>
      repository.watchPayments(clientId);

  static PaymentDueState dueState(DateTime? date, DateTime now) {
    if (date == null) return PaymentDueState.upcoming;
    final days = calendarDaysUntil(date, now);
    if (days < 0) return PaymentDueState.overdue;
    if (days <= 3) return PaymentDueState.dueSoon;
    return PaymentDueState.upcoming;
  }

  static List<String> years(List<PaymentRecord> records) => records
      .where((record) => record.billingMonth.length >= 4)
      .map((record) => record.billingMonth.substring(0, 4))
      .toSet()
      .toList()
    ..sort((a, b) => b.compareTo(a));

  static List<PaymentRecord> forYear(
          List<PaymentRecord> records, String? year) =>
      year == null
          ? records
          : records
              .where((record) => record.billingMonth.startsWith('$year-'))
              .toList();
}
