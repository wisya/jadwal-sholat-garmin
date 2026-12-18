# Jadwal Sholat Garmin

Widget Connect IQ dengan 87 target jam keluarga API 3.4, 5.2 dan 6.0. Build terverifikasi untuk Forerunner 55 dan 165. Perhitungan berlangsung di jam, tanpa jaringan atau ponsel. Jadwal dihitung secara lokal dengan parameter yang mengacu pada Kemenag RI dan dapat berbeda dari jadwal resmi.

## Lokasi dan jadwal

- Buka widget, tekan Menu atau Select, lalu pilih kota atau Gunakan GPS. GPS hanya diminta setelah dipilih. Pengambilan GPS satu kali dibatasi 45 detik. Bila gagal, pilih kota atau ulangi di luar ruangan.
- Tekan Menu atau Select. Pilih **Pilih Kota**, lalu provinsi dan kabupaten/kota. Zona waktu, koordinat dan elevasi mengikuti data kota. **Gunakan GPS** meminta posisi baru saat kembali ke widget. Posisi lama tetap digunakan sampai posisi baru tersedia.
- GPS menggunakan zona waktu jam. Gunakan GPS setelah bepergian. Label GPS* berarti ketinggian sensor tidak tersedia. Aplikasi memperkirakannya dari titik kota terdekat hingga sekitar 300 km, atau menggunakan 0 m bila tidak ada titik dalam jangkauan.
- Widget dan Glance menggunakan lokasi tersimpan. Setelah Isya, Glance memakai Subuh tanggal berikutnya. Jadwal dihitung ulang ketika tanggal, zona, lokasi atau koreksi berubah.
- Pilih **Koreksi Waktu** untuk menggeser seluruh jadwal dari −5 sampai +5 menit. Daftar terbuka di nilai aktif. Pilih 0 menit untuk menghapus koreksi atau tekan Back untuk membatalkan.
- Getaran hanya diperiksa saat widget utama terbuka, sekali per waktu sholat wajib. Syuruq tidak memicu getaran. Glance diperbarui oleh sistem. Tidak ada jaminan alarm latar belakang.

Widget menggunakan algoritma bertingkat dari jadwal-sholat-api. Profil khusus hanya diterapkan saat memilih ID kota. GPS menghitung berdasarkan koordinat aktual. Kalender ini ditujukan untuk wilayah Indonesia.

## Build dan uji

Petunjuk untuk 36 profil API 6.0 tersedia di [MULAI.md](MULAI.md#uji-khusus-api-60). Unduh profil melalui SDK Manager sebelum kompilasi.

Pasang Connect IQ SDK, profil fr55 dan fr165 melalui SDK Manager. Tambahkan direktori bin SDK ke PATH dan simpan developer key lokal di luar Git. Jalankan dari root repo.

```sh
export GARMIN_KEY="$HOME/garmin/developer_key"
bash tools/build.sh
# Setelah Connect IQ Simulator dijalankan
bash tools/build.sh --test
```

Hasil ada di JadwalSholatGarmin/bin. Periksa kedua profil di simulator untuk ukuran memori Glance, keterbacaan layar bulat, menu kota, GPS gagal dan berhasil, pergantian hari dan getaran. Jangan commit private key.

```sh
# Regenerasi data dari checkout jadwal-sholat-api di direktori sejajar
python3 tools/cities.py
# Simulasi rumus di Node.js tanpa SDK
node tools/check.cjs
# CSV tiered Go dengan id,lokasi,tanggal,imsak,subuh,terbit,dhuha,dzuhur,ashar,maghrib,isya
node tools/check.cjs ../lintas-tahun/jadwal.csv
```

Simulasi menerjemahkan bagian aritmetika Monkey C ke JavaScript dan menggunakan angka presisi ganda. Tes ini tidak menguji tipe data runtime Garmin, akses sensor, memori atau tampilan. Data kota berasal dari SIHAT Kemenag melalui jadwal-sholat-api, kode wilayah dari cahyadsn/wilayah (LICENSE-wilayah.txt) dan elevasi dari Copernicus DEM GLO-30.

> Produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved.

## Distribusi

Ikuti [panduan rilis](store/Persiapan.md) untuk menyiapkan kunci lokal dan mengekspor satu paket Connect IQ.
