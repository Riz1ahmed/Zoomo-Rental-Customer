import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/currency_utils.dart';
import '../../domain/entities/client_model.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/usecases/payment_usecases.dart';
import '../auth/client_provider.dart';
import 'payment_providers.dart';

class PaymentRow {
  final String title, subtitle;
  final String? amount;
  PaymentRow(PaymentRecord record, bool showAmount)
    : title = monthLabel(record.billingMonth),
      subtitle =
          'Confirmed: ${record.confirmedAt == null ? 'Confirmation pending' : DateFormat('dd/MM/yy, HH:mm').format(record.confirmedAt!)}',
      amount = showAmount ? euroAmountLabel(record.amount) : null;
}

class PaymentHistoryView {
  final List<String> years;
  final String selected;
  final List<PaymentRow> rows;
  final bool isEmpty;
  String get countLabel =>
      "${rows.length} ${rows.length == 1 ? 'payment' : 'payments'}";
  PaymentHistoryView._(this.years, this.selected, this.rows, this.isEmpty);
  factory PaymentHistoryView.fromRecords(
    List<PaymentRecord> records,
    String? year,
    bool showAmount,
  ) {
    final years = PaymentUseCases.years(records);
    final selected = years.contains(year) ? year : null;
    return PaymentHistoryView._(
      List.unmodifiable(years),
      selected ?? '',
      List.unmodifiable(
        PaymentUseCases.forYear(
          records,
          selected,
        ).map((r) => PaymentRow(r, showAmount)),
      ),
      records.isEmpty,
    );
  }
}

final paymentHistoryViewProvider = Provider.autoDispose
    .family<AsyncValue<PaymentHistoryView>, ClientModel>((ref, client) {
      final account = ref.watch(clientProvider(client.id));
      final showAmount = account.isLoading
          ? client.showRentalAmount
          : !account.hasError && account.value?.showRentalAmount == true;
      final year = ref.watch(selectedYearProvider(client.id));
      return ref
          .watch(paymentsProvider(client.id))
          .whenData(
            (records) =>
                PaymentHistoryView.fromRecords(records, year, showAmount),
          );
    });
