import 'package:flutter/material.dart';

import '../model/Supplier.dart';
import '../state/inventaris_notifier.dart';

class SupplierLayar extends StatelessWidget {
  const SupplierLayar({
    super.key,
    required this.notifier,
  });

  final InventarisNotifier notifier;

  Future<void> _bukaFormSupplier(BuildContext context) async {
    final supplier = await showDialog<Supplier>(
      context: context,
      builder: (_) => const _FormSupplierDialog(),
    );

    if (supplier != null) {
      await notifier.tambahPemasok(supplier);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final daftarSupplier = notifier.pemasok;

        return Scaffold(
          body: daftarSupplier.isEmpty
              ? const Center(child: Text('Belum ada data supplier.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: daftarSupplier.length,
                  itemBuilder: (context, index) {
                    final s = daftarSupplier[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.local_shipping_outlined),
                        ),
                        title: Text(s.name),
                        subtitle: Text('${s.phone}\n${s.address}'),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Hapus',
                          onPressed: () => notifier.hapusPemasok(s.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _bukaFormSupplier(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class _FormSupplierDialog extends StatefulWidget {
  const _FormSupplierDialog();

  @override
  State<_FormSupplierDialog> createState() => _FormSupplierDialogState();
}

class _FormSupplierDialogState extends State<_FormSupplierDialog> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Supplier'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Supplier'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            TextFormField(
              controller: _teleponController,
              decoration: const InputDecoration(labelText: 'Telepon'),
            ),
            TextFormField(
              controller: _alamatController,
              decoration: const InputDecoration(labelText: 'Alamat'),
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
              Supplier(
                id: 's-${DateTime.now().microsecondsSinceEpoch}',
                name: _namaController.text.trim(),
                phone: _teleponController.text.trim(),
                address: _alamatController.text.trim(),
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
