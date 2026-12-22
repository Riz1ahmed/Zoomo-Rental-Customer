import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/client_model.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_surface.dart';
import '../common/widgets/rental_status_chip.dart';
import 'payment_display.dart';
import 'payment_providers.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  final ClientModel client;
  const PaymentHistoryScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(paymentHistoryViewProvider(client));
    return Scaffold(
      appBar: const RentalHeader(
          title: 'Payment History',
          subtitle: 'Your rental payments',
          showBack: true),
      body: SafeArea(
          top: false,
          child: payments.when(
            error: (_, __) =>
                const Center(child: Text('Unable to load payment history.')),
            loading: () => const Center(child: CircularProgressIndicator()),
            data: (view) {
              if (view.isEmpty) {
                return const Center(
                    child: Text('No recorded payments',
                        style: TextStyle(color: RentalDesign.muted)));
              }
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Year',
                                  style: TextStyle(
                                      fontSize: 12, color: RentalDesign.muted)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                key: ValueKey(view.selected),
                                initialValue: view.selected,
                                decoration: InputDecoration(
                                    filled: true,
                                    fillColor: RentalDesign.surface,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: RentalDesign.border))),
                                items: [
                                  const DropdownMenuItem(
                                      value: '', child: Text('All years')),
                                  for (final year in view.years)
                                    DropdownMenuItem(
                                        value: year, child: Text(year)),
                                ],
                                onChanged: (value) => ref
                                    .read(selectedYearProvider(client.id)
                                        .notifier)
                                    .select(value == '' ? null : value),
                              ),
                              const SizedBox(height: 16),
                              Text(view.countLabel,
                                  style: const TextStyle(
                                      color: RentalDesign.muted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ])),
                    Expanded(
                        child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: view.rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _PaymentCard(row: view.rows[index]),
                    )),
                  ]);
            },
          )),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentRow row;
  const _PaymentCard({required this.row});
  @override
  Widget build(BuildContext context) => RentalSurface(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(row.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(row.subtitle,
                    style: const TextStyle(
                        fontSize: 13, color: RentalDesign.muted)),
              ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const RentalStatusChip(label: 'Paid'),
            if (row.amount != null)
              Text(row.amount!,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
        ]),
      );
}
