# 🔐 Kredensial Admin - Sistem Inventaris Sekolah

## Setup Admin Pertama Kali

Saat Anda menjalankan aplikasi untuk pertama kali, aplikasi akan **otomatis mendeteksi** bahwa belum ada admin dan menampilkan halaman **"Setup Admin Pertama"**.

### Langkah-langkah Setup Admin:

1. **Jalankan Aplikasi**
   ```bash
   flutter run
   ```

2. **Aplikasi akan otomatis menampilkan Setup Admin Screen**
   - Jika belum ada admin di database
   - Halaman berwarna ungu dengan ikon admin

3. **Isi Form Setup Admin:**
   - **Nama Lengkap**: Contoh: `Administrator`
   - **Email**: Contoh: `admin@sekolah.com`
   - **Password**: Minimal 6 karakter, contoh: `admin123`
   - **Konfirmasi Password**: Ketik ulang password yang sama

4. **Klik "BUAT AKUN ADMIN"**
   - Tunggu proses pembuatan akun
   - Akan muncul notifikasi "Admin berhasil dibuat! Silakan login"
   - Aplikasi otomatis redirect ke halaman login

5. **Login dengan Akun Admin**
   - Email: `admin@sekolah.com`
   - Password: `admin123`

---

## 📝 Contoh Kredensial Admin (Silakan Ubah)

### Admin Pertama:
```
Nama     : Administrator
Email    : admin@sekolah.com
Password : admin123
Role     : Admin / Staff TU
```

### Rekomendasi Kredensial Untuk Testing:
```
Nama     : Admin Sekolah
Email    : admin@smkn1.sch.id
Password : sekolah2024
Role     : Admin / Staff TU
```

---

## ⚠️ PENTING - Keamanan:

1. **Ganti Password Default**
   - Setelah login pertama kali, segera ganti password
   - Gunakan password yang kuat (minimal 8 karakter, kombinasi huruf, angka, simbol)

2. **Jangan Share Kredensial**
   - Simpan email dan password admin dengan aman
   - Jangan bagikan ke sembarangan orang

3. **Backup Kredensial**
   - Catat email dan password di tempat yang aman
   - Jika lupa password, perlu reset via Firebase Console

---

## 🔄 Jika Lupa Password Admin:

### Cara Reset Password (via Firebase Console):

1. Buka **Firebase Console** → https://console.firebase.google.com
2. Pilih project **"inventaris-app-41a6d"**
3. Masuk ke menu **Authentication**
4. Cari user dengan email admin Anda
5. Klik menu (⋮) → **Reset Password**
6. Ikuti instruksi di email yang dikirim Firebase

### Atau via Aplikasi (TODO - Fitur Lupa Password):
- Fitur "Lupa Password" belum diimplementasi
- Akan ditambahkan di versi berikutnya

---

## 👥 Setelah Setup Admin - Menambah User Lain:

Setelah admin berhasil login, Anda bisa menambahkan user lain:

### 1. Tambah Guru/Staff:
1. Login sebagai Admin
2. Klik tab **"Pengguna"**
3. Klik **"Kelola"**
4. Klik tombol **"+ Tambah User"**
5. Pilih role **"Guru / Staff"**
6. Isi data dan klik **"Tambah User"**

### 2. Tambah Kepala Sekolah:
- Sama seperti tambah guru
- Pilih role **"Kepala Sekolah"**

---

## 🎯 Default User Untuk Testing (Buat Manual):

Setelah admin dibuat, silakan tambahkan user testing:

### Guru 1:
```
Nama     : Budi Santoso
Email    : budi@sekolah.com
Password : guru123
Role     : Guru / Staff
```

### Kepala Sekolah:
```
Nama     : Dr. Siti Aminah
Email    : kepsek@sekolah.com
Password : kepsek123
Role     : Kepala Sekolah
```

---

## 📱 Cara Menjalankan Aplikasi:

### Chrome (Web):
```bash
flutter run -d chrome
```

### Android Emulator:
```bash
flutter run -d emulator
```

### Physical Device:
```bash
flutter run
```

---

## 🐛 Troubleshooting:

### Setup Admin Screen Tidak Muncul:
- Pastikan database Firestore kosong (belum ada collection 'users')
- Atau hapus semua user admin dari Firebase Console

### Error saat Buat Admin:
- Cek koneksi internet
- Pastikan Firebase sudah dikonfigurasi dengan benar
- Lihat console untuk error detail

### Admin Sudah Dibuat tapi Tidak Bisa Login:
- Pastikan email dan password yang dimasukkan benar
- Cek di Firebase Console → Authentication apakah user sudah terdaftar

---

## 📞 Support:

Jika ada masalah, cek file:
- `DOKUMENTASI.md` - Dokumentasi lengkap aplikasi
- Firebase Console - Untuk management user dan database

---

**Dibuat:** 5 November 2025
**Versi:** 1.0.0
