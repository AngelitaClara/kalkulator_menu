# Panduan Sistem Multi-Usaha - Kalkulator Menu

## 📋 Ringkasan Fitur

Aplikasi Kalkulator Menu telah diubah menjadi sistem yang fleksibel untuk mendukung **berbagai jenis usaha**. Setiap pengguna dapat mendaftarkan usaha mereka sendiri dengan nama bisnis unik.

---

## 🎯 Fitur Utama

### 1. **Sistem Autentikasi Fleksibel**
- Login dengan email dan password
- Registrasi dengan **Nama Usaha** sebagai field utama
- Setiap user memiliki data bisnis sendiri

### 2. **Dynamic Branding**
Nama usaha yang didaftarkan akan tampil di:
- ✅ **AppBar** (header aplikasi)
- ✅ **Nota PDF** (struk pembayaran)
- ✅ **Dashboard**
- ✅ **Laporan Analitik**

#### Contoh:
```
User 1: "Kopi Nusantara"    → Aplikasi menampilkan "Kopi Nusantara"
User 2: "Bakso Mas Joko"    → Aplikasi menampilkan "Bakso Mas Joko"
User 3: "Warung Soto"       → Aplikasi menampilkan "Warung Soto"
```

### 3. **Database Multi-User**
Struktur database mendukung isolasi data per user:
- Menu setiap user terpisah (user_id)
- Riwayat pesanan terpisah (user_id)
- Laporan analitik per user

### 4. **Laporan & Analytics**
Akses melalui tab **"Laporan"** di bottom navigation bar:

#### a) **Statistik Ringkas (Summary Cards)**
- Total Pemasukan (revenue)
- Pajak yang terkumpul
- Omzet (gross sales)
- Jumlah Transaksi
- Menu Terlaris

#### b) **Grafik Visualisasi**
- **Line Chart**: Tren penjualan harian (7 hari terakhir)
- **Bar Chart**: 5 menu terlaris
- **Pie Chart**: Distribusi kategori produk

#### c) **Data Query**
Sistem secara otomatis menghitung:
- Penjualan per hari
- Total transaksi per hari
- Menu paling sering dibeli
- Omzet bulanan
- Statistik pajak

---

## 🔧 Struktur Database

### Tabel: `users`
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  role TEXT NOT NULL,
  business_name TEXT NOT NULL DEFAULT 'Kalkulator Menu',
  created_at TEXT NOT NULL
)
```

**Field Penting:**
- `id`: Identitas unik user
- `email`: Login email
- `password`: Password ter-hash (SHA256)
- `business_name`: **Nama usaha yang didaftarkan**
- `role`: 'kasir' atau 'admin' (untuk future expansion)

### Tabel: `menu`
```sql
CREATE TABLE menu (
  db_id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  id TEXT NOT NULL,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  category INTEGER NOT NULL,
  image_path TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id),
  UNIQUE(user_id, id)
)
```

**Penting:** 
- Setiap menu di-link ke `user_id`
- Kombinasi `user_id` + `id` harus unik
- Isolasi menu antar user otomatis

### Tabel: `order_history`
```sql
CREATE TABLE order_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  items TEXT NOT NULL,
  subtotal INTEGER NOT NULL,
  tax INTEGER NOT NULL,
  total INTEGER NOT NULL,
  order_date TEXT NOT NULL,
  customer_name TEXT,
  FOREIGN KEY (user_id) REFERENCES users(id)
)
```

**Penting:**
- Setiap order di-link ke `user_id`
- Data transaksi terisolasi per user
- Query otomatis filter berdasarkan `user_id`

---

## 👤 State Management

### Menggunakan: `Provider` Package

#### Kelas: `ActiveUserProvider` (`lib/providers/active_user_provider.dart`)

```dart
class ActiveUserProvider extends ChangeNotifier {
  User? _user;

  User? get user => _user;
  int? get userId => _user?.id;
  String? get email => _user?.email;
  String? get role => _user?.role;
  String get businessName => _user?.businessName ?? 'Kalkulator Menu';
  bool get isLoggedIn => _user != null;

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void clear() {
    _user = null;
    notifyListeners();
  }
}
```

#### Cara Menggunakan:
```dart
// Membaca businessName di Widget
Consumer<ActiveUserProvider>(
  builder: (context, provider, _) {
    return Text(provider.businessName);
  },
);

