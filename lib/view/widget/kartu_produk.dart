import 'package:flutter/material.dart';

import '../../model/product.dart';

/// Kartu satu produk: ketuk untuk membuka detail, menu untuk ubah atau hapus.
class KartuProduk extends StatelessWidget {
  final Product produk;
  final String namaKategori;
  final VoidCallback onBuka;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  const KartuProduk({
    super.key,
    required this.produk,
    required this.namaKategori,
    required this.onBuka,
    required this.onUbah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Semantics(
        label: 'Produk ${produk.name}, kategori $namaKategori, stok ${produk.stock}',
        child: ListTile(
          onTap: onBuka,
          title: Text(produk.name),
          subtitle: Text('$namaKategori • Stok: ${produk.stock}'),
          trailing: PopupMenuButton<String>(
            tooltip: 'Aksi ${produk.name}',
            onSelected: (aksi) {
              if (aksi == 'ubah') onUbah();
              if (aksi == 'hapus') onHapus();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ubah', child: Text('Ubah')),
              PopupMenuItem(value: 'hapus', child: Text('Hapus')),
            ],
          ),
        ),
      ),
    );
  }
}
