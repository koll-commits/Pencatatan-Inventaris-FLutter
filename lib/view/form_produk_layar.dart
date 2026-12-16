import 'package:flutter/material.dart';

import '../model/category.dart';
import '../model/product.dart';

/// Validasi nama produk: dirapikan dengan trim() sebelum menghitung panjang.
String? galatNamaProduk(String masukan) {
  final bersih = masukan.trim();
  if (bersih.length < 3) {
    return 'Nama barang minimal 3 karakter.';
  }
  return null;
}

/// Form tambah/ubah produk. Menutup dirinya dengan [Product] saat disimpan,
/// atau dengan `null` jika dibatalkan.
class FormProdukLayar extends StatefulWidget {
  final Product? produkAwal;
  final List<Category> daftarKategori;

  const FormProdukLayar({
    super.key,
    this.produkAwal,
    required this.daftarKategori,
  });

  @override
  State<FormProdukLayar> createState() => _FormProdukLayarState();
}

class _FormProdukLayarState extends State<FormProdukLayar> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _stokController;
  late String _categoryId;

  @override
  void initState() {
    super.initState();
    _namaController =
        TextEditingController(text: widget.produkAwal?.name ?? '');
    _stokController = TextEditingController(
      text: widget.produkAwal?.stock.toString() ?? '0',
    );
    _categoryId = widget.produkAwal?.categoryId ??
        (widget.daftarKategori.isNotEmpty ? widget.daftarKategori.first.id : '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_form.currentState?.validate() != true) return;
    Navigator.of(context).pop(
      Product(
        id: widget.produkAwal?.id ??
            'p-${DateTime.now().microsecondsSinceEpoch}',
        name: _namaController.text.trim(),
        categoryId: _categoryId,
        stock: int.parse(_stokController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modeUbah = widget.produkAwal != null;

    return Scaffold(
      appBar: AppBar(title: Text(modeUbah ? 'Ubah produk' : 'Tambah produk')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(labelText: 'Nama Produk'),
                    validator: (nilai) => galatNamaProduk(nilai ?? ''),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _categoryId.isNotEmpty ? _categoryId : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: widget.daftarKategori
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _categoryId = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stokController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      return (n == null || n < 0) ? 'Angka >= 0' : null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _simpan,
              child: const Text('Simpan'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
