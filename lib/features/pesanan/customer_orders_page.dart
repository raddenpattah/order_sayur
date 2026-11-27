import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'orders_repository.dart';

final _orderCurrency = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
final _orderDate = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

class CustomerOrdersPage extends ConsumerWidget {
  const CustomerOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(customerOrdersProvider);
    return orders.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Riwayat pesanan tidak dapat dimuat: $error'),
            TextButton(
              onPressed: () => ref.invalidate(customerOrdersProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
      data: (rows) {
        if (rows.isEmpty) return const Center(child: Text('Belum ada pesanan.'));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Riwayat pesanan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final order in rows)
              Card(
                child: ListTile(
                  title: Text('${order['kode']} · ${_statusLabel(order['status'] as String)}'),
                  subtitle: Text(
                    '${_orderDate.format(DateTime.parse(order['created_at'] as String).toLocal())}\n'
                    '${order['alamat']}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    _orderCurrency.format((order['total'] as num).toInt()),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _statusLabel(String status) => switch (status) {
      'baru' => 'Baru',
      'disiapkan' => 'Disiapkan',
      'diantar' => 'Diantar',
      'selesai' => 'Selesai',
      _ => status,
    };
