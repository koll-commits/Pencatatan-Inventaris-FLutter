import '../model/Category.dart';
import '../model/Product.dart';
import '../model/Supplier.dart';
import '../model/stock_transaction.dart';
import 'repositori_inventaris.dart';
import 'service_inventaris.dart';

/// Implementasi [RepositoriInventaris] yang menyimpan data secara persisten
/// menggunakan [ServiceInventaris] (SharedPreferences JSON).
class RepositoriLokal implements RepositoriInventaris {
  const RepositoriLokal(this._service);

  final ServiceInventaris _service;

  static const String _kunciProduk = 'inventaris_produk_v1';
  static const String _kunciKategori = 'inventaris_kategori_v1';
  static const String _kunciPemasok = 'inventaris_pemasok_v1';
  static const String _kunciTransaksi = 'inventaris_transaksi_v1';

  @override
  Future<List<Product>> ambilSemuaProduk() async {
    final raw = await _service.bacaDaftar(_kunciProduk);
    return raw.map(Product.fromJson).toList();
  }

  @override
  Future<void> tambahProduk(Product produk) async {
    final daftar = await ambilSemuaProduk();
    daftar.add(produk);
    await _service.tulisDaftar(
      _kunciProduk,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> ubahProduk(Product produk) async {
    final daftar = await ambilSemuaProduk();
    final idx = daftar.indexWhere((e) => e.id == produk.id);
    if (idx != -1) {
      daftar[idx] = produk;
      await _service.tulisDaftar(
        _kunciProduk,
        daftar.map((e) => e.toJson()).toList(),
      );
    }
  }

  @override
  Future<void> hapusProduk(String id) async {
    final daftar = await ambilSemuaProduk();
    daftar.removeWhere((e) => e.id == id);
    await _service.tulisDaftar(
      _kunciProduk,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<List<Category>> ambilSemuaKategori() async {
    final raw = await _service.bacaDaftar(_kunciKategori);
    if (raw.isEmpty) {
      return const [
        Category(id: 'c1', name: 'Sembako'),
        Category(id: 'c2', name: 'Minuman'),
        Category(id: 'c3', name: 'ATK'),
      ];
    }
    return raw.map(Category.fromJson).toList();
  }

  @override
  Future<void> tambahKategori(Category kategori) async {
    final daftar = List<Category>.from(await ambilSemuaKategori());
    daftar.add(kategori);
    await _service.tulisDaftar(
      _kunciKategori,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> hapusKategori(String id) async {
    final daftar = List<Category>.from(await ambilSemuaKategori());
    daftar.removeWhere((e) => e.id == id);
    await _service.tulisDaftar(
      _kunciKategori,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<List<Supplier>> ambilSemuaPemasok() async {
    final raw = await _service.bacaDaftar(_kunciPemasok);
    return raw.map(Supplier.fromJson).toList();
  }

  @override
  Future<void> tambahPemasok(Supplier pemasok) async {
    final daftar = await ambilSemuaPemasok();
    daftar.add(pemasok);
    await _service.tulisDaftar(
      _kunciPemasok,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> hapusPemasok(String id) async {
    final daftar = await ambilSemuaPemasok();
    daftar.removeWhere((e) => e.id == id);
    await _service.tulisDaftar(
      _kunciPemasok,
      daftar.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<List<StockTransaction>> ambilSemuaTransaksi() async {
    final raw = await _service.bacaDaftar(_kunciTransaksi);
    return raw.map(StockTransaction.fromJson).toList();
  }

  @override
  Future<void> tambahTransaksi(StockTransaction transaksi) async {
    final daftar = await ambilSemuaTransaksi();
    daftar.insert(0, transaksi);
    await _service.tulisDaftar(
      _kunciTransaksi,
      daftar.map((e) => e.toJson()).toList(),
    );
  }
}
