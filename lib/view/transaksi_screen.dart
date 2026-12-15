import 'package:flutter/material.dart';

import '../model/product.dart';
import '../state/inventaris_notifier.dart';

class TransaksiLayar extends StatelessWidget {
  const TransaksiLayar({
    super.key,
    required this.notifier,
  });

  final InventarisNotifier notifier;

  String _namaProduk(List<Product> daftarProduk, String productId) {
    for (final p in daftarProduk) {
      if (p.id == productId) return p.name;
    }
    return 'Produk #$productId';
  }

  Future<void> _bukaFormTransaksi(
    BuildContext context,
    List<Product> daftarProduk,
  ) async {
    if (daftarProduk.isEmpty) return;

    final hasil = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => _FormTransaksiDialog(daftarProduk: daftarProduk),
    );

    if (hasil != null) {
      await notifier.catatTransaksi(
        productId: (hasil['product'] as Product).id,
        tipe: hasil['type'] as String,
        jumlah: hasil['quantity'] as int,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final daftarTransaksi = notifier.transaksi;
        final daftarProduk = notifier.produk;

        return Scaffold(
          body: daftarTransaksi.isEmpty
              ? const Center(child: Text('Belum ada transaksi stok.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: daftarTransaksi.length,
                  itemBuilder: (context, index) {
                    final trx = daftarTransaksi[index];
                    final isMasuk = trx.type == 'in';

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isMasuk ? Colors.green : Colors.red,
                        ),
                        title: Text(_namaProduk(daftarProduk, trx.productId)),
                        subtitle: Text(
                          '${isMasuk ? 'Masuk' : 'Keluar'} • '
                          '${trx.createdAt.day}/${trx.createdAt.month}/${trx.createdAt.year}',
                        ),
                        trailing: Text(
                          '${isMasuk ? '+' : '-'}${trx.quantity}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isMasuk ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _bukaFormTransaksi(context, daftarProduk),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class _FormTransaksiDialog extends StatefulWidget {
  const _FormTransaksiDialog({required this.daftarProduk});

  final List<Product> daftarProduk;

  @override
  State<_FormTransaksiDialog> createState() => _FormTransaksiDialogState();
}

class _FormTransaksiDialogState extends State<_FormTransaksiDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _produkId;
  String _tipe = 'in';
  final _jumlahController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    _produkId = widget.daftarProduk.first.id;
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  Product get _produkTerpilih =>
      widget.daftarProduk.firstWhere((p) => p.id == _produkId);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catat Transaksi Stok'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _produkId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Produk'),
              items: widget.daftarProduk
                  .map((p) => DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} (Stok: ${p.stock})'),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _produkId = val);
              },
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _tipe,
              decoration: const InputDecoration(labelText: 'Tipe'),
              items: const [
                DropdownMenuItem(value: 'in', child: Text('Stok Masuk (in)')),
                DropdownMenuItem(
                    value: 'out', child: Text('Stok Keluar (out)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _tipe = val);
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah'),
              validator: (v) {
                final jumlah = int.tryParse(v?.trim() ?? '');
                if (jumlah == null || jumlah <= 0) {
                  return 'Jumlah harus lebih dari 0';
                }
                if (_tipe == 'out' && jumlah > _produkTerpilih.stock) {
                  return 'Stok tidak mencukupi (tersedia: ${_produkTerpilih.stock})';
                }
                return null;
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
            final jumlah = int.parse(_jumlahController.text.trim());
            Navigator.pop(context, {
              'product': _produkTerpilih,
              'type': _tipe,
              'quantity': jumlah,
            });
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
