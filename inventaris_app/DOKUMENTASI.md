# Sistem Inventaris Sekolah - Dokumentasi

## Perubahan Sistem Autentikasi

### Yang Telah Diubah:
1. **Halaman Register dihapus** - User tidak bisa mendaftar sendiri
2. **Hanya Admin yang bisa mengelola akun** - Admin dapat menambah, edit, dan hapus akun Guru dan Kepala Sekolah

### Struktur Role:
- **Admin / Staff TU**: Mengelola semua user, inventaris, dan verifikasi
- **Guru / Staff**: Mengajukan barang, melihat stok, pinjam/kembalikan barang
- **Kepala Sekolah**: Verifikasi pengajuan, menerima laporan, monitor status

## Fitur Utama

### Admin Dashboard
- **Tambah User**: Menambahkan Guru atau Kepala Sekolah
- **Kelola User**: Edit dan hapus user (kecuali diri sendiri)
- **Tambah Barang**: Menambahkan barang inventaris langsung (auto-approved)
- **Verifikasi Pengajuan**: Menyetujui/menolak pengajuan dari guru
- **Daftar Inventaris**: Melihat dan mengelola semua barang
- **Daftar Pengguna**: Melihat semua user terdaftar
- **Laporan Bulanan**: Generate dan kirim laporan PDF ke Kepala Sekolah ⭐ BARU

### Guru Dashboard
- **Ajukan Barang**: Mengajukan barang baru (pending approval)
- **Lihat Stok**: Melihat daftar inventaris yang tersedia
- **Pengajuan Saya**: Melihat status pengajuan (pending/approved/rejected)

### Kepala Sekolah Dashboard
- **Verifikasi Pengajuan**: Menyetujui/menolak pengajuan dari guru
- **Monitor Status**: Melihat ringkasan inventaris
- **Terima Laporan**: Melihat dan download laporan PDF dari Admin ⭐ BARU

## Cara Menggunakan

### 1. Setup Admin Pertama
Untuk membuat admin pertama kali, gunakan Firebase Console atau buat fungsi khusus `registerFirstAdmin` di auth_service.dart

### 2. Login
- Buka aplikasi
- Masukkan email dan password
- Sistem akan redirect ke dashboard sesuai role

### 3. Admin - Menambah User Baru
1. Login sebagai Admin
2. Klik "Tambah User" atau buka menu "Pengguna"
3. Klik tombol "Kelola" atau "Tambah User"
4. Pilih role (Guru atau Kepala Sekolah)
5. Isi nama, email, dan password
6. Klik "Tambah User"

### 4. Admin - Edit User
1. Buka halaman "Kelola User"
2. Klik menu (⋮) pada user yang ingin diedit
3. Pilih "Edit"
4. Ubah data yang diperlukan
5. Klik "Simpan"

### 5. Admin - Hapus User
1. Buka halaman "Kelola User"
2. Klik menu (⋮) pada user yang ingin dihapus
3. Pilih "Hapus"
4. Konfirmasi penghapusan

### 6. Guru - Mengajukan Barang
1. Login sebagai Guru
2. Klik "Ajukan Barang"
3. Isi nama barang, jumlah, lokasi, dan kondisi
4. Klik "Ajukan Barang"
5. Tunggu persetujuan dari Admin/Kepala Sekolah

### 7. Admin/Kepala Sekolah - Verifikasi Pengajuan
1. Buka tab "Pengajuan" atau "Verifikasi"
2. Lihat daftar pengajuan pending
3. Klik "Setujui" atau "Tolak"
4. Konfirmasi keputusan

### 8. Admin - Generate Laporan Bulanan ⭐ BARU
1. Login sebagai Admin
2. Klik menu "Laporan" di dashboard
3. Pilih periode bulan/tahun
4. Klik "Preview PDF" untuk melihat laporan
5. Atau klik "Kirim ke Kepala Sekolah" untuk mengirim
6. Laporan akan tersimpan di sistem

### 9. Kepala Sekolah - Melihat Laporan ⭐ BARU
1. Login sebagai Kepala Sekolah
2. Klik "Terima Laporan" di dashboard
3. Lihat daftar laporan yang dikirim Admin
4. Klik laporan untuk membuka PDF
5. PDF akan otomatis ter-mark sebagai "Dibaca"

## Fitur Laporan PDF

### Isi Laporan:
- **Header Sekolah**: Nama sekolah dan periode
- **Ringkasan Statistik**:
  - Total jenis barang
  - Total quantity
  - Barang sedang dipinjam
  - Kondisi barang (Baik/Rusak Ringan/Rusak Berat)
- **Daftar Inventaris**: Tabel lengkap semua barang
- **Peminjaman Aktif**: Daftar barang yang sedang dipinjam
- **Tanda Tangan**: Tempat untuk tanda tangan admin

### Format:
- PDF A4
- Professional layout
- Siap cetak

## Struktur File

```
lib/
├── models/
│   ├── user_model.dart          # Model data user
│   ├── item_model.dart          # Model data barang
│   └── submission_model.dart    # Model data pengajuan
├── screens/
│   ├── login_screen.dart        # Halaman login
│   ├── admin_dashboard.dart     # Dashboard admin
│   ├── guru_dashboard.dart      # Dashboard guru
│   ├── kepala_sekolah_dashboard.dart  # Dashboard kepala sekolah
│   ├── add_guru_screen.dart     # Form tambah user (renamed to AddUserScreen)
│   ├── add_item_screen.dart     # Form tambah/ajukan barang
│   ├── pending_items_screen.dart # Daftar pengajuan pending
│   └── manage_users_screen.dart # Kelola user (tambah/edit/hapus)
├── services/
│   ├── auth_service.dart        # Service autentikasi
│   └── inventory_service.dart   # Service inventaris
└── main.dart                    # Entry point aplikasi
```

## Keamanan

- User tidak bisa mendaftar sendiri
- Hanya admin yang dapat membuat akun baru
- Admin tidak bisa menghapus akunnya sendiri
- Semua aksi divalidasi di backend (Firestore Security Rules perlu dikonfigurasi)

## Catatan Penting

1. **Firebase Configuration**: Pastikan file `firebase_options.dart` sudah ter-generate dengan benar
2. **Firestore Rules**: Perlu setup security rules di Firebase Console
3. **Admin Pertama**: Admin pertama harus dibuat manual via Firebase Console atau gunakan fungsi `registerFirstAdmin`
4. **Password**: Default minimal 6 karakter (sesuai Firebase Auth)

## TODO / Pengembangan Selanjutnya

- [x] Laporan bulanan inventaris (PDF) ✅
- [ ] Notifikasi push untuk laporan baru
- [ ] Export ke Excel
- [ ] Grafik statistik di laporan
- [ ] Email notifikasi
