import '../model/category.dart';
import '../model/product.dart';
import '../model/stock_Transaction.dart';
import '../model/supplier.dart';

/// Kontrak Repository (ViewModel hanya bergantung pada interface ini).
abstract interface class RepositoriInventaris {
  // Produk
  Future<List<Product>> ambilSemuaProduk();
  Future<void> tambahProduk(Product produk);
  Future<void> ubahProduk(Product produk);
  Future<void> hapusProduk(String id);

  // Kategori
  Future<List<Category>> ambilSemuaKategori();
  Future<void> tambahKategori(Category kategori);
  Future<void> hapusKategori(String id);

  // Pemasok
  Future<List<Supplier>> ambilSemuaPemasok();
  Future<void> tambahPemasok(Supplier pemasok);
  Future<void> hapusPemasok(String id);

  // Transaksi Stok
  Future<List<StockTransaction>> ambilSemuaTransaksi();
  Future<void> tambahTransaksi(StockTransaction transaksi);
}
