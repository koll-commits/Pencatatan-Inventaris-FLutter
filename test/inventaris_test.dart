import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris/data/repositori_inventaris.dart';
import 'package:inventaris/model/category.dart';
import 'package:inventaris/model/product.dart';
import 'package:inventaris/model/stock_transaction.dart';
import 'package:inventaris/model/supplier.dart';
import 'package:inventaris/state/inventaris_notifier.dart';



class _FakeRepositori implements RepositoriInventaris {
  final List<Product> dataProduk = [];
  final List<Category> dataKategori = [];
  final List<Supplier> dataPemasok = [];
  final List<StockTransaction> dataTransaksi = [];
  final Set<String> gagal = {};

  void _cek(String nama) {
    if (gagal.contains(nama)) throw Exception('Simulasi gagal: $nama');
  }

  @override
  Future<List<Product>> ambilSemuaProduk() async {
    _cek('ambilSemuaProduk');
    return List.of(dataProduk);
  }

  @override
  Future<void> tambahProduk(Product produk) async {
    _cek('tambahProduk');
    dataProduk.add(produk);
  }

  @override
  Future<void> ubahProduk(Product produk) async {
    _cek('ubahProduk');
    final i = dataProduk.indexWhere((p) => p.id == produk.id);
    if (i == -1) throw StateError('Produk tidak ditemukan');
    dataProduk[i] = produk;
  }

  @override
  Future<void> hapusProduk(String id) async {
    _cek('hapusProduk');
    dataProduk.removeWhere((p) => p.id == id);
  }

  @override
  Future<List<Category>> ambilSemuaKategori() async => List.of(dataKategori);

  @override
  Future<void> tambahKategori(Category kategori) async =>
      dataKategori.add(kategori);

  @override
  Future<void> hapusKategori(String id) async =>
      dataKategori.removeWhere((c) => c.id == id);

  @override
  Future<List<Supplier>> ambilSemuaPemasok() async => List.of(dataPemasok);

  @override
  Future<void> tambahPemasok(Supplier pemasok) async =>
      dataPemasok.add(pemasok);

  @override
  Future<void> hapusPemasok(String id) async =>
      dataPemasok.removeWhere((s) => s.id == id);

  @override
  Future<List<StockTransaction>> ambilSemuaTransaksi() async =>
      List.of(dataTransaksi);

  @override
  Future<void> tambahTransaksi(StockTransaction transaksi) async {
    _cek('tambahTransaksi');
    dataTransaksi.insert(0, transaksi);
  }
}

Product _produk({
  String id = 'p1',
  String name = 'Keyboard Mekanik',
  String categoryId = 'k1',
  int stock = 10,
}) =>
    Product(id: id, name: name, categoryId: categoryId, stock: stock);

