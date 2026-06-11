# Perbaikan dan Troubleshooting Guide

## 🔧 Apa yang Sudah Diperbaiki

### 1. Error "Database error saving new user"
**Masalah:** Saat register, user profile gagal tersimpan di tabel `users`
**Perbaikan:**
- ✅ Improved error handling di `_syncUserProfile()` dengan insert/update logic yang lebih robust
- ✅ Added better error messages untuk diagnosa masalah
- ✅ Jangan gagal registration kalau profile sync error - user tetap bisa login

### 2. Menu tidak muncul setelah ditambah
**Masalah:** Success notification muncul tapi menu item tidak terlihat di list
**Perbaikan:**
- ✅ Added validation untuk userId (check tidak kosong)
- ✅ Added detailed logging untuk debug
- ✅ Better error handling di getAllMenuItems() - return empty list daripada throw error
- ✅ Improved menu refresh logic setelah insert

### 3. Rate limiting issue
**Masalah:** Masih dapat error rate limit padahal sudah tunggu lama
**Perbaikan:**
- ✅ Better rate limit error messages
- ✅ Improved error detection untuk rate limit vs other errors
- ✅ Added cooldown timer di register button (60 detik setelah rate limit)

### 4. Logging dan Debugging
- ✅ Ditambahkan print statements di key points:
  - Login success → userId yang diset
  - Menu loading → userId dan jumlah items yang dimuat
  - Menu insert → userId dan item ID yang disimpan
- ✅ Better error messages yang lebih spesifik

## ✅ Checklist Supabase Setup

Pastikan semua sudah dikonfigurasi di Supabase:

### Tables
- [ ] Tabel `users` sudah ada dengan struktur:
  ```
  id (UUID) - primary key, references auth.users
  email (TEXT) - unique
  role (TEXT)
  business_name (TEXT)
  created_at, updated_at (TIMESTAMP)
  ```

- [ ] Tabel `menu_items` sudah ada:
  ```
  id (TEXT) - primary key
  user_id (UUID) - references users
  name, price, category, image_path (TEXT)
  created_at, updated_at (TIMESTAMP)
  ```

- [ ] Tabel `categories` sudah ada
- [ ] Tabel `order_history` sudah ada

### RLS (Row Level Security) Policies
- [ ] RLS **enabled** untuk semua tabel
- [ ] Users table: User bisa SELECT/INSERT/UPDATE own profile
- [ ] Menu items: User bisa SELECT/INSERT/UPDATE/DELETE own items
- [ ] Order history: User bisa SELECT/INSERT own orders

### Auth Settings
- [ ] Email confirmation: **DISABLED** (untuk development)
- [ ] Password required: **YES**

### Storage
- [ ] Bucket `menu-images` dibuat dan set **PUBLIC**

## 🚀 Langkah Testing Lengkap

### 1. Register Account Baru
```
1. Buka app → Klik "Daftar di sini"
2. Isi form:
   - Business Name: "Toko Saya"
   - Email: "test@example.com"
   - Password: "password123"
   - Role: "kasir"
3. Klik Daftar
```
**Expected Result:**
- ✅ Notif sukses "Akun berhasil dibuat"
- ✅ Redirect ke login page
- ✅ Cek Supabase: Users table harus ada record baru

### 2. Login dengan Akun Baru
```
1. Input email & password yang baru dibuat
2. Klik Login
```
**Expected Result:**
- ✅ Login berhasil
- ✅ Redirect ke Menu Cafe page (home)
- ✅ Console log: "Login successful for userId: [UUID]"

### 3. Tambah Menu Item
```
1. Klik Settings → Menu Management
2. Klik "+" button
3. Isi form:
   - Nama: "Kopi Espresso"
   - Harga: "35000"
   - Kategori: "Kopi"
4. Klik Simpan
```
**Expected Result:**
- ✅ Notif "Menu berhasil ditambah"
- ✅ Menu item muncul di list
- ✅ Console log: "Inserting menu item: ... userId: [UUID]"
- ✅ Cek Supabase: menu_items table ada record baru

### 4. Lihat Menu di Cafe Menu
```
1. Klik "Menu Cafe" di bottom
2. Lihat list menu
```
**Expected Result:**
- ✅ Menu item yang baru ditambah harus visible
- ✅ Bisa tambah ke cart
- ✅ Bisa checkout

## 🔍 Debugging: Jika Masih Error

### Buka Flutter Debug Console
```bash
flutter run -v
```
Ini akan show detailed logs termasuk console prints

### Check Supabase Logs
1. Buka Supabase Dashboard
2. Top right → Logs
3. Cari error messages dari operations terakhir

### Common Errors & Solutions

| Error | Solusi |
|-------|--------|
| "Users can create menu items" | Pastikan RLS policy untuk INSERT menggunakan `auth.uid() = user_id` |
| "relation 'users' does not exist" | Create users table dulu |
| "duplicate key value violates unique constraint" | Email sudah terdaftar, gunakan email baru |
| "JWT expired" | Logout dan login lagi |
| "Rate limit exceeded" | Tunggu 15 menit atau ganti IP/VPN |

## 📋 File Penting untuk Referensi

- **SUPABASE_SETUP.md** - Syntax lengkap untuk create tables & RLS policies
- **lib/services/supabase/supabase_auth_service.dart** - Logika register/login
- **lib/services/supabase/supabase_menu_service.dart** - Logika menu CRUD
- **lib/app.dart** - Logika loading data setelah login

## 🎯 Next Steps Jika Masih Error

1. Bagikan console logs dari `flutter run -v` 
2. Bagikan error messages dari Supabase dashboard logs
3. Confirm bahwa semua tables sudah dibuat di Supabase
4. Confirm bahwa semua RLS policies sudah diaktifkan
5. Try temporarily disabling RLS untuk test (NOT recommended untuk production)

## 📞 Quick Commands untuk Reset

```bash
# Clear app cache
flutter clean

# Fresh build
flutter pub get

# Run dengan verbose logging
flutter run -v

# Build APK
flutter build apk --no-build-name
```
