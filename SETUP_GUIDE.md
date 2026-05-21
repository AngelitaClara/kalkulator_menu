# Setup Guide - Fitur Baru Kopi Nusantara

## ✅ Fitur yang Sudah Ditambahkan

### 1. **Login & Authentication**
- ✅ Login page dengan email dan password
- ✅ Register page untuk membuat akun kasir
- ✅ Database SQLite untuk menyimpan user credentials
- ✅ Password hashing menggunakan SHA-256
- ✅ Session management dengan logout button

### 2. **Database Integration**
- ✅ SQLite database untuk user dan order history
- ✅ User model dengan email, password, role
- ✅ OrderHistory model untuk menyimpan semua transaksi
- ✅ Database Helper untuk CRUD operations
- ✅ Auth Service untuk login/register

### 3. **Riwayat Pembelian**
- ✅ Setiap transaksi otomatis disimpan ke database
- ✅ History page menampilkan semua transaksi dengan detail
- ✅ Data tersimpan secara persistent

### 4. **Menu Items dengan Gambar (Partial)**
- ✅ Support untuk menampilkan gambar di menu items
- ✅ Fallback ke icon jika gambar tidak ditemukan
- ✅ Asset folder sudah dibuat: `assets/images/menu/`
- ⚠️ **Gambar perlu ditambahkan secara manual** (lihat instruksi di bawah)

---

## 📋 Langkah Setup Berikutnya

### 1. **Menambahkan Gambar Menu Items**

Anda perlu menambahkan file gambar ke folder `assets/images/menu/`. 

**File gambar yang diperlukan:**

**Kopi (6 gambar):**
- `espresso.png`
- `latte.png`
- `cappuccino.png`
- `americano.png`
- `mocha.png`
- `affogato.png`

**Non-Kopi (4 gambar):**
- `matcha.png`
- `hot_chocolate.png`
- `thai_tea.png`
- `oreo_shake.png`

**Makanan (4 gambar):**
- `croissant.png`
- `pancake.png`
- `sandwich.png`
- `waffle.png`

**Snack (4 gambar):**
- `fries.png`
- `nuggets.png`
- `brownies.png`
- `cheesecake.png`

**Spesifikasi Gambar:**
- Format: PNG dengan background transparan (recommended)
- Ukuran: Minimal 200x200 pixel (300x300 lebih baik)
- Resolusi: 96 DPI atau lebih tinggi
- Lokasi folder: `assets/images/menu/`

### 2. **Test Login**

Saat pertama kali aplikasi dijalankan:

1. Aplikasi akan menampilkan halaman Login
2. Klik "Daftar di sini" untuk membuat akun admin
3. Isi email dan password
4. Klik "Daftar"
5. Setelah berhasil, kembali ke halaman login
6. Masukkan email dan password yang baru dibuat
7. Jika berhasil, Anda akan masuk ke aplikasi

### 3. **Database Location**

Database disimpan di:
- **Android**: `/data/data/[package_name]/databases/cafe_app.db`
- **iOS**: Di app Documents directory
- **Windows**: Biasanya di user's AppData folder

Untuk clear database, uninstall dan reinstall aplikasi.

---

## 🗄️ Database Schema

### Tabel: `users`
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  role TEXT NOT NULL,
  created_at TEXT NOT NULL
);
```

### Tabel: `order_history`
```sql
CREATE TABLE order_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  items TEXT NOT NULL,        -- JSON format
  subtotal INTEGER NOT NULL,
  tax INTEGER NOT NULL,
  total INTEGER NOT NULL,
  order_date TEXT NOT NULL,
  customer_name TEXT
);
```

---

## 🔧 Feature Details

### Login & Registration
- Login page: Email + Password
- Register page: Email + Password + Confirm Password
- Role selection saat register (default: kasir)
- Email validation
- Password minimal 6 karakter
- Password hashing untuk keamanan

### Order History
- Otomatis disimpan setiap kali checkout
- Menyimpan: items (JSON), subtotal, tax, total, order date
- Tampilkan di History page dengan format yang rapi
- Sorted dari yang paling baru

### Menu Images
- Setiap menu item bisa punya gambar
- Fallback ke icon jika gambar tidak ada
- Path: `assets/images/menu/{item_id}.png`
- Ditampilkan di menu card (50x50 pixels)

### User Info & Logout
- AppBar menampilkan email user yang login
- Logout button di top right AppBar
- Konfirmasi sebelum logout
- Cart di-reset setelah logout

---

## 🚀 Menjalankan Aplikasi

```bash
cd c:\src\KalkulatorMenu\flutter_application_1
flutter run
```

---

## 📝 Testing Checklist

- [ ] Aplikasi menampilkan login page saat pertama kali
- [ ] Bisa register akun baru dengan email & password
- [ ] Bisa login dengan akun yang baru dibuat
- [ ] Email user ditampilkan di AppBar
- [ ] Menu page menampilkan items dengan fallback icons
- [ ] Bisa menambah item ke cart
- [ ] Bisa checkout dan nota dicetak
- [ ] Order history tersimpan di database
- [ ] History page menampilkan semua transaksi
- [ ] Bisa logout dan kembali ke login page
- [ ] Database persistent (data tidak hilang saat restart)

---

## 🎨 Catatan untuk Gambar

Jika Anda ingin menggunakan gambar dari internet:
1. Download gambar yang sesuai
2. Rename dengan nama item yang sesuai
3. Simpan di `assets/images/menu/`

Atau bisa menggunakan tool design seperti Canva, Figma, atau even simpler tools untuk membuat gambar ikon menu.

---

## 📦 Dependencies Yang Ditambahkan

```yaml
sqflite: ^2.3.0    # Database
path: ^1.8.3       # Path management
crypto: ^3.0.3     # Password hashing
```

---

## 🐛 Troubleshooting

### Gambar tidak muncul
- Pastikan nama file sesuai dengan path di `menu_data.dart`
- Format harus PNG
- Path harus relative dari root project: `assets/images/menu/filename.png`

### Login gagal
- Pastikan email & password benar
- Pastikan akun sudah didaftar
- Cek database ada (auto-created saat pertama run)

### Database error
- Delete app dan reinstall
- Atau gunakan browser DevTools untuk clear database

---

## 📞 Support

Semua file sudah terbuat dan terintegrasi. Yang perlu dilakukan:
1. Tambahkan gambar ke folder `assets/images/menu/`
2. Run aplikasi: `flutter run`
3. Test sesuai checklist di atas

Happy coding! ☕

