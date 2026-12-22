import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';
import '../../domain/entities/payment_record.dart';

final paymentsProvider =
    StreamProvider.autoDispose.family<List<PaymentRecord>, String>(
  (ref, clientId) => ref.watch(paymentUseCasesProvider).watch(clientId),
  retry: (_, __) => null,
);

final selectedYearProvider = NotifierProvider.autoDispose
    .family<SelectedYearNotifier, String?, String>(SelectedYearNotifier.new);

class SelectedYearNotifier extends Notifier<String?> {
  SelectedYearNotifier(String clientId);

  @override
  String? build() => null;

  void select(String? year) => state = year;
}
