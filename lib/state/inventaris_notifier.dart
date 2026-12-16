import 'package:flutter/foundation.dart' hide Category;
import '../data/repositori_inventaris.dart';
import '../model/category.dart';
import '../model/product.dart';
import '../model/stock_transaction.dart';
import '../model/supplier.dart';

class InventarisNotifier extends ChangeNotifier {
  final RepositoriInventaris _repositori;

  InventarisNotifier(this._repositori);

  bool _sedangMemuat = false;
  bool _sedangMenyimpan = false;
  bool _ditutup = false;

  String? _pesanGagal;
  String? _pesanSukses;

  String _kataKunci = '';
  String _filterKategoriId = '';

  List<Product> _produk = [];
  List<Category> _kategori = [];
  List<Supplier> _pemasok = [];
  List<StockTransaction> _transaksi = [];

  bool get sedangMemuat => _sedangMemuat;
  bool get sedangMenyimpan => _sedangMenyimpan;
  String? get pesanGagal => _pesanGagal;
  String? get pesanSukses => _pesanSukses;

  String get filterKategoriId => _filterKategoriId;

  List<Product> get produkTersaring {
    return _produk.where((p) {
      final cocokKategori =
          _filterKategoriId.isEmpty || p.categoryId == _filterKategoriId;
      final kueri = _kataKunci.toLowerCase();
      final cocokTeks = kueri.isEmpty ||
          p.name.toLowerCase().contains(kueri) ||
          p.sku.toLowerCase().contains(kueri);
      return cocokKategori && cocokTeks;
    }).toList();
  }

  String namaKategori(String categoryId) {
    final cocok = _kategori.where((c) => c.id == categoryId);
    return cocok.isEmpty ? 'Tanpa Kategori' : cocok.first.name;
  }

  String namaPemasok(String supplierId) {
    final cocok = _pemasok.where((s) => s.id == supplierId);
    return cocok.isEmpty ? 'Tanpa Pemasok' : cocok.first.name;
  }

  String namaProduk(String productId) {
    final cocok = _produk.where((p) => p.id == productId);
    return cocok.isEmpty ? 'Produk Dihapus' : cocok.first.name;
  }

  void ubahPencarian(String nilai) {
    _kataKunci = nilai;
    notifyListeners();
  }

  void ubahFilterKategori(String categoryId) {
    _filterKategoriId = categoryId;
    notifyListeners();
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
  // 3. Mutasi Stok (Barang Masuk / Keluar) + Rekam StockTransaction
  Future<bool> catatMutasiStok({
    required String productId,
    required String tipe, // 'in' atau 'out'
    required int jumlah,
    String catatan = '',
  }) async {
    if (_sedangMenyimpan) return false;

    final indeks = _produk.indexWhere((p) => p.id == productId);
    if (indeks == -1 || jumlah <= 0) {
      _pesanGagal = 'Jumlah mutasi harus lebih dari 0.';
      notifyListeners();
      return false;
    }

    final lama = _produk[indeks];
    final stokBaru = tipe == 'in' ? lama.stock + jumlah : lama.stock - jumlah;
    if (stokBaru < 0) {
      _pesanGagal = 'Stok tidak mencukupi untuk barang keluar.';
      notifyListeners();
      return false;
    }

    _sedangMenyimpan = true;
    _pesanGagal = null;
    _pesanSukses = null;
    notifyListeners();

    try {
      final produkBaru = List<Product>.from(_produk);
      produkBaru[indeks] = lama.copyWith(
        stock: stokBaru,
        updatedAt: DateTime.now(),
      );

      final mutasi = StockTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: productId,
        type: tipe,
        quantity: jumlah,
        note: catatan.trim(),
        createdAt: DateTime.now(),
      );
      final transaksiBaru = [mutasi, ..._transaksi];

      await _repositori.simpanProduk(produkBaru);
      await _repositori.simpanTransaksi(transaksiBaru);

      _produk = produkBaru;
      _transaksi = transaksiBaru;
      _pesanSukses = tipe == 'in'
          ? 'Stok masuk (+$jumlah) tercatat.'
          : 'Stok keluar (-$jumlah) tercatat.';
      return true;
    } on Object {
      _pesanGagal = 'Mutasi stok gagal disimpan.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  // 4. Master Kategori & Pemasok
  Future<bool> tambahKategori(Category baru) async {
    if (_sedangMenyimpan || baru.name.trim().isEmpty) return false;

    _sedangMenyimpan = true;
    _pesanGagal = null;
    notifyListeners();

    try {
      final daftarBaru = [..._kategori, baru.copyWith(name: baru.name.trim())];
      await _repositori.simpanKategori(daftarBaru);
      _kategori = daftarBaru;
      _pesanSukses = 'Kategori berhasil ditambahkan.';
      return true;
    } on Object {
      _pesanGagal = 'Gagal menambah kategori.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  Future<bool> hapusKategori(String id) async {
    if (_produk.any((p) => p.categoryId == id)) {
      _pesanGagal = 'Kategori masih dipakai oleh produk aktif.';
      notifyListeners();
      return false;
    }

    try {
      final daftarBaru = _kategori.where((c) => c.id != id).toList();
      await _repositori.simpanKategori(daftarBaru);
      _kategori = daftarBaru;
      notifyListeners();
      return true;
    } on Object {
      _pesanGagal = 'Gagal menghapus kategori.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> tambahPemasok(Supplier baru) async {
    if (_sedangMenyimpan || baru.name.trim().isEmpty) return false;

    _sedangMenyimpan = true;
    _pesanGagal = null;
    notifyListeners();

    try {
      final daftarBaru = [..._pemasok, baru.copyWith(name: baru.name.trim())];
      await _repositori.simpanPemasok(daftarBaru);
      _pemasok = daftarBaru;
      _pesanSukses = 'Pemasok berhasil ditambahkan.';
      return true;
    } on Object {
      _pesanGagal = 'Gagal menambah pemasok.';
      return false;
    } finally {
      _sedangMenyimpan = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  Future<bool> hapusPemasok(String id) async {
    if (_produk.any((p) => p.supplierId == id)) {
      _pesanGagal = 'Pemasok masih dipakai oleh produk aktif.';
      notifyListeners();
      return false;
    }

    try {
      final daftarBaru = _pemasok.where((s) => s.id != id).toList();
      await _repositori.simpanPemasok(daftarBaru);
      _pemasok = daftarBaru;
      notifyListeners();
      return true;
    } on Object {
      _pesanGagal = 'Gagal menghapus pemasok.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
