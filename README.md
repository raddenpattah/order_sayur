# IntelFresh

Aplikasi Flutter satu codebase untuk pelanggan dan admin, dengan Supabase sebagai backend.

## Menjalankan aplikasi

1. Pasang Flutter stable dan pastikan `flutter doctor` tidak melaporkan masalah untuk target yang digunakan.
2. Salin `.env.example` menjadi `.env`, lalu isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari proyek Supabase.
3. Jalankan langkah setup Supabase di bawah.
4. Dari folder proyek, jalankan:

   ```powershell
   flutter pub get
   flutter analyze
   flutter run -d chrome
   ```

`.env` dimuat sebagai asset Flutter dan tidak boleh dimasukkan ke Git. Publishable key memang digunakan aplikasi klien; jangan pernah menaruh `service_role` key di aplikasi atau file `.env`.

## Menyiapkan Supabase

1. Buat proyek Supabase dan salin URL serta anon/publishable key ke `.env`.
2. Buka **SQL Editor**, tempel seluruh isi `supabase/schema.sql`, lalu jalankan. Skrip membuat tabel, indeks, trigger profil otomatis, fungsi checkout atomik, RLS, bucket foto publik, kebijakan Storage, Realtime untuk pesanan, serta kategori dan produk awal.
3. Di **Authentication → Providers**, aktifkan Email. Untuk pengujian cepat, matikan konfirmasi email; untuk produksi, atur SMTP dan pertahankan konfirmasi.
4. Daftarkan akun melalui aplikasi. Pendaftaran membuat profil dengan role `pelanggan`.
5. Untuk menetapkan admin pertama, jalankan query berikut di SQL Editor dengan email akun yang sudah didaftarkan:

   ```sql
   update public.profiles
   set role = 'admin'
   where id = (
     select id from auth.users where email = 'admin@contoh.id'
   );
   ```

6. Masuk kembali lewat aplikasi. Role pada `profiles` menentukan apakah pengguna melihat antarmuka pelanggan atau admin.

## Catatan perilaku

- Harga dan total dihitung ulang di server ketika checkout; aplikasi hanya mengirim ID produk dan jumlah.
- Checkout hanya menerima metode `cod` dan transaksi gagal seluruhnya jika produk tidak aktif atau stok tidak mencukupi.
- Keranjang hanya disimpan di memori perangkat selama sesi aplikasi; skema prototipe tidak mendefinisikan tabel keranjang.
- Gambar produk bersifat opsional. Jika `foto_url` diisi, aplikasi menampilkannya; bucket `product-images` sudah disiapkan untuk unggahan admin.
- Dashboard membandingkan omzet pesanan berstatus selesai pada hari kalender lokal dengan hari sebelumnya.
