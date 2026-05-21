# 🚀 Quick Start Guide

## Setup Cepat (5 Menit)

### 1️⃣ Install Dependencies (1 menit)
```bash
cd c:\src\KalkulatorMenu\flutter_application_1
flutter pub get
```

### 2️⃣ Tambah Gambar (3 menit) - OPSIONAL
Jika ingin menambahkan gambar menu:
1. Siapkan 18 file PNG (200x200px)
2. Letakkan di `assets/images/menu/`
3. Nama file harus sesuai list di `SETUP_GUIDE.md`

**TANPA gambar pun app tetap berjalan dengan fallback icons!**

### 3️⃣ Jalankan Aplikasi (1 menit)
```bash
flutter run
```

---

## 🔑 Credentials untuk Test

Belum ada user? Buat sendiri saat pertama kali:
1. Klik "Daftar di sini" di login page
2. Isi form dengan:
   - Email: `kasir@test.com`
   - Password: `123456`
   - Konfirmasi: `123456`
3. Klik Daftar
4. Kembali ke login dan masukkan credentials tersebut

---

## 📊 Testing Flow

1. **Login** → Masukkan email & password
2. **Menu Page** → Lihat menu items (dengan icon, atau gambar jika ada)
3. **Add Items** → Tambah item ke cart
4. **Order Page** → Review pesanan & checkout
5. **Print Receipt** → Nota dicetak & order disimpan
6. **History Page** → Lihat order history dari database
7. **Logout** → Exit aplikasi

---

## 📁 File Penting

| File | Fungsi |
|------|--------|
| `lib/pages/login_page.dart` | UI Login & Register |
| `lib/app.dart` | Main app dengan auth flow |
| `lib/services/auth_service.dart` | Login/register logic |
| `lib/services/database_helper.dart` | Database operations |
| `lib/pages/history_page.dart` | Tampil order history |
| `assets/images/menu/` | Folder untuk gambar menu |

---

## ✅ Verification Checklist

Setelah jalankan `flutter run`, cek:
- [ ] Login page muncul saat pertama kali
- [ ] Bisa register akun baru
- [ ] Bisa login dengan akun yang dibuat
- [ ] User email tampil di top AppBar
- [ ] Bisa navigate ke semua 3 tab (Menu, Pesanan, Riwayat)
- [ ] Checkout menyimpan order ke history
- [ ] History page menampilkan order dengan detail
- [ ] Logout button berfungsi

---

## 🐛 Jika Ada Masalah

### Build Error
```bash
flutter clean
flutter pub get
flutter run
```

### Database Error
Uninstall app dan install ulang (database auto-create)

### Image Not Showing
Gambar opsional - gunakan fallback icons

---

## 📚 Dokumentasi

- `SETUP_GUIDE.md` - Setup lengkap
- `IMPLEMENTATION_SUMMARY.md` - Detail implementasi
- `assets/images/menu/README.md` - Spesifikasi gambar

---

## 🎯 Fitur yang Sudah Ada

✅ Login & Register
✅ Database untuk user & order history
✅ Menu dengan fallback ke gambar
✅ Order history persistent
✅ User info di AppBar
✅ Logout functionality

---

**Selesai! Tinggal jalankan `flutter run` dan testing.** 🎉

