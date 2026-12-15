import 'package:flutter/foundation.dart' hide Category;

import '../data/repositori_inventaris.dart';
import '../model/Category.dart';
import '../model/Product.dart';
import '../model/Supplier.dart';
import '../model/stock_transaction.dart';

class InventarisNotifier extends ChangeNotifier {
  final RepositoriInventaris _repositori;

  InventarisNotifier(this._repositori);

  bool _memuat = false;
  bool _gagal = false;
  bool _ditutup = false;

  List<Product> _produk = [];
  List<Category> _kategori = [];
  List<Supplier> _pemasok = [];
  List<StockTransaction> _transaksi = [];

  bool get memuat => _memuat;
  bool get gagal => _gagal;

  List<Product> get produk => List.unmodifiable(_produk);
  List<Category> get kategori => List.unmodifiable(_kategori);
  List<Supplier> get pemasok => List.unmodifiable(_pemasok);
  List<StockTransaction> get transaksi => List.unmodifiable(_transaksi);

  void _beritahu() {
    if (!_ditutup) notifyListeners();
  }

  Future<void> muatData() async {
    _memuat = true;
    _gagal = false;
    _beritahu();

    try {
      _produk = await _repositori.ambilSemuaProduk();
      _kategori = await _repositori.ambilSemuaKategori();
      _pemasok = await _repositori.ambilSemuaPemasok();
      _transaksi = await _repositori.ambilSemuaTransaksi();
    } catch (_) {
      _gagal = true;
    } finally {
      _memuat = false;
      _beritahu();
    }
  }

  Future<void> tambahProduk(Product produk) async {
    try {
      await _repositori.tambahProduk(produk);
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  Future<void> ubahProduk(Product produk) async {
    try {
      await _repositori.ubahProduk(produk);
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  Future<void> hapusProduk(String id) async {
    try {
      await _repositori.hapusProduk(id);
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  Future<void> catatTransaksi({
    required Product product,
    required String type,
    required int quantity,
  }) async {
    if (type == 'out' && product.stock < quantity) return;

    final stokBaru =
        type == 'in' ? product.stock + quantity : product.stock - quantity;

    try {
      await _repositori.ubahProduk(product.copyWith(stock: stokBaru));
      await _repositori.tambahTransaksi(
        StockTransaction(
          id: 't-${DateTime.now().microsecondsSinceEpoch}',
          productId: product.id,
          type: type,
          quantity: quantity,
          createdAt: DateTime.now(),
        ),
      );
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  Future<void> tambahPemasok(Supplier pemasok) async {
    try {
      await _repositori.tambahPemasok(pemasok);
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  Future<void> hapusPemasok(String id) async {
    try {
      await _repositori.hapusPemasok(id);
      await muatData();
    } catch (_) {
      _gagal = true;
      _beritahu();
    }
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
