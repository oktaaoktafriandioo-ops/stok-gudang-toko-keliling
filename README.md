# Stok Gudang Toko Keliling.Id

Aplikasi Android Flutter berdasarkan Proposal Proyek dan SRS Aplikasi Manajemen Stok Barang dan Gudang.

## Fitur versi awal
- Dashboard jumlah jenis barang, total stok, total barang masuk dan keluar.
- Data barang: tambah, lihat, ubah, hapus.
- Transaksi barang masuk dan barang keluar.
- Stok otomatis bertambah/berkurang.
- Validasi agar barang keluar tidak melebihi stok tersedia.
- Riwayat transaksi beserta tanggal dan keterangan.
- Penyimpanan lokal perangkat menggunakan SharedPreferences.
- Data contoh awal: Le Minerale, Aqua, Vit, Pucuk Harum, Cleo, Ultra, Pure Life, dan Nipis Madu.

## Menjalankan di komputer
1. Instal Flutter SDK dan Android Studio (Android SDK + emulator), atau siapkan HP Android dengan USB debugging.
2. Ekstrak folder proyek.
3. Buka folder `stok_gudang_toko_keliling` di VS Code.
4. Jalankan terminal pada folder tersebut:

```bash
flutter pub get
flutter run
```

## Membuat APK
Jalankan:

```bash
flutter build apk --release
```

APK akan dibuat di `build/app/outputs/flutter-apk/app-release.apk`.

## Catatan
Versi ini merupakan prototipe MVP untuk demonstrasi dan pengujian awal. Data tersimpan lokal pada satu perangkat, belum tersinkron ke cloud atau dipakai bersama banyak pengguna. Login/otorisasi, sinkronisasi basis data, dan konfirmasi alur bisnis perlu ditambahkan setelah validasi kebutuhan dengan mitra, sesuai dokumen SRS.
