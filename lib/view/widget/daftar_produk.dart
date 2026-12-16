import 'package:flutter/material.dart';

import '../../model/product.dart';
import 'kartu_produk.dart';
import 'kisi_kartu.dart';

class IsiDaftarProduk extends StatelessWidget {
  const IsiDaftarProduk({
    super.key,
    required this.memuat,
    required this.gagal,
    required this.daftar,
    required this.namaKategori,
    required this.onCobaLagi,
    required this.onTapProduk,
    required this.onUbahProduk,
    required this.onHapusProduk,
  });

  final bool memuat;
  final bool gagal;
  final List<Product> daftar;
  final String Function(String categoryId) namaKategori;
  final VoidCallback onCobaLagi;
  final void Function(Product product) onTapProduk;
  final void Function(Product product) onUbahProduk;
  final void Function(Product product) onHapusProduk;

  @override
  Widget build(BuildContext context) {
    // 1. Sedang memuat
    if (memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Gagal (diperiksa sebelum daftar kosong)
    if (gagal) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Data tidak dapat dimuat.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onCobaLagi,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Kosong
    if (daftar.isEmpty) {
      return const Center(child: Text('Belum ada produk.'));
    }

    // 4. Berhasil (ada data) — susun responsif dengan KisiKartu
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: KisiKartu(
          children: [
            for (final produk in daftar)
              KartuProduk(
                produk: produk,
                namaKategori: namaKategori(produk.categoryId),
                onBuka: () => onTapProduk(produk),
                onUbah: () => onUbahProduk(produk),
                onHapus: () => onHapusProduk(produk),
              ),
          ],
        ),
      ),
    );
  }
}
