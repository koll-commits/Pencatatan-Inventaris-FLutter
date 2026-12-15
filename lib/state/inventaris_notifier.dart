import 'package:flutter/foundation.dart' hide Category;
import '../data/repositori_inventaris.dart';
import '../model/category.dart';
import '../model/product.dart';
import '../model/stock_transaction.dart';
import '../model/supplier.dart';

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

  Future<void> muatData() async {
    _memuat = true;
    _gagal = false;
    notifyListeners();

    try {
      _produk = await _repositori.ambilProduk();
      _kategori = await _repositori.ambilKategori();
      _pemasok = await _repositori.ambilPemasok();
      _transaksi = await _repositori.ambilTransaksi();
    } catch (_) {
      _gagal = true;
    } finally {
      _memuat = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}