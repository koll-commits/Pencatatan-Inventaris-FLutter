import 'package:flutter/foundation.dart' hide Category;
import '../data/repositori_inventaris.dart';
import '../model/category.dart';
import '../model/product.dart';
import '../model/stock_transaction.dart';
import '../model/supplier.dart';

class InventarisNotifier extends ChangeNotifier {
  final RepositoriInventaris _repositori;

  InventarisNotifier(this._repositori);

  static const String tipeMasuk = 'in';
  static const String tipeKeluar = 'out';

  bool _sedangMemuat = false;
  bool _sedangMenyimpan = false;
  bool _ditutup = false;

  /// Hanya untuk kegagalan memuat data awal. View (daftar_produk_screen)
  /// memakai `pesanGagal != null` sebagai penanda layar error + tombol
  /// tambah nonaktif, jadi galat aksi TIDAK boleh disimpan di sini.
  String? _pesanGagal;

  /// Galat dari aksi (simpan, ubah, hapus, mutasi stok, validasi).
  String? _pesanAksiGagal;
  String? _pesanSukses;

  int _idTerakhir = 0;

  String _filterKategoriId = '';

  List<Product> _produk = [];
  List<Category> _kategori = [];
  List<Supplier> _pemasok = [];
  List<StockTransaction> _transaksi = [];

  bool get sedangMemuat => _sedangMemuat;
  bool get sedangMenyimpan => _sedangMenyimpan;

  /// Pesan gagal memuat data (dipakai view sebagai status error layar).
  String? get pesanGagal => _pesanGagal;

  /// Pesan gagal dari aksi pengguna (tidak memengaruhi status layar).
  String? get pesanAksiGagal => _pesanAksiGagal;
  String? get pesanSukses => _pesanSukses;

  String get filterKategoriId => _filterKategoriId;

  List<Product> get produk => List.unmodifiable(_produk);
  List<Category> get kategori => List.unmodifiable(_kategori);
  List<Supplier> get pemasok => List.unmodifiable(_pemasok);
  List<StockTransaction> get transaksi => List.unmodifiable(_transaksi);

