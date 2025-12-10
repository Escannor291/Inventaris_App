# BAB I
# PENDAHULUAN

## 1.1 Latar Belakang

Dalam era digital saat ini, pengelolaan aset dan inventaris barang menjadi salah satu aspek penting dalam operasional berbagai organisasi, baik perusahaan, instansi pemerintah, maupun lembaga pendidikan. Manajemen inventaris yang baik dapat membantu organisasi dalam mengontrol stok barang, mencegah kehilangan aset, serta meningkatkan efisiensi operasional.

Sistem pencatatan inventaris secara manual menggunakan buku atau spreadsheet konvensional memiliki beberapa keterbatasan, antara lain: proses pencatatan yang memakan waktu, risiko kesalahan input data yang tinggi, kesulitan dalam pencarian data, dan tidak adanya sistem backup data yang aman. Selain itu, akses terhadap data inventaris terbatas pada lokasi fisik dokumen berada, sehingga menyulitkan dalam pengambilan keputusan yang cepat dan tepat.

Perkembangan teknologi mobile dan cloud computing memberikan solusi atas permasalahan tersebut. Aplikasi mobile berbasis Flutter menawarkan kemampuan cross-platform yang memungkinkan aplikasi berjalan di berbagai sistem operasi (Android dan iOS) dengan satu codebase. Flutter menggunakan bahasa pemrograman Dart dan menyediakan performa tinggi serta antarmuka pengguna yang responsif dan menarik.

Berdasarkan permasalahan dan peluang tersebut, dikembangkanlah "Aplikasi Inventaris Barang" berbasis Flutter yang dapat membantu organisasi dalam mengelola data inventaris secara digital, real-time, dan efisien. Aplikasi ini dilengkapi dengan fitur-fitur seperti pencatatan barang, pencarian data, pengelolaan stok, serta ekspor data ke format Excel yang memudahkan pelaporan dan dokumentasi.

## 1.2 Rumusan Masalah

Berdasarkan latar belakang yang telah diuraikan, maka rumusan masalah dalam pengembangan aplikasi ini adalah:

1. Bagaimana merancang dan membangun aplikasi inventaris barang yang dapat mengelola data barang secara efektif dan efisien?
2. Bagaimana mengimplementasikan fitur CRUD (Create, Read, Update, Delete) untuk manajemen data inventaris?
3. Bagaimana mengimplementasikan fitur pencarian dan filter data untuk memudahkan pengguna dalam menemukan informasi barang?
4. Bagaimana mengimplementasikan fitur ekspor data inventaris ke format Excel untuk keperluan pelaporan?
5. Bagaimana membangun antarmuka pengguna yang user-friendly dan responsif menggunakan Flutter?

## 1.3 Tujuan

Tujuan dari pengembangan aplikasi inventaris barang ini adalah:

1. Menghasilkan aplikasi mobile berbasis Flutter untuk pengelolaan data inventaris barang yang efektif dan efisien
2. Mengimplementasikan fitur CRUD (Create, Read, Update, Delete) untuk mengelola data barang inventaris
3. Menyediakan fitur pencarian dan filter data yang memudahkan pengguna dalam mengakses informasi barang
4. Mengimplementasikan fitur ekspor data inventaris ke format Excel untuk mendukung kebutuhan pelaporan dan dokumentasi
5. Membangun antarmuka pengguna yang intuitif, responsif, dan mudah digunakan dengan menerapkan prinsip Material Design

## 1.4 Manfaat

Manfaat yang diharapkan dari pengembangan aplikasi ini adalah:

### 1.4.1 Bagi Pengguna/Organisasi
1. Mempermudah proses pencatatan dan pengelolaan data inventaris barang
2. Meningkatkan akurasi data dengan mengurangi kesalahan input manual
3. Menghemat waktu dalam pencarian dan pengolahan data inventaris
4. Memudahkan dalam pembuatan laporan inventaris dengan fitur ekspor Excel
5. Meningkatkan efisiensi operasional dalam manajemen aset dan barang

### 1.4.2 Bagi Pengembang
1. Menambah pengetahuan dan keterampilan dalam pengembangan aplikasi mobile menggunakan Flutter
2. Memahami implementasi konsep CRUD dan state management dalam aplikasi Flutter
3. Mempelajari integrasi fitur ekspor data dan file handling dalam aplikasi mobile
4. Mengembangkan kemampuan dalam merancang user interface yang responsif dan user-friendly
5. Memperoleh pengalaman dalam siklus pengembangan perangkat lunak secara lengkap

### 1.4.3 Bagi Institusi Pendidikan
1. Menjadi referensi untuk pengembangan aplikasi sejenis
2. Mendukung pembelajaran praktis tentang pengembangan aplikasi mobile
3. Memberikan kontribusi dalam penerapan teknologi untuk solusi masalah nyata

## 1.5 Batasan Masalah

Untuk memfokuskan pengembangan aplikasi, maka ditetapkan batasan masalah sebagai berikut:

1. **Platform**: Aplikasi dikembangkan untuk platform mobile (Android dan iOS) menggunakan Flutter framework
2. **Fitur Utama**: Aplikasi fokus pada fitur CRUD inventaris, pencarian/filter data, dan ekspor ke Excel
3. **Autentikasi**: Sistem menggunakan autentikasi sederhana untuk mengamankan akses aplikasi
4. **Penyimpanan Data**: Data disimpan secara lokal atau menggunakan cloud storage (disesuaikan dengan implementasi)
5. **Bahasa**: Aplikasi menggunakan bahasa Indonesia sebagai bahasa utama interface
6. **Format Ekspor**: Fitur ekspor hanya mendukung format Excel (.xlsx)
7. **Manajemen User**: Aplikasi tidak mencakup fitur manajemen multi-user dengan role yang kompleks
8. **Offline Mode**: Aplikasi dapat bekerja dalam mode offline dengan sinkronisasi data saat online (jika menggunakan cloud)
9. **Kategori Barang**: Sistem kategorisasi barang disesuaikan dengan kebutuhan umum inventaris
10. **Pelaporan**: Laporan yang dihasilkan terbatas pada ekspor data Excel, tidak termasuk visualisasi grafik atau dashboard analitik yang kompleks