void main() {
  late _FakeRepositori repositori;
  late InventarisNotifier notifier;

  setUp(() {
    repositori = _FakeRepositori();
    notifier = InventarisNotifier(repositori);
  });

  tearDown(() => notifier.dispose());

  /// Mengisi repositori lalu memuatnya ke notifier.
  Future<void> siapkan({
    List<Product> produk = const [],
    List<Category> kategori = const [],
    List<Supplier> pemasok = const [],
  }) async {
    repositori.dataProduk.addAll(produk);
    repositori.dataKategori.addAll(kategori);
    repositori.dataPemasok.addAll(pemasok);
    await notifier.muatData();
  }

  group('muatData', () {
    test('berhasil mengisi data dan mematikan loading', () async {
      await siapkan(
        produk: [_produk()],
        kategori: [const Category(id: 'k1', name: 'Elektronik')],
      );

      expect(notifier.produk, hasLength(1));
      expect(notifier.kategori, hasLength(1));
      expect(notifier.sedangMemuat, isFalse);
      expect(notifier.pesanGagal, isNull);
    });

    test('gagal mengisi pesanGagal', () async {
      repositori.gagal.add('ambilSemuaProduk');

      await notifier.muatData();

      expect(notifier.pesanGagal, isNotNull);
      expect(notifier.sedangMemuat, isFalse);
    });
  });

  group('CRUD produk', () {
    test('tambahProduk menyimpan dan memangkas nama', () async {
      final hasil =
          await notifier.tambahProduk(_produk(name: '  Mouse Wireless  '));

      expect(hasil, isTrue);
      expect(notifier.produk.single.name, 'Mouse Wireless');
      expect(repositori.dataProduk.single.name, 'Mouse Wireless');
      expect(notifier.pesanSukses, isNotNull);
    });

    test('tambahProduk menolak nama kurang dari 3 karakter', () async {
      final hasil = await notifier.tambahProduk(_produk(name: ' ab '));

      expect(hasil, isFalse);
      expect(notifier.pesanAksiGagal, 'Nama barang minimal 3 karakter.');
      expect(notifier.pesanGagal, isNull);
      expect(notifier.produk, isEmpty);
      expect(repositori.dataProduk, isEmpty);
    });

    test('tambahProduk gagal: state tidak berubah', () async {
      repositori.gagal.add('tambahProduk');

      final hasil = await notifier.tambahProduk(_produk());

      expect(hasil, isFalse);
      expect(notifier.produk, isEmpty);
      expect(notifier.pesanAksiGagal, isNotNull);
      expect(notifier.pesanGagal, isNull);
      expect(notifier.sedangMenyimpan, isFalse);
    });

    test('ubahProduk memperbarui data', () async {
      await siapkan(produk: [_produk(name: 'Keyboard')]);

      final hasil =
          await notifier.ubahProduk(_produk(name: 'Keyboard Gaming', stock: 20));

      expect(hasil, isTrue);
      expect(notifier.produk.single.name, 'Keyboard Gaming');
      expect(notifier.produk.single.stock, 20);
      expect(repositori.dataProduk.single.stock, 20);
    });

    test('hapusProduk menghapus dari state dan repositori', () async {
      await siapkan(produk: [_produk(id: 'p1'), _produk(id: 'p2')]);

      final hasil = await notifier.hapusProduk('p1');

      expect(hasil, isTrue);
      expect(notifier.produk.map((p) => p.id), ['p2']);
      expect(repositori.dataProduk.map((p) => p.id), ['p2']);
    });
  });

  group('catatTransaksi', () {
    test('stok masuk menambah stok dan merekam transaksi', () async {
      await siapkan(produk: [_produk(stock: 5)]);

      final hasil = await notifier.catatTransaksi(
        productId: 'p1',
        tipe: 'in',
        jumlah: 3,
      );

      expect(hasil, isTrue);
      expect(notifier.produk.single.stock, 8);
      expect(repositori.dataProduk.single.stock, 8);
      expect(notifier.transaksi.single.type, 'in');
      expect(notifier.transaksi.single.quantity, 3);
      expect(repositori.dataTransaksi, hasLength(1));
    });

    test('stok keluar mengurangi stok', () async {
      await siapkan(produk: [_produk(stock: 5)]);

      final hasil = await notifier.catatTransaksi(
        productId: 'p1',
        tipe: 'out',
        jumlah: 5,
      );

      expect(hasil, isTrue);
      expect(notifier.produk.single.stock, 0);
    });

    test('stok keluar melebihi stok ditolak', () async {
      await siapkan(produk: [_produk(stock: 5)]);

      final hasil = await notifier.catatTransaksi(
        productId: 'p1',
        tipe: 'out',
        jumlah: 6,
      );

      expect(hasil, isFalse);
      expect(notifier.produk.single.stock, 5);
      expect(notifier.transaksi, isEmpty);
      expect(
        notifier.pesanAksiGagal,
        'Stok tidak mencukupi untuk barang keluar.',
      );
    });

    test('jumlah 0 ditolak', () async {
      await siapkan(produk: [_produk(stock: 5)]);

      final hasil = await notifier.catatTransaksi(
        productId: 'p1',
        tipe: 'in',
        jumlah: 0,
      );

      expect(hasil, isFalse);
      expect(notifier.pesanAksiGagal, 'Jumlah mutasi harus lebih dari 0.');
    });

    test('rollback stok jika tambahTransaksi gagal', () async {
      await siapkan(produk: [_produk(stock: 5)]);
      repositori.gagal.add('tambahTransaksi');

      final hasil = await notifier.catatTransaksi(
        productId: 'p1',
        tipe: 'out',
        jumlah: 2,
      );

      expect(hasil, isFalse);
      expect(notifier.produk.single.stock, 5);
      expect(notifier.transaksi, isEmpty);
      expect(repositori.dataProduk.single.stock, 5);
      expect(repositori.dataTransaksi, isEmpty);
      expect(notifier.pesanAksiGagal, 'Mutasi stok gagal disimpan.');
    });
  });

  group('kategori dan pemasok', () {
    test('hapusKategori ditolak jika masih dipakai produk', () async {
      await siapkan(
        produk: [_produk(categoryId: 'k1')],
        kategori: [const Category(id: 'k1', name: 'Elektronik')],
      );

      final hasil = await notifier.hapusKategori('k1');

      expect(hasil, isFalse);
      expect(
        notifier.pesanAksiGagal,
        'Kategori masih dipakai oleh produk aktif.',
      );
      expect(notifier.kategori, hasLength(1));
    });

    test('hapusKategori berhasil jika tidak dipakai', () async {
      await siapkan(kategori: [const Category(id: 'k1', name: 'Elektronik')]);

      final hasil = await notifier.hapusKategori('k1');

      expect(hasil, isTrue);
      expect(notifier.kategori, isEmpty);
    });

    test('tambahPemasok menolak nama kosong', () async {
      final hasil =
          await notifier.tambahPemasok(const Supplier(id: 's1', name: ' '));

      expect(hasil, isFalse);
      expect(notifier.pemasok, isEmpty);
    });

    test('hapusPemasok menghapus pemasok', () async {
      await siapkan(pemasok: [const Supplier(id: 's1', name: 'PT Jaya')]);

      final hasil = await notifier.hapusPemasok('s1');

      expect(hasil, isTrue);
      expect(notifier.pemasok, isEmpty);
    });
  });
}
