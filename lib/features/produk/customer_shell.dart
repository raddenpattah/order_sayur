import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../keranjang/cart_controller.dart';
import '../keranjang/cart_page.dart';
import '../pesanan/customer_orders_page.dart';
import 'customer_store_page.dart';

class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).values.fold<int>(0, (a, b) => a + b);
    final pages = [
      const CustomerStorePage(showFavoritesOnly: false),
      const CartPage(),
      const CustomerStorePage(showFavoritesOnly: true),
      const CustomerOrdersPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('IntelFresh'),
        actions: [
          if (_tab == 0)
            IconButton(
              tooltip: 'Keranjang',
              onPressed: () => setState(() => _tab = 1),
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          IconButton(
            tooltip: 'Favorit',
            onPressed: () => setState(() => _tab = 2),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: 'Keranjang',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
        ],
      ),
    );
  }
}
