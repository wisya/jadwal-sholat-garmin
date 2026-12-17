# Jadwal Sholat Garmin

Aplikasi dan Widget (**Glance**) Jadwal Sholat untuk jam tangan pintar Garmin (Connect IQ / Monkey C) yang menghitung waktu sholat secara otomatis berdasarkan lokasi GPS menggunakan parameter **Kemenag RI**.

## Fitur Utama

- **Perhitungan Astronomi Offline**: Menghitung waktu Subuh, Dzuhur, Ashar, Maghrib, dan Isya langsung di jam tangan tanpa memerlukan koneksi internet atau HP.
- **Standar Kemenag RI**: Menggunakan sudut Subuh 20° dan Isya 18° dengan pembulatan/penyesuaian standar Indonesia.
- **Glance / Widget**: Menampilkan hitung mundur (*countdown*) menuju waktu sholat berikutnya beserta nama dan jam sholatnya langsung dari layar utama jam tangan.
- **Dukungan Perangkat**:
  - Garmin Forerunner 165 (`fr165`)
  - Garmin Forerunner 55 (`fr55`)

## Struktur Proyek

- `JadwalSholatGarmin/manifest.xml` — Konfigurasi aplikasi (`type="widget"`), izin `Positioning`, dan daftar perangkat target.
- `JadwalSholatGarmin/source/JadwalSholatGarminApp.mc` — Entry point aplikasi dan registrasi `GlanceView`.
- `JadwalSholatGarmin/source/JadwalSholatGarminView.mc` — Tampilan utama daftar waktu sholat harian.
- `JadwalSholatGarmin/source/JadwalSholatGlanceView.mc` — Tampilan mini *Glance* (countdown & jadwal berikutnya).
- `JadwalSholatGarmin/source/PrayerCalculator.mc` — Mesin perhitungan waktu sholat astronomis.

## Cara Build & Menjalankan

1. Pastikan **Garmin Connect IQ SDK** dan ekstensi **Monkey C** di VS Code sudah terpasang.
2. Siapkan `developer_key` di folder root proyek (file ini diabaikan oleh `.gitignore` dan tidak ikut ter-commit).
3. Jalankan **Monkey C: Build for Device** untuk menghasilkan file `.prg`, atau tekan **F5** untuk menjalankan di **Connect IQ Simulator**.
   - *Tips Simulator*: Gunakan menu **Simulation > Activity Data > Simulate Data** (atau *Play Fit Data*) agar simulator mendapatkan sinyal GPS buatan.
