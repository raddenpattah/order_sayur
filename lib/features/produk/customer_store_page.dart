import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../keranjang/cart_controller.dart';
import 'product.dart';
import 'product_repository.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

class CustomerStorePage extends ConsumerStatefulWidget {
  const CustomerStorePage({required this.showFavoritesOnly, super.key});

  final bool showFavoritesOnly;

  @override
  ConsumerState<CustomerStorePage> createState() => _CustomerStorePageState();
}

class _CustomerStorePageState extends ConsumerState<CustomerStorePage> {
  final _search = TextEditingController();
  String _category = 'Semua';
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(Product product, bool favorite) async {
    try {
      await ref
          .read(productRepositoryProvider)
          .setFavorite(product.id, favorite);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui favorit: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final categories = ref.watch(categoriesProvider);
    final favorites = ref.watch(favoriteIdsProvider);
    final cart = ref.watch(cartProvider);
    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _LoadError(
        message: 'Produk tidak dapat dimuat: $error',
        retry: () => ref.invalidate(productsProvider),
      ),
      data: (allProducts) => categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _LoadError(
          message: 'Kategori tidak dapat dimuat: $error',
          retry: () => ref.invalidate(categoriesProvider),
        ),
        data: (categoryNames) => favorites.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _LoadError(
            message: 'Favorit tidak dapat dimuat: $error',
            retry: () => ref.invalidate(favoriteIdsProvider),
          ),
          data: (favoriteIds) {
            final visible = allProducts.where((product) {
              final matchesSearch =
                  product.nama.toLowerCase().contains(_query.toLowerCase());
              final matchesCategory =
                  _category == 'Semua' || product.kategori == _category;
              final matchesFavorite =
                  !widget.showFavoritesOnly || favoriteIds.contains(product.id);
              return matchesSearch && matchesCategory && matchesFavorite;
            }).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                if (!widget.showFavoritesOnly) ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Panen segar hari ini!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Diskon sampai 20% untuk semua sayur organik',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Cari sayur segar, buah, herbal...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Kategori sayur',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        'Semua',
                        ...categoryNames,
                      ].map((name) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(name),
                            selected: name == _category,
                            onSelected: (_) => setState(() => _category = name),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Rekomendasi segar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ] else
                  const Text(
                    'Favorit',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      widget.showFavoritesOnly
                          ? 'Belum ada produk favorit.'
                          : 'Produk tidak ditemukan. Coba kata kunci atau kategori lain.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visible.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final product = visible[index];
                      return _ProductCard(
                        product: product,
                        favorite: favoriteIds.contains(product.id),
                        quantity: cart[product.id] ?? 0,
                        onFavorite: () => _toggleFavorite(
                          product,
                          favoriteIds.contains(product.id),
                        ),
                        onAdd: () {
                          if ((cart[product.id] ?? 0) >= product.stok) return;
                          ref.read(cartProvider.notifier).add(product.id);
                        },
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.favorite,
    required this.quantity,
    required this.onFavorite,
    required this.onAdd,
  });

  final Product product;
  final bool favorite;
  final int quantity;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: product.fotoUrl == null
                          ? ColoredBox(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              child: Icon(
                                Icons.eco,
                                size: 54,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            )
                          : Image.network(
                              product.fotoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) => const Icon(
                                Icons.broken_image_outlined,
                                size: 48,
                              ),
                            ),
                    ),
                  ),
                  if (product.label != null)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Chip(
                        label: Text(
                          product.label!,
                          style: const TextStyle(fontSize: 10),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IconButton.filledTonal(
                      onPressed: onFavorite,
                      tooltip: 'Favorit',
                      icon: Icon(
                        favorite ? Icons.favorite : Icons.favorite_border,
                        color: favorite ? Colors.red : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(product.nama, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              product.deskripsi,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Stok ${product.stok} ${product.satuan}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _rupiah.format(product.harga),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton.filled(
                  onPressed: quantity >= product.stok || product.stok <= 0
                      ? null
                      : onAdd,
                  tooltip: 'Tambah ke keranjang',
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.retry});

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
            OutlinedButton(onPressed: retry, child: const Text('Coba lagi')),
          ],
        ),
      );
}