  List<Product> get produkTersaring {
    return _produk.where((p) {
      return _filterKategoriId.isEmpty || p.categoryId == _filterKategoriId;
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

  void ubahFilterKategori(String categoryId) {
    _filterKategoriId = categoryId;
    _beritahu();
  }

  // ---------------------------------------------------------------------
  // Helper internal
  // ---------------------------------------------------------------------

  /// notifyListeners yang aman setelah notifier di-dispose.
  void _beritahu() {
    if (!_ditutup) {
      notifyListeners();
    }
  }

  /// Menolak aksi baru kalau data belum siap atau sedang menyimpan.
  bool get _sibuk => _sedangMemuat || _sedangMenyimpan;

  void _mulaiAksi() {
    _sedangMenyimpan = true;
    _pesanAksiGagal = null;
    _pesanSukses = null;
    _beritahu();
  }

  void _selesaiAksi() {
    _sedangMenyimpan = false;
    _beritahu();
  }

  bool _tolak(String pesan) {
    _pesanAksiGagal = pesan;
    _pesanSukses = null;
    _beritahu();
    return false;
  }

  /// ID unik, naik terus, walau dibuat dalam milidetik yang sama.
  String _buatId() {
    final sekarang = DateTime.now().microsecondsSinceEpoch;
    _idTerakhir = sekarang > _idTerakhir ? sekarang : _idTerakhir + 1;
    return _idTerakhir.toString();
  }

  // ---------------------------------------------------------------------
  // 1. Muat Data Awal
  // ---------------------------------------------------------------------
  Future<void> muatData() async {
    if (_sedangMemuat) return;

    _sedangMemuat = true;
    _pesanGagal = null;
    _beritahu();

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
      _beritahu();
    }
  }

  // ---------------------------------------------------------------------
  // 2. CRUD Produk
  // ---------------------------------------------------------------------
  Future<bool> tambahProduk(Product baru) async {
    if (_sibuk) return false;

    final namaBersih = baru.name.trim();
    if (namaBersih.length < 3) {
      return _tolak('Nama barang minimal 3 karakter.');
    }

    _mulaiAksi();

    try {
      final itemValid = baru.copyWith(name: namaBersih);
      await _repositori.tambahProduk(itemValid);

      _produk = [..._produk, itemValid];
      _pesanSukses = 'Barang "$namaBersih" berhasil disimpan.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Barang gagal disimpan. Coba lagi.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  Future<bool> ubahProduk(Product diperbarui) async {
    if (_sibuk) return false;

    final indeks = _produk.indexWhere((p) => p.id == diperbarui.id);
    if (indeks == -1) {
      return _tolak('Barang tidak ditemukan.');
    }

    final namaBersih = diperbarui.name.trim();
    if (namaBersih.length < 3) {
      return _tolak('Nama barang minimal 3 karakter.');
    }

    _mulaiAksi();

    try {
      final itemValid = diperbarui.copyWith(name: namaBersih);
      await _repositori.ubahProduk(itemValid);

      final daftarBaru = List<Product>.from(_produk);
      daftarBaru[indeks] = itemValid;
      _produk = daftarBaru;
      _pesanSukses = 'Data barang berhasil diperbarui.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Perubahan gagal disimpan. Coba lagi.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  Future<bool> hapusProduk(String id) async {
    if (_sibuk) return false;

    _mulaiAksi();

    try {
      await _repositori.hapusProduk(id);

      _produk = _produk.where((p) => p.id != id).toList();
      _pesanSukses = 'Barang berhasil dihapus.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Barang gagal dihapus.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  // ---------------------------------------------------------------------
  // 3. Mutasi Stok (Barang Masuk / Keluar) + Rekam StockTransaction
  // ---------------------------------------------------------------------
  Future<bool> catatTransaksi({
    required String productId,
    required String tipe, // 'in' atau 'out'
    required int jumlah,
  }) async {
    if (_sibuk) return false;

    if (tipe != tipeMasuk && tipe != tipeKeluar) {
      return _tolak('Jenis mutasi tidak dikenal.');
    }
    if (jumlah <= 0) {
      return _tolak('Jumlah mutasi harus lebih dari 0.');
    }

    final indeks = _produk.indexWhere((p) => p.id == productId);
    if (indeks == -1) {
      return _tolak('Barang tidak ditemukan.');
    }

    final lama = _produk[indeks];
    final stokBaru = tipe == tipeMasuk ? lama.stock + jumlah : lama.stock - jumlah;
    if (stokBaru < 0) {
      return _tolak('Stok tidak mencukupi untuk barang keluar.');
    }

    _mulaiAksi();

    final produkTerbaru = lama.copyWith(stock: stokBaru);
    final mutasi = StockTransaction(
      id: _buatId(),
      productId: productId,
      type: tipe,
      quantity: jumlah,
      createdAt: DateTime.now(),
    );

    try {
      await _repositori.ubahProduk(produkTerbaru);

      try {
        await _repositori.tambahTransaksi(mutasi);
      } on Object {
        // Jaga konsistensi: kembalikan stok lama kalau riwayat gagal disimpan.
        try {
          await _repositori.ubahProduk(lama);
        } on Object {
          // Pemulihan gagal; data akan disinkronkan lagi saat muatData.
        }
        rethrow;
      }

      final daftarProdukBaru = List<Product>.from(_produk);
      daftarProdukBaru[indeks] = produkTerbaru;
      _produk = daftarProdukBaru;
      _transaksi = [mutasi, ..._transaksi];
      _pesanSukses = tipe == tipeMasuk
          ? 'Stok masuk (+$jumlah) tercatat.'
          : 'Stok keluar (-$jumlah) tercatat.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Mutasi stok gagal disimpan.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  // ---------------------------------------------------------------------
  // 4. Master Kategori & Pemasok
  // ---------------------------------------------------------------------
  Future<bool> tambahKategori(Category baru) async {
    if (_sibuk) return false;

    final namaBersih = baru.name.trim();
    if (namaBersih.isEmpty) {
      return _tolak('Nama kategori tidak boleh kosong.');
    }

    _mulaiAksi();

    try {
      final itemValid = baru.copyWith(name: namaBersih);
      await _repositori.tambahKategori(itemValid);
      _kategori = [..._kategori, itemValid];
      _pesanSukses = 'Kategori berhasil ditambahkan.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Gagal menambah kategori.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  Future<bool> hapusKategori(String id) async {
    if (_sibuk) return false;

    if (_produk.any((p) => p.categoryId == id)) {
      return _tolak('Kategori masih dipakai oleh produk aktif.');
    }

    _mulaiAksi();

    try {
      await _repositori.hapusKategori(id);
      _kategori = _kategori.where((c) => c.id != id).toList();
      _pesanSukses = 'Kategori berhasil dihapus.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Gagal menghapus kategori.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  Future<bool> tambahPemasok(Supplier baru) async {
    if (_sibuk) return false;

    final namaBersih = baru.name.trim();
    if (namaBersih.isEmpty) {
      return _tolak('Nama pemasok tidak boleh kosong.');
    }

    _mulaiAksi();

    try {
      final itemValid = baru.copyWith(name: namaBersih);
      await _repositori.tambahPemasok(itemValid);
      _pemasok = [..._pemasok, itemValid];
      _pesanSukses = 'Pemasok berhasil ditambahkan.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Gagal menambah pemasok.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  /// Model [Product] tidak punya supplierId, jadi tidak ada relasi yang perlu
  /// dicek sebelum pemasok dihapus.
  Future<bool> hapusPemasok(String id) async {
    if (_sibuk) return false;

    _mulaiAksi();

    try {
      await _repositori.hapusPemasok(id);
      _pemasok = _pemasok.where((s) => s.id != id).toList();
      _pesanSukses = 'Pemasok berhasil dihapus.';
      return true;
    } on Object {
      _pesanAksiGagal = 'Gagal menghapus pemasok.';
      return false;
    } finally {
      _selesaiAksi();
    }
  }

  @override
  void dispose() {
    _ditutup = true;
    super.dispose();
  }
}
