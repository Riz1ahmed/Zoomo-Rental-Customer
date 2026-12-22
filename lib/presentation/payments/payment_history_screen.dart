import 'payment_display.dart';
import 'payment_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/common/theme.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  final ClientModel client;

  const PaymentHistoryScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(paymentHistoryViewProvider(client));
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: payments.when(
        error: (_, __) =>
            const Center(child: Text('Unable to load payment history.')),
        loading: () => const Center(child: CircularProgressIndicator()),
        data: (view) {
          if (view.isEmpty) {
            return const Center(
                child: Text('No recorded payments',
                    style: TextStyle(color: AppColors.textSecondary)));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(view.selected),
                  initialValue: view.selected,
                  decoration: const InputDecoration(labelText: 'Year'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('All years')),
                    for (final year in view.years)
                      DropdownMenuItem(value: year, child: Text(year)),
                  ],
                  onChanged: (value) => ref
                      .read(selectedYearProvider(client.id).notifier)
                      .select(value == '' ? null : value),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: view.rows.length,
                  itemBuilder: (context, index) {
                    final row = view.rows[index];
                    return Card(
                      child: ListTile(
                        isThreeLine: row.isThreeLine,
                        title: Text(row.title,
                            style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text(row.subtitle),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Paid',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                            if (row.amount != null)
                              Text(row.amount!,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
