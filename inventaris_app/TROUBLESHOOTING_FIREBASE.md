# ⚠️ TROUBLESHOOTING - Error Firebase Configuration

## Error yang Muncul:
```
[firebase_auth/configuration-not-found] Error
```

## Penyebab:
Firebase belum terkonfigurasi dengan benar untuk platform Web.

## Solusi:

### Cara 1: Restart Aplikasi (Sudah Dilakukan)
1. Stop aplikasi yang sedang running (tekan `q` di terminal)
2. Run ulang aplikasi:
   ```bash
   flutter run -d chrome
   ```

### Cara 2: Cek Firebase Configuration
File `firebase_options.dart` harus sudah ter-generate dengan benar.

Jika masih error, lakukan:

```bash
cd c:\Users\ASUS\Desktop\Inventaris_app\inventaris_app
flutterfire configure
```

Pilih project: **inventaris-app-41a6d**
Pilih platform: **web, android** (space untuk select, enter untuk confirm)

### Cara 3: Verifikasi Firebase di Console

1. Buka Firebase Console: https://console.firebase.google.com
2. Pilih project **inventaris-app-41a6d**
3. Klik gear icon (⚙️) → Project settings
4. Scroll ke bawah ke "Your apps"
5. Pastikan ada app untuk **Web** dengan nama **inventaris_app (web)**

### Cara 4: Enable Authentication di Firebase

1. Di Firebase Console, buka menu **Authentication**
2. Klik tab **Sign-in method**
3. Klik **Email/Password**
4. Toggle **Enable** → Save

### Cara 5: Setup Firestore Database

1. Di Firebase Console, buka menu **Firestore Database**
2. Klik **Create database**
3. Pilih **Start in test mode** (untuk development)
4. Pilih location (asia-southeast2 untuk Indonesia)
5. Klik **Enable**

---

## Setelah Setup Selesai:

### Test Buat Admin:
1. Refresh Chrome (F5) atau restart aplikasi
2. Halaman Setup Admin (ungu) akan muncul
3. Isi form:
   - **Nama**: Fachri Aulia (atau nama Anda)
   - **Email**: asus@gmail.com (atau email yang Anda mau)
   - **Password**: ******** (minimal 6 karakter)
   - **Konfirmasi Password**: sama dengan password
4. Klik **BUAT AKUN ADMIN**

### Jika Berhasil:
- Muncul notifikasi hijau "Admin berhasil dibuat!"
- Otomatis redirect ke halaman Login
- Login dengan email dan password yang baru dibuat

### Jika Masih Error:
Cek Console di Chrome:
1. Tekan F12 (Developer Tools)
2. Klik tab **Console**
3. Lihat error message lengkap
4. Share error tersebut untuk troubleshooting lebih lanjut

---

## Quick Commands:

### Stop Aplikasi:
Tekan `q` di terminal PowerShell yang menjalankan Flutter

### Restart Aplikasi:
```bash
flutter run -d chrome
```

### Hot Reload (jika app masih running):
Tekan `r` di terminal

### Hot Restart (jika app masih running):
Tekan `R` di terminal (huruf besar)

---

## Status Saat Ini:

✅ Setup Admin Screen sudah dibuat
✅ Firebase sudah dikonfigurasi (firebase_options.dart)
✅ Aplikasi sudah running di Chrome
⏳ Menunggu Firebase Web SDK ter-load dengan benar

Silakan tunggu aplikasi selesai loading di Chrome, lalu coba buat akun admin lagi!
