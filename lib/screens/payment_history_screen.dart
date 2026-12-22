import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/client_model.dart';
import '../models/payment_record.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final ClientModel client;
  final FirestoreService? firestore;

  const PaymentHistoryScreen({super.key, required this.client, this.firestore});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late final _firestore = widget.firestore ?? FirestoreService();
  late final _payments = _firestore.watchPayments(widget.client.id);
  late final _client = _firestore.watchClient(widget.client.id);
  String? _selectedYear;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: StreamBuilder<ClientModel?>(
        stream: _client,
        initialData: widget.client,
        builder: (context, clientSnapshot) {
          final showAmount = !clientSnapshot.hasError &&
              clientSnapshot.data?.showRentalAmount == true;
          return StreamBuilder<List<PaymentRecord>>(
            stream: _payments,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                    child: Text('Unable to load payment history.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final records = snapshot.data!;
              if (records.isEmpty) {
                return const Center(
                    child: Text('No recorded payments',
                        style: TextStyle(color: AppColors.textSecondary)));
              }

              final years = records
                  .where((record) => record.billingMonth.length >= 4)
                  .map((record) => record.billingMonth.substring(0, 4))
                  .toSet()
                  .toList()
                ..sort((a, b) => b.compareTo(a));
              final selected =
                  years.contains(_selectedYear) ? _selectedYear : null;
              final filtered = selected == null
                  ? records
                  : records
                      .where((record) =>
                          record.billingMonth.startsWith('$selected-'))
                      .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(selected),
                      initialValue: selected ?? '',
                      decoration: const InputDecoration(labelText: 'Year'),
                      items: [
                        const DropdownMenuItem(
                            value: '', child: Text('All years')),
                        for (final year in years)
                          DropdownMenuItem(value: year, child: Text(year)),
                      ],
                      onChanged: (value) => setState(
                          () => _selectedYear = value == '' ? null : value),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final record = filtered[index];
                        final confirmed = record.confirmedAt == null
                            ? 'Confirmation pending'
                            : DateFormat('dd/MM/yy, HH:mm')
                                .format(record.confirmedAt!);
                        final due = record.dueDate == null
                            ? null
                            : DateFormat('dd/MM/yy').format(record.dueDate!);
                        return Card(
                          child: ListTile(
                            isThreeLine: due != null,
                            title: Text(
                                PaymentRecord.monthLabel(record.billingMonth),
                                style: Theme.of(context).textTheme.titleMedium),
                            subtitle: Text(due == null
                                ? 'Confirmed: $confirmed'
                                : 'Due: $due\nConfirmed: $confirmed'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Paid',
                                    style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600)),
                                if (showAmount && record.amount.isNotEmpty)
                                  Text(record.amount,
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
          );
        },
      ),
    );
  }
}
