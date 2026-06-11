# Quick Start: Supabase Setup untuk Kalkulator Menu

Panduan cepat untuk setup dan menjalankan aplikasi dengan Supabase backend.

---

## 📋 Prerequisites

1. **Flutter SDK** sudah terinstall
2. **Git** (opsional, untuk pull project)
3. **Email** untuk daftar Supabase (opsional, jika butuh verifikasi)

---

## 🚀 Step-by-Step Setup

### Step 1: Setup Supabase Project (5 menit)

1. **Buka** https://supabase.com
2. **Sign up** dengan email atau GitHub
3. **Klik** "New Project"
4. **Isi form:**
   - Name: `kalkulator-menu`
   - Database Password: `YourSecurePassword123!` (simpan baik-baik!)
   - Region: Pilih yang terdekat (Singapore untuk Indonesia)
5. **Tunggu** project selesai dibuat (1-2 menit)

### Step 2: Buat Database Tables

1. **Di Supabase dashboard**, buka menu **"SQL Editor"** di sidebar kiri
2. **Klik** "New Query"
3. **Copy** script SQL dari file `SUPABASE_SETUP.md` (bagian "Setup Database Tables")
4. **Paste** ke SQL editor
5. **Klik** "Run" dan tunggu hingga success

> Jika ada error seperti "bucket already exists", abaikan, artinya sudah ada.

### Step 3: Configure API & RLS Settings

**IMPORTANT: 3 security settings harus dikonfigurasi:**

1. **Di Supabase**, buka **"Settings"** → **"API"**
2. **Enable Data API** (toggle ON)
   - Ini untuk REST API autogeneration
3. **Disable "Automatically expose new tables"** (toggle OFF)
   - Lebih aman, kamu kontrol manual
4. **Enable "Enable automatic RLS"** (toggle ON)
   - Default-deny approach untuk security
5. **Klik "Save"**

> Skip langkah ini = missing API access atau security issues

### Step 4: Setup Storage Bucket

Bucket `menu-images` sudah dibuat dari SQL script. Verifikasi RLS policy:

1. **Di Supabase**, buka **"Storage"** di sidebar
2. **Klik** pada bucket `menu-images`
3. **Buka tab** "Policies"
4. **Pastikan ada 2 policies:**
   - `Public Access` - untuk SELECT
   - `Authenticated can upload` - untuk INSERT
5. Jika tidak ada, SQL script sudah membuat otomatis

### Step 5: Dapatkan Credentials

1. **Di Supabase**, buka **"Settings"** → **"API"**
2. **Copy 2 nilai ini:**
   - **Project URL** (contoh: `https://abcdefghij.supabase.co`)
   - **anon public key** (dimulai dengan `eyJhbGc...`)
3. **Simpan di tempat aman** (notepad sementara)

### Step 6: Update Flutter Config

1. **Buka file** `lib/config/supabase_config.dart`
2. **Ganti:**
   ```dart
   const String SUPABASE_URL = 'YOUR_SUPABASE_URL_HERE';
   const String SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY_HERE';
   ```
   
   **Menjadi:**
   ```dart
   const String SUPABASE_URL = 'https://abcdefghij.supabase.co';
   const String SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
   ```

3. **Simpan file** (Ctrl+S)

### Step 7: Install Dependencies

1. **Buka terminal** di folder project
2. **Jalankan:**
   ```bash
   flutter pub get
   ```
3. **Tunggu** hingga semua dependensi terinstall (2-3 menit)

### Step 8: Run Project

1. **Pastikan emulator/device sudah siap:**
   ```bash
   flutter devices
   ```
   
   Jika ada device/emulator yang listed, lanjut.

2. **Jalankan app:**
   ```bash
   flutter run
   ```

3. **Tunggu app launch** (bisa 2-5 menit untuk first run)

---

## ✅ Testing

Setelah app running, test fitur berikut:

### Test 1: Register User
1. Klik **"Daftar di sini"** di login page
2. Isi:
   - Nama Usaha: `Kopi Nusantara`
   - Email: `kasir1@example.com`
   - Password: `password123`
   - Confirm Password: `password123`
