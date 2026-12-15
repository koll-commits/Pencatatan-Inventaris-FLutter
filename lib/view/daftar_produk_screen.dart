import 'package:flutter/material.dart';

import '../model/category.dart';
import '../model/product.dart';
import '../state/inventaris_notifier.dart';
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
  String _kataKunci = '';
  String _kategoriTerpilihId = 'all';

  String _namaKategori(List<Category> daftarKategori, String categoryId) {
    for (final c in daftarKategori) {
      if (c.id == categoryId) return c.name;
    }
    return 'Lainnya';
  }

  Future<void> _bukaFormProduk(
    BuildContext context,
    List<Category> daftarKategori, {
    Product? produkAwal,
  }) async {
    final produk = await showDialog<Product>(
      context: context,
      builder: (_) => _FormProdukDialog(
        produkAwal: produkAwal,
        daftarKategori: daftarKategori,
      ),
    );

    if (produk == null) return;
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
        final query = _kataKunci.trim().toLowerCase();
        final produkTampil = notifier.produk.where((p) {
          final cocokKat = _kategoriTerpilihId == 'all' ||
              p.categoryId == _kategoriTerpilihId;
          final cocokCari =
              query.isEmpty || p.name.toLowerCase().contains(query);
          return cocokKat && cocokCari;
        }).toList();

        return Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _kataKunci = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama produk...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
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
                    context,
                    notifier.kategori,
                    produkAwal: p,
                  ),
                  onUbahProduk: (p) => _bukaFormProduk(
                    context,
                    notifier.kategori,
                    produkAwal: p,
                  ),
                  onHapusProduk: (p) => notifier.hapusProduk(p.id),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (!notifier.sedangMemuat && notifier.pesanGagal == null)
                ? () => _bukaFormProduk(context, notifier.kategori)
                : null,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class _FormProdukDialog extends StatefulWidget {
  const _FormProdukDialog({
    this.produkAwal,
    required this.daftarKategori,
  });

  final Product? produkAwal;
  final List<Category> daftarKategori;

  @override
  State<_FormProdukDialog> createState() => _FormProdukDialogState();
}

class _FormProdukDialogState extends State<_FormProdukDialog> {
  final _formKey = GlobalKey<FormState>();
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

  @override
  Widget build(BuildContext context) {
    final modeUbah = widget.produkAwal != null;

    return AlertDialog(
      title: Text(modeUbah ? 'Ubah Produk' : 'Tambah Produk'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _categoryId.isNotEmpty ? _categoryId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: widget.daftarKategori
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _categoryId = val);
              },
            ),
            const SizedBox(height: 8),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              Product(
                id: widget.produkAwal?.id ??
                    'p-${DateTime.now().microsecondsSinceEpoch}',
                name: _namaController.text.trim(),
                categoryId: _categoryId,
                stock: int.parse(_stokController.text.trim()),
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
