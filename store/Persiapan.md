# Jadwal Sholat Indonesia · Pengajuan pertama

Draf untuk pemilik. Belum diajukan. Nama pengembang iOnline Studio dan email support@ionlinestudio.my.id mengikuti situs web. Pastikan identitas ini benar sebelum rilis.

## Identitas dan ekspor lokal

Widget 1.2, Connect IQ API 3.2.0+, 87 target (lihat targets.tsv), antarmuka Indonesia (ind), izin Positioning. Pertahankan ID 4411e96c-cd51-49a9-887b-72d126a34c48 untuk semua pembaruan.

1. Pasang Garmin Connect IQ SDK Manager dan ekstensi Monkey C di VS Code. Unduh SDK (uji ekspor menggunakan 9.3.1) serta profil target dari targets.tsv. Buka subfolder JadwalSholatGarmin yang berisi monkey.jungle dan manifest.xml.
2. Buka Command Palette, pilih **Monkey C: Generate a Developer Key** sekali saja. Simpan file DER permanen di luar folder proyek dan buat cadangan terenkripsi terpisah. Pastikan pengaturan Developer Key Path mengarah ke berkas ini. Jangan mengunggah kunci atau membagikannya. Gunakan kembali kunci yang sama untuk versi berikutnya.
3. Pilih **Monkey C: Export Project** dan simpan paket .iq. Alternatif Linux/macOS dari akar repo dengan monkeyc di PATH dan lokasi kunci disesuaikan

       GARMIN_KEY="$HOME/garmin/developer_key.der" bash tools/export.sh

   Hasil skrip ada di JadwalSholatGarmin/bin/JadwalSholatIndonesia.iq. Pastikan log ekspor mencakup semua perangkat yang dipilih. Paket .prg hanya untuk pengujian langsung.

## Sebelum mengirim

- [ ] Cek nama, hak penggunaan ikon dan data, email aktif, tanggal berlaku dan isi privasi.html. Terbitkan halaman ini di HTTPS publik, periksa dari jendela privat dan salin URL ke formulir. Pertahankan atribusi dan LICENSE-wilayah.txt.
- [ ] Uji paket dengan kunci sendiri pada setiap jenis layar yang ditargetkan. Periksa instalasi baru, izin ditolak, GPS di luar ruangan, GPS gagal, perpindahan kota WIB/WITA/WIT, koreksi −5/0/+5, buka ulang, pergantian hari setelah Isya, getaran dan keterbacaan Glance.
- [ ] Tinjau PNG di fr165. Jadwal dan pilihan kota diambil dari simulator FR165 dengan Jakarta, koreksi awal 0. Glance setelah koreksi +1 ditempatkan simulator di tepi atas sehingga ikon terpotong. Ambil ulang Glance di perangkat sebelum digunakan. Prioritaskan jadwal.png. Ikon aplikasi asli berada di resources/drawables/launcher_icon.png dalam proyek. Periksa dimensi dan format terbaru di portal sebelum memilih berkas.
- [ ] Masuk ke https://developer.garmin.com/connect-iq/submit-an-app/ dengan akun pemilik. Tinjau sendiri syarat pengembang. Buat entri baru, unggah .iq, periksa validasi perangkat dan bahasa. Isi materi dari Listing.md, URL privasi dan kontak. Usulan gratis, kategori terdekat dengan gaya hidup atau utilitas jika tersedia. Pilih kategori dan harga akhir di portal.
- [ ] Pertimbangkan beta sebelum publikasi. Periksa pratinjau, kirim untuk peninjauan dan simpan versi, commit sumber, paket serta bukti pengajuan.

Acuan tambahan berupa panduan SDK Publishing to the Connect IQ Store dan Garmin Connect IQ App Review Guidelines. Ikuti persyaratan aktual di portal saat mengirim.

## Memilih perangkat

Daftar targets.tsv mengikuti [Garmin Compatible Devices](https://developer.garmin.com/connect-iq/compatible-devices/) dan Device Reference SDK 9.3.1. Filter jam dengan Device Apps dan dukungan Glance pada API 3.4 (23 profil), 5.2 (28 profil) dan 6.0 (36 profil). Beberapa nama dagang menggunakan satu ID. Angka tersebut merupakan versi API perangkat. Minimum aplikasi tetap 3.2.0.

Build dan ekspor uji baru diverifikasi untuk fr55 dan fr165. Untuk profil tambahan, unduh lewat SDK Manager, gunakan variabel GARMIN_KEY yang sama dan jalankan dari akar repo dengan Bash.

    export GARMIN_KEY="$HOME/garmin/developer_key.der"
    GARMIN_DEVICES="fr165m fr255 fr265 fr965" bash tools/build.sh
    GARMIN_DEVICES=all bash tools/build.sh
    GARMIN_DEVICES="fr55 fr165" bash tools/export.sh

Perintah terakhir menggunakan Python 3.8+ untuk mengekspor hanya profil terpilih ke JadwalSholatIndonesia-subset.iq tanpa mengubah manifest. Tanpa GARMIN_DEVICES, build.sh menguji kompilasi fr55 dan fr165, sedangkan export.sh menargetkan semua profil manifest. Lihat panduan API 6.0 di MULAI.md. Periksa daftar perangkat hasil ekspor. Uji layar monokrom Instinct dan Descent G1, ruang sensor atas, keterbacaan jam bulat MIP/AMOLED, tombol serta layar sentuh. Jangan cantumkan perangkat yang belum lolos uji di rilis publik.

Periksa kecocokan daftar dengan manifest menggunakan `python3 tools/check_targets.py`. Tambahkan `--devices /path/to/ConnectIQ/Devices` untuk melihat profil terpasang dan yang masih kurang.

## Materi visual

Gunakan PNG asli di fr165 untuk kolom screenshot. Tiga kartu 720 × 900 di promo memakai tampilan simulator yang sama dan bingkai ilustratif. Gunakan untuk promosi jika formatnya diterima. Ikon toko tersedia dalam SVG dan PNG persegi 128, 256 dan 512 piksel. Ikon launcher dalam paket .iq tetap sama. Pilih ukuran sesuai formulir terbaru.

Halaman privasi di repo jadwal-sholat-web bernama privacy-garmin.html. Periksa URL publik setelah deploy sebelum mengirim formulir.
