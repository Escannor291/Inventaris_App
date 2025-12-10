# 🚀 Quick Start - Sistem Inventaris Sekolah

## Langkah Cepat Memulai:

### 1. Jalankan Aplikasi
```bash
cd c:\Users\ASUS\Desktop\Inventaris_app\inventaris_app
flutter run -d chrome
```

### 2. Setup Admin Pertama Kali

Aplikasi akan **otomatis menampilkan halaman Setup Admin** (warna ungu) saat pertama kali dijalankan.

**Isi form dengan:**
- **Nama**: `Admin Sekolah` (atau nama Anda)
- **Email**: `admin@sekolah.com`
- **Password**: `admin123` (minimal 6 karakter)
- **Konfirmasi Password**: `admin123`

Klik **"BUAT AKUN ADMIN"**

### 3. Login

Setelah admin dibuat, login dengan:
- **Email**: `admin@sekolah.com`
- **Password**: `admin123`

### 4. Mulai Gunakan Aplikasi! 🎉

Sekarang Anda bisa:
- ✅ Menambah user (Guru/Kepala Sekolah)
- ✅ Menambah barang inventaris
- ✅ Verifikasi pengajuan
- ✅ Kelola semua data

---

## 📚 Dokumentasi Lengkap:

- **KREDENSIAL_ADMIN.md** - Informasi kredensial dan troubleshooting
- **DOKUMENTASI.md** - Dokumentasi lengkap fitur aplikasi

---

## ⚡ Troubleshooting Cepat:

**Q: Setup Admin tidak muncul?**  
A: Hapus semua data di Firebase Console → Firestore

**Q: Tidak bisa login?**  
A: Pastikan email/password benar, cek Firebase Console → Authentication

**Q: Error saat run?**  
A: Jalankan `flutter pub get` terlebih dahulu

---

**Happy Coding! 💻**
