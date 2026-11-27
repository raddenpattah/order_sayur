import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/app_providers.dart';
import '../auth/auth_repository.dart';
import '../pesanan/receipt_pdf.dart';
import 'admin_repository.dart';

final _adminCurrency = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
const _statusNames = {
  'baru': 'Baru',
  'disiapkan': 'Disiapkan',
  'diantar': 'Diantar',
  'selesai': 'Selesai',
};

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage> {
  int _tab = 0;
  String _filter = 'baru';

  @override
  Widget build(BuildContext context) {
    ref.listen(adminOrdersProvider, (previous, next) {
      if (previous?.valueOrNull != next.valueOrNull) {
        ref.invalidate(adminStatsProvider);
      }
    });
    final orders = ref.watch(adminOrdersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('IntelFresh Admin'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: switch (_tab) {
        0 => _dashboard(),
        1 => _orders(orders),
        _ => _stocks(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Stok',
          ),
        ],
      ),
    );
  }

  Widget _dashboard() {
    final stats = ref.watch(adminStatsProvider);
    return stats.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _errorPanel(
        'Ringkasan tidak dapat dimuat: $error',
        () => ref.invalidate(adminStatsProvider),
      ),
      data: (value) {
        final difference = value.perubahanPersen;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Ringkasan hari ini',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total omzet hari ini (pesanan selesai)'),
                    Text(
                      _adminCurrency.format(value.omzetHariIni),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${difference >= 0 ? '+' : ''}$difference% dari kemarin',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.6,
              children: [
                for (final status in AdminRepository.statuses)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${value.jumlahPerStatus[status] ?? 0}',
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(_statusNames[status]!),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () => setState(() => _tab = 1),
              child: const Text('Buka daftar pesanan'),
            ),
          ],
        );
      },
    );
  }

  Widget _orders(AsyncValue<List<Map<String, dynamic>>> orders) {
    return orders.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _errorPanel(
        'Daftar pesanan tidak dapat dimuat: $error',
        () => ref.invalidate(adminOrdersProvider),
      ),
      data: (rows) {
        final visible = rows.where((row) => row['status'] == _filter).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Daftar pesanan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final status in AdminRepository.statuses)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(
                          '${_statusNames[status]} (${rows.where((r) => r['status'] == status).length})',
                        ),
                        selected: _filter == status,
                        onSelected: (_) => setState(() => _filter = status),
                      ),
                    ),
                ],
              ),
            ),
            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(26),
                child: Text('Tidak ada pesanan di status ini.'),
              ),
            for (final order in visible) _orderCard(order),
          ],
        );
      },
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    final status = order['status'] as String;
    final canAdvance = status != 'selesai';
    final date = DateTime.parse(order['created_at'] as String).toLocal();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order['kode'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                Chip(label: Text(_statusNames[status] ?? status)),
              ],
            ),
            Text('${order['nama_penerima']} · ${order['alamat']}'),
            Text(DateFormat('dd/MM/yyyy HH:mm').format(date)),
            Text(
              'Metode bayar: Bayar di tempat · ${_adminCurrency.format((order['total'] as num).toInt())}',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _runReceipt(order, share: false),
                  icon: const Icon(Icons.print),
                  label: const Text('Cetak nota'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _runReceipt(order, share: true),
                  icon: const Icon(Icons.share),
                  label: const Text('Bagikan PDF'),
                ),
                if (canAdvance)
                  FilledButton(
                    onPressed: () => _advance(order),
                    child: Text('Lanjut: ${_statusNames[_next(status)]}'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _next(String status) => switch (status) {
        'baru' => 'disiapkan',
        'disiapkan' => 'diantar',
        _ => 'selesai',
      };

  Future<void> _advance(Map<String, dynamic> order) async {
    try {
      await ref.read(adminRepositoryProvider).advanceStatus(order);
      ref.invalidate(adminStatsProvider);
    } catch (error) {
      _showError('Status pesanan gagal diperbarui: $error');
    }
  }

  Future<void> _runReceipt(
    Map<String, dynamic> order, {
    required bool share,
  }) async {
    try {
      final client = ref.read(supabaseProvider);
      if (share) {
        await ReceiptPdf.shareOrder(client, order);
      } else {
        await ReceiptPdf.printOrder(client, order);
      }
    } catch (error) {
      _showError('Nota gagal diproses: $error');
    }
  }

  Widget _stocks() {
    final products = ref.watch(adminProductsProvider);
    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _errorPanel(
        'Daftar stok tidak dapat dimuat: $error',
        () => ref.invalidate(adminProductsProvider),
      ),
      data: (items) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Stok produk',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Card(
              child: ListTile(
                title: Text(item['nama'] as String),
                subtitle: Text(
                  (item['categories'] as Map<String, dynamic>?)?['nama'] as String? ??
                      '',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${item['stok']} ${item['satuan']}'),
                    IconButton(
                      tooltip: 'Ubah stok',
                      onPressed: () => _editStock(item),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _editStock(Map<String, dynamic> product) async {
    final controller = TextEditingController(text: '${product['stok']}');
    final stock = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ubah stok ${product['nama']}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Jumlah stok'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value >= 0) Navigator.pop(context, value);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (stock == null) return;
    try {
      await ref
          .read(adminRepositoryProvider)
          .setStock((product['id'] as num).toInt(), stock);
      ref.invalidate(adminProductsProvider);
    } catch (error) {
      _showError('Stok gagal diperbarui: $error');
    }
  }

  Widget _errorPanel(String message, VoidCallback retry) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(message, textAlign: TextAlign.center),
            ),
            OutlinedButton(onPressed: retry, child: const Text('Coba lagi')),
          ],
        ),
      );

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
