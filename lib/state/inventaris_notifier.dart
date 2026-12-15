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

  List<Product> get produk => List.unmodifiable(_produk);
  List<Category> get kategori => List.unmodifiable(_kategori);
  List<Supplier> get pemasok => List.unmodifiable(_pemasok);
  List<StockTransaction> get transaksi => List.unmodifiable(_transaksi);

  List<Product> get produkTersaring {
    return _produk.where((p) {
      final cocokKategori =
          _filterKategoriId.isEmpty || p.categoryId == _filterKategoriId;
      final kueri = _kataKunci.toLowerCase();
      final cocokTeks =
          kueri.isEmpty || p.name.toLowerCase().contains(kueri);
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

  // 1. Muat Data Awal
  Future<void> muatData() async {
    if (_sedangMemuat) return;

    _sedangMemuat = true;
    _pesanGagal = null;
    notifyListeners();

    try {
      final hasilProduk = await _repositori.ambilSemuaProduk();
      final hasilKategori = await _repositori.ambilSemuaKategori();
      final hasilPemasok = await _repositori.ambilSemuaPemasok();
      final hasilTransaksi = await _repositori.ambilSemuaTransaksi();

      _produk = hasilProduk;
      _kategori = hasilKategori;
      _pemasok = hasilPemasok;
      _transaksi = hasilTransaksi;
    } on Object {
      _pesanGagal = 'Gagal memuat data inventaris.';
    } finally {
      _sedangMemuat = false;
      if (!_ditutup) {
        notifyListeners();
      }
    }
  }

  // 2. CRUD Produk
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
      await _repositori.tambahProduk(itemValid);

      _produk = [..._produk, itemValid];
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
      await _repositori.ubahProduk(diperbarui);

      final daftarBaru = List<Product>.from(_produk);
      daftarBaru[indeks] = diperbarui;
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
    _pesanSukses = null;
    notifyListeners();

    try {
      await _repositori.hapusProduk(id);

      _produk = _produk.where((p) => p.id != id).toList();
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
  Future<bool> catatTransaksi({
    required String productId,
    required String tipe, // 'in' atau 'out'
    required int jumlah,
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
      final produkTerbaru = lama.copyWith(stock: stokBaru);
      final mutasi = StockTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: productId,
        type: tipe,
        quantity: jumlah,
        createdAt: DateTime.now(),
      );

      await _repositori.ubahProduk(produkTerbaru);
      await _repositori.tambahTransaksi(mutasi);

      final daftarProdukBaru = List<Product>.from(_produk);
      daftarProdukBaru[indeks] = produkTerbaru;
      _produk = daftarProdukBaru;
      _transaksi = [mutasi, ..._transaksi];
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
    _pesanSukses = null;
    notifyListeners();

    try {
      final itemValid = baru.copyWith(name: baru.name.trim());
      await _repositori.tambahKategori(itemValid);
      _kategori = [..._kategori, itemValid];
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
      await _repositori.hapusKategori(id);
      _kategori = _kategori.where((c) => c.id != id).toList();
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
    _pesanSukses = null;
    notifyListeners();

    try {
      final itemValid = baru.copyWith(name: baru.name.trim());
      await _repositori.tambahPemasok(itemValid);
      _pemasok = [..._pemasok, itemValid];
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
    try {
      await _repositori.hapusPemasok(id);
      _pemasok = _pemasok.where((s) => s.id != id).toList();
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