# Build lokal Jadwal Sholat Indonesia

## VS Code di Windows, macOS atau Linux

1. Ekstrak ZIP terlebih dahulu. Pasang [SDK Manager Garmin](https://developer.garmin.com/connect-iq/sdk/), SDK Connect IQ dan ekstensi Monkey C untuk VS Code. SDK uji adalah 9.3.1. Gunakan tab Devices di SDK Manager untuk mengunduh profil yang ingin diuji. ID perangkat ada di store/targets.tsv.
2. Buka folder **JadwalSholatGarmin** di VS Code. Folder ini memuat manifest.xml dan monkey.jungle. Manifest awal menargetkan 87 profil. Jika hanya menguji sebagian, gunakan salinan proyek dan jalankan **Monkey C: Edit Products** untuk menyisakan profil yang sudah diunduh. Alternatif pembuatan salinan otomatis tersedia di bawah.
3. Buka Command Palette dengan Ctrl+Shift+P atau Cmd+Shift+P. Untuk rilis pertama pilih **Monkey C: Generate a Developer Key**. Simpan DER permanen di luar proyek, cadangkan secara terenkripsi dan periksa **Monkey C: Developer Key Path**. Gunakan kunci yang sama untuk pembaruan. Jalankan **Monkey C: Verify Installation**.
4. Pilih **Monkey C: Build for Device** untuk membuat .prg per model. Uji di simulator dan jam. Mulai dengan FR55 dan FR165. Periksa jadwal, Glance, izin GPS dan koreksi menit. Tambahkan model secara bertahap sesuai profil yang tersedia.
5. Sesudah daftar produk sesuai dengan hasil uji, jalankan **Monkey C: Export Project**. Pastikan log ekspor menyebut jumlah produk yang benar. Gunakan satu berkas .iq untuk toko. Lihat store/Persiapan.md untuk pemeriksaan akhir.

## Membuat salinan tanpa mengubah manifest asli

Opsional, memerlukan Python 3.8+. Jalankan dari folder hasil ekstraksi ZIP. Contoh ini memilih dua model yang sudah berhasil dibangun di cloud.

Windows PowerShell

    py -3 tools/select_devices.py uji-jam fr55 fr165

macOS atau Linux

    python3 tools/select_devices.py uji-jam fr55 fr165

Tambahkan ID lain seperti fr165m, fr255 atau fr265 dengan spasi, tanpa koma. Gunakan nama folder baru setiap kali. Buka folder uji-jam di VS Code untuk langkah 3–5. Salinan ini berdiri sendiri. Buat ulang jika sumber berubah.

Jika profil belum tersedia, kembali ke SDK Manager dan unduh profil ID yang disebut di log. Pastikan SDK aktif di VS Code sama dengan SDK yang dipilih di SDK Manager. Jika ekspor gagal, jangan gunakan .iq lama yang masih tersimpan.

## Uji khusus API 6.0

Manifest utama mempertahankan 51 profil lama dan menambahkan 36 profil API 6.0. Unduh profil baru lewat SDK Manager. Contoh di Linux menggunakan Bash dari akar repo, dengan GARMIN_KEY menunjuk kunci permanen widget yang sama.

    python3 tools/check_targets.py --api 6.0
    python3 tools/check_targets.py --api 6.0 --devices "$HOME/.Garmin/ConnectIQ/Devices" --strict
    export GARMIN_KEY="$HOME/garmin/developer_key.der"
    GARMIN_DEVICES="$(python3 tools/check_targets.py --api 6.0)" bash tools/build.sh

Untuk menguji hanya profil API 6.0 di VS Code, buat salinan di folder baru.

    python3 tools/select_devices.py ../uji-api6 $(python3 tools/check_targets.py --api 6.0)

Buka folder uji-api6. Periksa Glance, menu, koreksi dan GPS pada layar monokrom Instinct E dan Instinct 3 Solar, layar persegi panjang Venu X1, layar bulat MIP dan AMOLED. Uji dengan tombol dan sentuhan sesuai perangkat. Ekspor pembaruan Store dari proyek utama dengan semua profil yang sudah lolos uji agar dukungan perangkat lama tetap tersedia.

    python3 tools/check_targets.py --devices "$HOME/.Garmin/ConnectIQ/Devices" --strict && bash tools/export.sh
