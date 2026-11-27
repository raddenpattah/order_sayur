import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartProvider =
    StateNotifierProvider<CartController, Map<int, int>>((ref) {
  return CartController();
});

class CartController extends StateNotifier<Map<int, int>> {
  CartController() : super(const {});

  void add(int productId) {
    state = {...state, productId: (state[productId] ?? 0) + 1};
  }

  void removeOne(int productId) {
    final updated = {...state};
    final quantity = updated[productId] ?? 0;
    if (quantity <= 1) {
      updated.remove(productId);
    } else {
      updated[productId] = quantity - 1;
    }
    state = updated;
  }

  void clear() => state = const {};
}
