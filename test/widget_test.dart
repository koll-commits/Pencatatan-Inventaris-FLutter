import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris/data/repositori_inventaris.dart';
import 'package:inventaris/model/Category.dart';
import 'package:inventaris/model/Product.dart';
import 'package:inventaris/model/Supplier.dart';
import 'package:inventaris/model/stock_transaction.dart';
import 'package:inventaris/state/inventaris_notifier.dart';
import 'package:inventaris/view/daftar_produk_screen.dart';
import 'package:inventaris/view/home.dart';

class _RepositoriPalsu implements RepositoriInventaris {
  _RepositoriPalsu({this.gagal = false});

  bool gagal;

  @override
  Future<List<Product>> ambilSemuaProduk() async {
    if (gagal) throw Exception('Gagal memuat');
    return const [
      Product(id: 'p1', name: 'Beras 5kg', categoryId: 'c1', stock: 10),
    ];
  }

  @override
  Future<List<Category>> ambilSemuaKategori() async =>
      const [Category(id: 'c1', name: 'Sembako')];

  @override
  Future<List<Supplier>> ambilSemuaPemasok() async =>
      const [Supplier(id: 's1', name: 'PT Sumber Pangan')];

  @override
  Future<List<StockTransaction>> ambilSemuaTransaksi() async => [
        StockTransaction(
          id: 't1',
          productId: 'p1',
          type: 'in',
          quantity: 5,
          createdAt: DateTime(2026, 12, 15),
        ),
      ];

  @override
  Future<void> tambahProduk(Product produk) async {}
  @override
  Future<void> ubahProduk(Product produk) async {}
  @override
  Future<void> hapusProduk(String id) async {}
  @override
  Future<void> tambahKategori(Category kategori) async {}
  @override
  Future<void> hapusKategori(String id) async {}
  @override
  Future<void> tambahPemasok(Supplier pemasok) async {}
  @override
  Future<void> hapusPemasok(String id) async {}
  @override
  Future<void> tambahTransaksi(StockTransaction transaksi) async {}
}

void main() {
  // Melindungi: produk yang dimuat oleh notifier tampil bersama kategorinya di layar.
  testWidgets('TC-01 DaftarProdukLayar menampilkan data produk',
      (WidgetTester tester) async {
    // Arrange
    final notifier = InventarisNotifier(_RepositoriPalsu());
    await notifier.muatData();

    // Act
    await tester.pumpWidget(
      MaterialApp(home: DaftarProdukLayar(notifier: notifier)),
    );

    // Assert
    expect(find.text('Beras 5kg'), findsOneWidget);
    expect(find.text('Sembako • Stok: 10'), findsOneWidget);
    notifier.dispose();
  });

  // Melindungi: saat notifier gagal memuat, tombol Coba lagi tampil dan memulihkan data.
  testWidgets('TC-02 DaftarProdukLayar menampilkan Coba lagi saat gagal',
      (WidgetTester tester) async {
    // Arrange
    final repo = _RepositoriPalsu(gagal: true);
    final notifier = InventarisNotifier(repo);
    await notifier.muatData();

    await tester.pumpWidget(
      MaterialApp(home: DaftarProdukLayar(notifier: notifier)),
    );
    expect(find.text('Data tidak dapat dimuat.'), findsOneWidget);

    // Act
    repo.gagal = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Beras 5kg'), findsOneWidget);
    notifier.dispose();
  });

  // Melindungi: navigasi tab HomeView menampilkan data Transaksi dan Supplier.
  testWidgets('TC-03 HomeView berpindah tab ke Transaksi dan Supplier',
      (WidgetTester tester) async {
    // Arrange
    final notifier = InventarisNotifier(_RepositoriPalsu());
    await notifier.muatData();

    await tester.pumpWidget(
      MaterialApp(home: HomeView(notifier: notifier)),
    );

    // Act & Assert — Tab Transaksi
    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('+5'), findsOneWidget);

    // Act & Assert — Tab Supplier
    await tester.tap(find.text('Supplier'));
    await tester.pumpAndSettle();
    expect(find.text('PT Sumber Pangan'), findsOneWidget);
    notifier.dispose();
  });
}
