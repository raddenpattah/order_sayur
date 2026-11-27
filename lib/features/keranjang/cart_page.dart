import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/app_providers.dart';
import '../produk/product_repository.dart';
import 'cart_controller.dart';

final _cartCurrency = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _checkout(Map<int, int> cart) async {
    if (_name.text.trim().isEmpty || _address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama penerima dan alamat pengantaran.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final items = cart.entries
          .map((entry) => {
                'product_id': entry.key,
                'qty': entry.value,
              })
          .toList();
      final result = await ref.read(supabaseProvider).rpc(
        'create_order',
        params: {
          'p_nama_penerima': _name.text.trim(),
          'p_alamat': _address.text.trim(),
          'p_items': items,
          'p_metode_bayar': 'cod',
        },
      );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(productsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pesanan ${result['kode']} berhasil dibuat. Bayar di tempat.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pesanan gagal dibuat: ${readableError(error)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final products = ref.watch(productsProvider);
    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Gagal memuat produk: $error')),
      data: (items) {
        final byId = {for (final product in items) product.id: product};
        final selected = cart.entries
            .where((entry) => byId.containsKey(entry.key))
            .toList();
        final total = selected.fold<int>(
          0,
          (sum, entry) => sum + byId[entry.key]!.harga * entry.value,
        );
        if (selected.isEmpty) {
          return const Center(child: Text('Keranjang masih kosong. Pilih produk di beranda.'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Keranjang',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final entry in selected)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.eco)),
                  title: Text(byId[entry.key]!.nama),
                  subtitle: Text(_cartCurrency.format(byId[entry.key]!.harga)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () =>
                            ref.read(cartProvider.notifier).removeOne(entry.key),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${entry.value}'),
                      IconButton(
                        onPressed: entry.value >= byId[entry.key]!.stok
                            ? null
                            : () => ref.read(cartProvider.notifier).add(entry.key),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama penerima'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _address,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Alamat pengantaran'),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontSize: 16)),
                Text(
                  _cartCurrency.format(total),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _submitting ? null : () => _checkout(Map.of(cart)),
              child: Text(_submitting
                  ? 'Memproses pesanan...'
                  : 'Pesan sekarang (bayar di tempat)'),
            ),
          ],
        );
      },
    );
  }
}
