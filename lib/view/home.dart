import 'package:flutter/material.dart';

import '../state/inventaris_notifier.dart';
import 'daftar_produk_screen.dart';
import 'supplier_screen.dart';
import 'transaksi_screen.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.notifier,
  });

  final InventarisNotifier notifier;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _indeksTab = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = [
      DaftarProdukLayar(notifier: widget.notifier),
      TransaksiLayar(notifier: widget.notifier),
      SupplierLayar(notifier: widget.notifier),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Inventari')),
      body: halaman[_indeksTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (idx) => setState(() => _indeksTab = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping),
            label: 'Supplier',
          ),
        ],
      ),
    );
  }
}