3. Klik **"Daftar"**
4. Jika sukses, popup "Akun berhasil dibuat"

### Test 2: Login
1. Setelah daftar, login dengan email dan password yang sama
2. Jika berhasil, akan masuk ke halaman utama

### Test 3: Add Menu
1. Buka tab **"Manajemen Menu"** (icon folder)
2. Klik **"+"** untuk tambah menu
3. Isi:
   - Nama: `Kopi Arabika`
   - Harga: `15000`
   - Kategori: `Kopi`
4. (Opsional) Upload foto
5. Klik **"Simpan"**
6. Jika berhasil, menu muncul di list

### Test 4: Make Order
1. Buka tab **"Pesanan"** (icon shopping cart)
2. Klik salah satu menu untuk add ke cart
3. Adjust quantity
4. Klik **"Proses Pesanan"**
5. Jika sukses, order tercatat di history

### Test 5: Check History
1. Buka tab **"History"** (icon clock)
2. Pastikan order yang baru dibuat tampil

---

## 🐛 Troubleshooting

### Error: "PlatformException(sign_up failed, Exception: JSON.parse: Expecting value: line 1 column 1)"
**Solusi:**
- Pastikan SUPABASE_URL benar (copy dari Settings > API)
- Pastikan SUPABASE_ANON_KEY benar dan tidak ada trailing space
- Check internet connection

### Error: "Connection timeout"
**Solusi:**
- Check internet connection
- Pastikan URL format benar: `https://...supabase.co`
- Try `flutter clean` kemudian `flutter run` lagi

### Error: "No internet" di emulator
**Solusi:**
- Untuk Android emulator: jalankan dengan flag:
  ```bash
  flutter run -d emulator-5554
  ```
- Atau gunakan device fisik

### Login berhasil tapi menu tidak muncul
**Solusi:**
- Check database sudah punya data menu items
- Buka Supabase dashboard → Table `menu_items`
- Pastikan ada rows dengan `user_id` yang match dengan user yang login

### Upload foto error
**Solusi:**
- Check bucket `menu-images` sudah ada di Storage
- Check RLS policies di Storage > Policies
- Pastikan file size tidak > 10 MB

---

## 📝 File Structure

Setelah setup, struktur project:

```
lib/
├── config/
│   └── supabase_config.dart         ← Credentials di sini
├── services/
│   └── supabase/
│       ├── supabase_auth_service.dart    ← Auth logic
│       ├── supabase_menu_service.dart    ← Menu CRUD
│       ├── supabase_order_service.dart   ← Order logic
│       ├── supabase_storage_service.dart ← File upload
│       └── supabase_services.dart        ← Main service
├── pages/
│   ├── login_page.dart              ← Updated untuk Supabase
│   ├── cafe_menu_page.dart          ← Load menu dari Supabase
│   ├── menu_management_page.dart    ← CRUD menu
│   └── ... (pages lain)
└── main.dart                        ← Initialized Supabase
```

---

## 🔒 Security Notes

- **Never commit** credentials ke git. Gunakan environment variables di production.
- **JWT token** di Supabase sudah aman.
- Password hashing handle otomatis oleh Supabase.

---

## 📚 Referensi

- Supabase Docs: https://supabase.com/docs
- Flutter + Supabase: https://supabase.com/docs/guides/auth/auth-flutter
- Supabase Storage: https://supabase.com/docs/guides/storage/quickstart

---

## 🎯 Next Steps

1. ✅ Setup Supabase project
2. ✅ Create database tables
3. ✅ Update Flutter config
4. ✅ Run dan test aplikasi
5. 🔄 (Opsional) Setup offline mode dengan local cache
6. 🔄 (Opsional) Deploy ke production

---

**Selamat! Aplikasi Anda sekarang connected ke Supabase backend.** 🎉

Jika ada pertanyaan atau error, cek `SUPABASE_SETUP.md` untuk detail lebih lanjut.
