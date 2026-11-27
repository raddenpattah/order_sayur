import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import 'product.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref),
);

final productsProvider = FutureProvider<List<Product>>(
  (ref) => ref.watch(productRepositoryProvider).getProducts(),
);

final categoriesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(productRepositoryProvider).getCategories(),
);

final favoriteIdsProvider = FutureProvider<Set<int>>(
  (ref) => ref.watch(productRepositoryProvider).getFavoriteIds(),
);

class ProductRepository {
  ProductRepository(this._ref);

  final Ref _ref;

  Future<List<Product>> getProducts() async {
    final rows = await _ref
        .read(supabaseProvider)
        .from('products')
        .select('*, categories(nama)')
        .eq('aktif', true)
        .order('nama');
    return rows.map(Product.fromMap).toList();
  }

  Future<List<String>> getCategories() async {
    final rows = await _ref
        .read(supabaseProvider)
        .from('categories')
        .select('nama')
        .order('id');
    return rows.map((row) => row['nama'] as String).toList();
  }

  Future<Set<int>> getFavoriteIds() async {
    final userId = _ref.read(supabaseProvider).auth.currentUser!.id;
    final rows = await _ref
        .read(supabaseProvider)
        .from('favorites')
        .select('product_id')
        .eq('user_id', userId);
    return rows.map((row) => (row['product_id'] as num).toInt()).toSet();
  }

  Future<void> setFavorite(int productId, bool isFavorite) async {
    final client = _ref.read(supabaseProvider);
    final userId = client.auth.currentUser!.id;
    if (isFavorite) {
      await client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } else {
      await client.from('favorites').insert({
        'user_id': userId,
        'product_id': productId,
      });
    }
    _ref.invalidate(favoriteIdsProvider);
  }
}
