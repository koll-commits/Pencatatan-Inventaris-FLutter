import 'package:flutter/material.dart';

import '../model/category.dart';
import '../model/product.dart';
import '../state/inventaris_notifier.dart';
import 'form_produk_layar.dart';
import 'widget/daftar_produk.dart';

class DaftarProdukLayar extends StatefulWidget {
  const DaftarProdukLayar({
    super.key,
    required this.notifier,
  });

  final InventarisNotifier notifier;

  @override
  State<DaftarProdukLayar> createState() => _DaftarProdukLayarState();
}

class _DaftarProdukLayarState extends State<DaftarProdukLayar> {
  String _kategoriTerpilihId = 'all';

  String _namaKategori(List<Category> daftarKategori, String categoryId) {
    for (final c in daftarKategori) {
      if (c.id == categoryId) return c.name;
    }
    return 'Lainnya';
  }

  // push<Product> menunggu form ditutup. Hasilnya null jika pengguna Batal.
  Future<void> _bukaFormProduk(
    List<Category> daftarKategori, {
    Product? produkAwal,
  }) async {
    final produk = await Navigator.of(context).push<Product>(
      MaterialPageRoute(
        builder: (_) => FormProdukLayar(
          produkAwal: produkAwal,
          daftarKategori: daftarKategori,
        ),
      ),
    );

    // Layar bisa tertutup selama form terbuka.
    if (!mounted || produk == null) return;
    if (produkAwal == null) {
      await widget.notifier.tambahProduk(produk);
    } else {
      await widget.notifier.ubahProduk(produk);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.notifier,
      builder: (context, _) {
        final notifier = widget.notifier;
        final produkTampil = notifier.produk.where((p) {
          return _kategoriTerpilihId == 'all' ||
              p.categoryId == _kategoriTerpilihId;
        }).toList();

        return Scaffold(
          body: Column(
            children: [
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('Semua'),
                        selected: _kategoriTerpilihId == 'all',
                        onSelected: (_) =>
                            setState(() => _kategoriTerpilihId = 'all'),
                      ),
                    ),
                    ...notifier.kategori.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(c.name),
                          selected: _kategoriTerpilihId == c.id,
                          onSelected: (_) =>
                              setState(() => _kategoriTerpilihId = c.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: IsiDaftarProduk(
                  memuat: notifier.sedangMemuat,
                  gagal: notifier.pesanGagal != null,
                  daftar: produkTampil,
                  namaKategori: (id) => _namaKategori(notifier.kategori, id),
                  onCobaLagi: notifier.muatData,
                  onTapProduk: (p) => _bukaFormProduk(
                    notifier.kategori,
                    produkAwal: p,
                  ),
                  onUbahProduk: (p) => _bukaFormProduk(
                    notifier.kategori,
                    produkAwal: p,
                  ),
                  onHapusProduk: (p) => notifier.hapusProduk(p.id),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Tambah produk',
            onPressed: (!notifier.sedangMemuat && notifier.pesanGagal == null)
                ? () => _bukaFormProduk(notifier.kategori)
                : null,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
