# AI Usage Log – Kelompok [Isi Nomor/Nama Kelompok]

## [Nama Anggota 1] – Peran View
| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | 15-12 | Gemini (Antigravity) | Jelaskan alur kerja dan alur pemakaian aplikasi inventaris | Ya (Referensi) | Digunakan untuk memahami alur View → ViewModel → Repository → Service sebelum modifikasi kode. |
| 2 | 15-12 | Gemini (Antigravity) | Cek dan perbaiki error sinkronisasi View dengan InventarisNotifier (`catatTransaksi`, `pesanGagal`, import huruf kecil) | Sebagian | Memperbaiki pemanggilan `catatTransaksi` di `transaksi_screen.dart` dan menyesuaikan `pesanGagal != null` serta import model huruf kecil di seluruh file. |
| 3 | 15-2  | Gemini (Antigravity) | 


## [Nama Anggota 2] – Peran ViewModel
| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | ... | ... | ... | ... | ... |

## [Nama Anggota 3] – Peran Model & Data
| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | ... | ... | ... | ... | ... |

## Refleksi singkat
- **Bagian yang paling banyak dibantu AI**: Menelusuri ketidakcocokan tipe/parameter antar lapisan MVVM lewat `flutter analyze`, menyusun layout responsif (`KisiKartu` & `KartuProduk`), serta memisahkan form produk ke layar terpisah (`FormProdukLayar`).
- **Kesalahan AI yang saya temukan dan perbaiki**: arsitektur nya belum MVVM jadi saya melakukan perubahan agar sesuai MVVM
- **Hal yang saya pelajari**: Cara kerja pemisahan tanggung jawab pada arsitektur MVVM (`View` tidak mengakses storage langsung), penggunaan `LayoutBuilder` + `Wrap` untuk tampilan responsif 1–2 kolom, serta navigasi `Navigator.push`/`pop` dengan pemeriksaan `mounted`.
