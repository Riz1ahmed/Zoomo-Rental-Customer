/// Customer-visible confirmed payment, with identity for stable sorting.
class PaymentRecord {
  final String id;
  final String billingMonth;
  final String amount;
  final DateTime? dueDate;
  final DateTime? confirmedAt;

  const PaymentRecord({
    required this.id,
    required this.billingMonth,
    this.amount = '',
    this.dueDate,
    this.confirmedAt,
  });

  static int newestFirst(PaymentRecord a, PaymentRecord b) {
    final month = b.billingMonth.compareTo(a.billingMonth);
    if (month != 0) return month;
    final time = (b.confirmedAt?.millisecondsSinceEpoch ?? 0).compareTo(
      a.confirmedAt?.millisecondsSinceEpoch ?? 0,
    );
    return time != 0 ? time : b.id.compareTo(a.id);
  }
}