// Atau menggunakan context.read()
final businessName = context.read<ActiveUserProvider>().businessName;
```

---

## 📱 Halaman-Halaman Aplikasi

### 1. **Login Page** (`lib/pages/login_page.dart`)
- Input: Email & Password
- Validasi input
- Menampilkan error jika login gagal
- Link ke halaman Register

### 2. **Register Page** (bagian dari `login_page.dart`)
- Input: Nama Usaha, Email, Password, Confirm Password
- Validasi email
- Validasi password minimal 6 karakter
- Menyimpan user baru ke database
- **Penting**: business_name diinput saat register

### 3. **Cafe Menu Page** (`lib/pages/cafe_menu_page.dart`)
- Grid menu dengan kategori filter
- Add/Remove item dari keranjang
- Tampil counter jumlah item

### 4. **Order Page** (`lib/pages/order_page.dart`)
- Review pesanan
- Tampil subtotal, pajak (10%), total
- Tombol Checkout untuk cetak PDF
- Tombol Reset untuk clear order

### 5. **History Page** (`lib/pages/history_page.dart`)
- Daftar riwayat pesanan
- Tampil detail item dan harga
- Terurut dari pesanan terbaru

### 6. **Analytics Page (LAPORAN)** (`lib/pages/analytics_page.dart`)
- **Summary Cards**: Total pemasukan, pajak, omzet, transaksi, best seller
- **Line Chart**: Tren penjualan 7 hari
- **Bar Chart**: 5 menu terlaris
- **Pie Chart**: Distribusi kategori
- Refresh otomatis

### 7. **Menu Management Page** (`lib/pages/menu_management_page.dart`)
- Manage menu items
- Add, edit, delete menu
- Preview menu dengan image

---

## 📊 Analytics & Report Service

### Kelas: `ReportService` (`lib/services/report_service.dart`)

#### Query Utama:

**1. Daily Sales (7 hari terakhir)**
```dart
Future<List<SalesPoint>> getDailySales({int? userId, int days = 7})
```
Mengembalikan: Label, sales, tax, transactions per hari

**2. Monthly Sales (6 bulan)**
```dart
Future<List<SalesPoint>> getMonthlySales({int? userId, int months = 6})
```
Mengembalikan: Penjualan per bulan

**3. Top Menus (5 terlaris)**
```dart
Future<List<TopMenuStat>> getTopMenus({int? userId, int limit = 5})
```
Mengembalikan: Nama menu, quantity, revenue

**4. Category Statistics**
```dart
Future<List<CategoryStat>> getCategoryStats({int? userId})
```
Mengembalikan: Nama kategori, quantity, revenue

**5. Summary (Ringkasan)**
```dart
Future<AnalyticsSummary> getSummary({int? userId})
```
Mengembalikan: Total revenue, tax, gross sales, transaction count, best seller

---

## 🔐 Security

### Password Hashing
- Menggunakan: SHA256 (crypto package)
- Password di-hash sebelum disimpan di database
- Login verify dengan hash comparison

```dart
String _hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}
```

---

## 📄 PDF Nota/Struk

Format nota otomatis menampilkan:
- **Nama Usaha** (dynamic dari user login)
- Tanggal & Waktu transaksi
- Detail item (nama, qty, harga)
- Subtotal
- Pajak (10%)
- **Total**
- Footer: "Terima Kasih Atas Kunjungan Anda"

### File: `lib/app.dart` - `_generateAndPrintPdf()`

```dart
pdf.addPage(
  pw.Page(
    build: (pw.Context context) {
      return pw.Column(
        children: [
          pw.Center(
            child: pw.Text(
              _businessName.toUpperCase(),  // ← Dynamic business name
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          // ... items, total, etc
        ],
      );
    },
  ),
);
```

---

## 🎨 UI/UX Theme

### Color Palette (Elegant Brown)
- **Dark Background**: `#120D0B`
- **Header**: `#1A120E`
- **Accent Gold**: `#E5C97B`
- **Text Secondary**: `#A79B8D`

### Typography
- Title: 24px, Bold, Gold
- Subtitle: 18px, Secondary Text
- Body: 14px-16px, Gray

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  intl: ^0.20.2              # Localization & date formatting
  pdf: ^3.10.8               # PDF generation
  printing: ^5.11.1          # Print & PDF preview
  sqflite: ^2.3.0            # SQLite database
  path: ^1.8.3               # Path utilities
  crypto: ^3.0.3             # SHA256 hashing
  fl_chart: ^1.1.1           # Charts (line, bar, pie)
  provider: ^6.1.5           # State management
```

---

## 🚀 Workflow Penggunaan

### 1. **First Time User**
```
1. Launch App → Login Page
2. Click "Daftar di sini" → Register Page
3. Input: Nama Usaha, Email, Password
4. Click Daftar → Akun dibuat
5. Click Login dengan email/password yang baru
6. Navigate ke Menu Page
```

### 2. **Daily Operation**
```
1. Login dengan email/password
2. Dashboard menampilkan: "[Nama Usaha] - Kalkulator Menu"
3. Pilih Menu → Add to Cart
4. Navigate ke Pesanan → Review & Checkout
5. Click Bayar → Nota PDF dicetak
6. Data otomatis tersimpan di History & Analytics
```

### 3. **Analytics Review**
```
1. Navigate ke tab "Laporan" (Analytics tab)
2. View Summary Cards (revenue, tax, etc)
3. View Charts (sales trend, top menu, category distribution)
4. Data otomatis di-filter untuk user yang login
```

---

## 🔍 Multi-User Isolation

### Bagaimana Data Terisolasi?

1. **Login**: Sistem identify user dari email
2. **Set Provider**: `ActiveUserProvider.setUser(user)` dengan user.id
3. **Load Data**: Setiap query database filter dengan `WHERE user_id = ?`
4. **Display**: AppBar, Charts, History hanya tampil data user aktif
5. **PDF**: Nota menggunakan businessName dari user aktif

### Contoh Query Filtering:
```dart
// Menu items untuk user tertentu
Future<List<MenuItem>> getAllMenuItems({int? userId}) async {
  final result = await db.query(
    'menu',
    where: userId == null ? null : 'user_id = ?',
    whereArgs: userId == null ? null : [userId],
  );
  return result.map((map) => MenuItem.fromMap(map)).toList();
}

// Order history untuk user tertentu
Future<List<OrderHistory>> getOrderHistory({int? userId}) async {
  final result = await db.query(
    'order_history',
    where: userId == null ? null : 'user_id = ?',
    whereArgs: userId == null ? null : [userId],
  );
  return result.map((map) => OrderHistory.fromMap(map)).toList();
}
```

---

## 📋 Testing Multi-User

### Test Case 1: Register Dua User Berbeda
```
User A:
- Email: kopi@example.com
- Business: Kopi Nusantara

User B:
- Email: bakso@example.com
- Business: Bakso Mas Joko

Hasil: Masing-masing user punya data terpisah
```

### Test Case 2: Verify Branding
```
1. Login sebagai User A (Kopi Nusantara)
   → AppBar: "Kopi Nusantara"
   → Analytics: Data Kopi Nusantara saja
   
2. Logout → Login sebagai User B (Bakso Mas Joko)
   → AppBar: "Bakso Mas Joko"
   → Analytics: Data Bakso Mas Joko saja
```

### Test Case 3: PDF Generation
```
1. Login sebagai User A
2. Buat order → Cetak nota
   → Nota header: "KOPI NUSANTARA"
   
3. Logout → Login User B
4. Buat order → Cetak nota
   → Nota header: "BAKSO MAS JOKO"
```

---

## 📞 Support & Future Enhancement

### Fitur yang Bisa Ditambahkan:
- [ ] Multi-location support (cabang)
- [ ] Employee management per location
- [ ] Advanced inventory tracking
- [ ] Email/SMS reminders
- [ ] Mobile app sync
- [ ] Cloud backup
- [ ] Receipt customization per business
- [ ] Advanced tax configurations
- [ ] Multi-currency support

---

## 📝 Catatan Penting

1. **Database Version**: Setiap upgrade perlu attention pada migration
2. **Password Security**: Always hash password sebelum store
3. **User Session**: Logout akan clear semua user data dari provider
4. **Business Name**: Max 100 characters, no special characters
5. **Email Validation**: Email harus unique di database

---

## 🎓 Kesimpulan

Sistem ini telah dioptimalkan untuk:
- ✅ Multi-user dengan data isolation
- ✅ Dynamic branding per business
- ✅ Comprehensive analytics per user
- ✅ Secure authentication
- ✅ Clean state management dengan Provider
- ✅ Professional UI/UX dengan elegant brown theme

Setiap user dapat menjalankan aplikasi sesuai dengan branding dan kebutuhan bisnis mereka sendiri! 🎉
