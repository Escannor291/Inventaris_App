# Template Pengujian Black Box

| No | Fungsi yang Diuji | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Status |
|----|-------------------|-------------------|-----------|----------------------|-----------------|--------|
| 1 | Login | Input username & password valid | Username: admin, Password: admin123 | Berhasil login dan masuk ke dashboard | Sesuai harapan | ✅ Berhasil |
| 2 | Login | Input username/password salah | Username: admin, Password: salah | Muncul pesan error "Username atau password salah" | Sesuai harapan | ✅ Berhasil |
| 3 | Tambah Barang | Input semua field dengan benar | Nama: Laptop, Kode: LPT001, Jumlah: 5 | Data tersimpan dan muncul di list | Sesuai harapan | ✅ Berhasil |
| 4 | Tambah Barang | Input field kosong | Semua field kosong | Muncul validasi "Field tidak boleh kosong" | Sesuai harapan | ✅ Berhasil |
| 5 | Edit Barang | Ubah data barang existing | Ubah jumlah dari 5 menjadi 10 | Data berhasil diupdate | Sesuai harapan | ✅ Berhasil |
| 6 | Hapus Barang | Hapus data barang | Klik tombol hapus pada satu item | Muncul konfirmasi, data terhapus | Sesuai harapan | ✅ Berhasil |
| 7 | Search Barang | Cari barang dengan keyword | Ketik "Laptop" di search box | Menampilkan barang yang sesuai | Sesuai harapan | ✅ Berhasil |
| 8 | Export Excel | Download data ke Excel | Klik tombol "Export to Excel" | File Excel terdownload dengan data lengkap | Sesuai harapan | ✅ Berhasil |
| 9 | Detail Barang | Lihat detail satu barang | Klik pada item barang | Menampilkan semua informasi barang | Sesuai harapan | ✅ Berhasil |
| 10 | Logout | Keluar dari aplikasi | Klik tombol logout | Kembali ke halaman login | Sesuai harapan | ✅ Berhasil |
