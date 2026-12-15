import 'package:flutter/foundation.dart' hide Category;
import '../data/repositori_inventaris.dart';
import '../model/category.dart';
import '../model/product.dart';
import '../model/stockTransaction.dart';
import '../model/supplier.dart';

class InventarisNotifier extends ChangeNotifier {
  final RepositoriInventaris _repositori;

  InventarisNotifier(this._repositori);

  bool _sedangMemuat = false;
  bool _sedangMenyimpan = false;
  bool _ditutup = false;

  String? _pesanGagal;
  String? _pesanSukses;

  List<Product> _produk = [];
  List<Category> _kategori = [];
  List<Supplier> _pemasok = [];
  List<StockTransaction> _transaksi = [];

  bool get sedangMemuat => _sedangMemuat;
  bool get sedangMenyimpan => _sedangMenyimpan;
  String? get pesanGagal => _pesanGagal;
  String? get pesanSukses => _pesanSukses;

  List<Product> get produk => List.unmodifiable(_produk);
  List<Category> get kategori => List.unmodifiable(_kategori);
  List<Supplier> get pemasok => List.unmodifiable(_pemasok);
  List<StockTransaction> get transaksi => List.unmodifiable(_transaksi);

  void bersihkanPesan() {
    _pesanGagal = null;
    _pesanSukses = null;
    notifyListeners();
  }

  Future<void> muatData() async {
    _sedangMemuat = true;
    _pesanGagal = null;
    notifyListeners();

    try {
      _produk = await _repositori.ambilProduk();
      _kategori = await _repositori.ambilKategori();
      _pemasok = await _repositori.ambilPemasok();
      _transaksi = await _repositori.ambilTransaksi();
    } on Object {
      _pesanGagal = 'Data inventaris gagal dimuat. Coba lagi.';
    } finally {
      _sedangMemuat = false;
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

  // CRUD Produk
  Future<bool> tambahProduk(Product baru) async {
    if (_sedangMenyimpan) return false;

    final namaBersih = baru.name.trim();
    if (namaBersih.length < 3) {
      _pesanGagal = 'Nama barang minimal 3 karakter.';
      _pesanSukses = null;
      notifyListeners();
      return false;
    }

    _sedangMenyimpan = true;
    _pesanGagal = null;
    _pesanSukses = null;
    notifyListeners();

    try {
      final itemValid = baru.copyWith(name: namaBersih);
      final daftarBaru = [..._produk, itemValid];
      await _repositori.simpanProduk(daftarBaru);

      _produk = daftarBaru;
      _pesanSukses = 'Barang "$namaBersih" berhasil disimpan.';
      return true;
    } on Object {
      _pesanGagal = 'Barang gagal disimpan. Coba lagi.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  Future<bool> ubahProduk(Product diperbarui) async {
    if (_sedangMenyimpan) return false;

    final indeks = _produk.indexWhere((p) => p.id == diperbarui.id);
    if (indeks == -1) return false;

    _sedangMenyimpan = true;
    _pesanGagal = null;
    _pesanSukses = null;
    notifyListeners();

    try {
      final daftarBaru = List<Product>.from(_produk);
      daftarBaru[indeks] = diperbarui;
      await _repositori.simpanProduk(daftarBaru);

      _produk = daftarBaru;
      _pesanSukses = 'Data barang berhasil diperbarui.';
      return true;
    } on Object {
      _pesanGagal = 'Perubahan gagal disimpan. Coba lagi.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  Future<bool> hapusProduk(String id) async {
    if (_sedangMenyimpan) return false;

    _sedangMenyimpan = true;
    _pesanGagal = null;
    notifyListeners();

    try {
      final daftarBaru = _produk.where((p) => p.id != id).toList();
      await _repositori.simpanProduk(daftarBaru);

      _produk = daftarBaru;
      _pesanSukses = 'Barang berhasil dihapus.';
      return true;
    } on Object {
      _pesanGagal = 'Barang gagal dihapus.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
 
  }
}