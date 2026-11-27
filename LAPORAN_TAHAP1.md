# Laporan Tahap 1 — IntelFresh

## File dibuat

- Konfigurasi: `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `.env.example`.
- Panduan setup: `README.md`.
- Backend: `supabase/schema.sql`.
- App: `lib/main.dart`, `lib/app.dart`.
- Fondasi bersama: `lib/core/providers/app_providers.dart`, `lib/core/theme/app_theme.dart`.
- Auth: `lib/features/auth/auth_repository.dart`, `lib/features/auth/login_page.dart`, `lib/features/auth/profile.dart`.
- Produk: `lib/features/produk/customer_shell.dart`, `lib/features/produk/customer_store_page.dart`, `lib/features/produk/product.dart`, `lib/features/produk/product_repository.dart`.
- Keranjang: `lib/features/keranjang/cart_controller.dart`, `lib/features/keranjang/cart_page.dart`.
- Pesanan: `lib/features/pesanan/customer_orders_page.dart`, `lib/features/pesanan/orders_repository.dart`, `lib/features/pesanan/receipt_pdf.dart`.
- Admin: `lib/features/admin/admin_page.dart`, `lib/features/admin/admin_repository.dart`.

## Keputusan teknis

- Proyek dipisahkan di `E:\IntelFresh`, tidak diletakkan di folder kerja film atau repositori pustaka.
- ID kategori dan produk memakai `bigint` identity; profil dan user memakai UUID Auth. Kode order memakai sequence mulai dari `ORD1029`, melanjutkan contoh kode terakhir di prototipe (`ORD1028`).
- Role pelanggan dibuat otomatis saat signup dan hanya admin yang dapat mengubah role. Akun admin pertama dipromosikan manual melalui SQL Editor.
- `create_order` menerima ID produk dan kuantitas saja, mengunci produk berdasarkan urutan ID, memvalidasi stok/harga di server, lalu menyimpan order/items dan mengurangi stok dalam satu transaksi. Total tidak dipercaya dari klien.
- Status pesanan disimpan dalam bahasa Indonesia huruf kecil (`baru`, `disiapkan`, `diantar`, `selesai`) dan trigger menolak lompatan status.
- Keranjang sementara disimpan dalam state perangkat karena prototipe tidak memiliki entitas keranjang di backend. Checkout tetap atomik dan stok diputuskan server.
- Tema mengikuti preferensi terang/gelap sistem. Metode bayar hanya COD sesuai ruang lingkup; tidak ada pembayaran online atau notifikasi push.
- SQL menyiapkan bucket `product-images`; gambar tetap opsional karena seed prototipe tidak menyertakan berkas foto.

## Menjalankan dan menyiapkan

1. Pasang Flutter stable, lalu verifikasi dengan `flutter doctor`.
2. Salin `.env.example` menjadi `.env` dan isi `SUPABASE_URL` serta `SUPABASE_PUBLISHABLE_KEY`. `.env` sudah diabaikan Git.
3. Jalankan `supabase/schema.sql` sekali melalui SQL Editor proyek Supabase.
4. Aktifkan provider Email. Daftarkan akun pelanggan; untuk akun admin, ubah role profil memakai query yang ada di `README.md`.
5. Dari `E:\IntelFresh`, jalankan `flutter pub get`, `flutter analyze`, lalu `flutter run`.

## Validasi

- Flutter stable `3.50.1` tersedia pada `E:\dev\flutter`; `flutter pub get` berhasil.
- Perangkat Web Chrome, Edge, serta Windows desktop terdeteksi oleh `flutter devices`.
- `flutter analyze` dijalankan ulang: **0 error**, tetapi proses keluar dengan status 1 karena 11 info deprecation dari Flutter `3.50.1` (API `material.dart`/localization yang sedang dimigrasikan SDK) dan 1 peringatan asset `.env` yang belum tersedia.
- SQL belum dijalankan terhadap instans Supabase, sehingga pembuatan schema, kebijakan akses, RPC, Realtime, Storage, dan alur autentikasi memerlukan verifikasi saat setup proyek.
- Tidak ada rahasia Supabase yang ditambahkan; `.env` tidak dibuat karena kredensial proyek belum diberikan.

## Belum selesai / prasyarat

- Buat proyek Supabase, isi `.env` dengan URL dan publishable key, lalu eksekusi schema sebelum aplikasi dapat berfungsi. Setelah itu jalankan `flutter run -d chrome` dari folder proyek.
- Alur unggah foto admin belum dibuat; Tahap 1 hanya menyiapkan bucket dan pembacaan `foto_url`.
- Tombol cetak/berbagi nota memerlukan dukungan platform/perangkat untuk dialog cetak atau berbagi.
