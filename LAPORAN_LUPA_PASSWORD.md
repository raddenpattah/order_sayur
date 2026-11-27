# Laporan fitur lupa kata sandi

## File yang diubah

- `lib/core/providers/app_providers.dart` — meneruskan event Auth Supabase dan menyimpan status pemulihan sampai proses ganti kata sandi selesai.
- `lib/app.dart` — membuka halaman kata sandi baru saat Supabase mengirim event `passwordRecovery`, lalu kembali ke alur normal setelah selesai atau keluar.
- `lib/features/auth/auth_repository.dart` — memanggil `resetPasswordForEmail` dan `updateUser`; memetakan error pemulihan menjadi pesan berbahasa Indonesia.
- `lib/features/auth/login_page.dart` — menambahkan tombol **Lupa kata sandi?** pada mode masuk.
- `lib/features/auth/forgot_password_page.dart` — meminta email dan menampilkan konfirmasi pengiriman tautan.
- `lib/features/auth/password_reset_page.dart` — meminta kata sandi baru dan konfirmasi, memvalidasi keduanya, lalu menyimpannya.
- `test/widget_test.dart` — menghapus test counter bawaan yang merujuk ke `MyApp`/`material_ui` yang tidak ada dan menyebabkan analisis gagal.
- `test/password_recovery_test.dart` — menguji pesan lokal untuk error pembatasan permintaan, tautan kedaluwarsa, dan error umum.
- `.env` tidak diubah.

## Hasil validasi

- `flutter test test/password_recovery_test.dart`: **3 test lulus**.
- `flutter analyze`: **0 error**; tersisa 13 info deprecation dari Flutter 3.50.1 terkait `material.dart` dan localization. Perintah mengembalikan exit code 1 karena info tersebut dihitung sebagai temuan analyzer.

## Pengaturan Redirect URL di Supabase

1. Buka **Supabase Dashboard → Authentication → URL Configuration**.
2. Atur **Site URL** ke origin aplikasi produksi. Untuk uji lokal, gunakan `http://localhost:52669`.
3. Pada **Redirect URLs**, tambahkan origin lokal yang sama persis (`http://localhost:52669`) dan origin produksi, misalnya `https://app.example.com`. Sesuaikan port lokal jika preview berjalan pada port lain.
4. Simpan perubahan. Pada Web, aplikasi mengirim `Uri.base.origin` sebagai `redirectTo`, sehingga origin itu harus masuk daftar izin.
5. Pastikan SMTP/email Supabase dan template email pemulihan telah dikonfigurasi agar tautan dapat diterima.

## Hal yang perlu diuji manual

- Dari halaman masuk, buka **Lupa kata sandi?**, kirim email akun, lalu periksa pesan konfirmasi dan email masuk/spam.
- Pastikan tautan email kembali ke origin yang diizinkan dan membuka halaman **Buat kata sandi baru**.
- Pastikan kata sandi kurang dari 6 karakter dan konfirmasi yang tidak cocok ditolak.
- Simpan kata sandi valid, lalu pastikan akun dapat masuk dengan kata sandi baru.
- Uji tautan kedaluwarsa/tidak valid, email tidak valid, pembatasan permintaan, serta kegagalan jaringan; pesan yang tampil harus berbahasa Indonesia.
- Uji email yang tidak terdaftar untuk memastikan UI tetap memberi pesan generik dan tidak membocorkan keberadaan akun.
- Reset pada target native memerlukan konfigurasi deep link tersendiri; implementasi redirect origin ini ditujukan untuk Web.
