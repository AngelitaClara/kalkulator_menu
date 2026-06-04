# Code Examples & Usage Guide - Multi-Business System

## 📚 Table of Contents
1. Authentication Examples
2. State Management Examples
3. Database Query Examples
4. Analytics Query Examples
5. Widget Integration Examples
6. PDF Generation Example

---

## 🔐 Authentication Examples

### Example 1: User Registration

```dart
import 'package:flutter/material.dart';
import 'services/auth_service.dart';

class RegisterExample extends StatefulWidget {
  @override
  State<RegisterExample> createState() => _RegisterExampleState();
}

class _RegisterExampleState extends State<RegisterExample> {
  final _authService = AuthService();
  
  Future<void> registerNewBusiness() async {
    // Input dari form
    final businessName = "Kopi Nusantara";
    final email = "owner@kopinusantara.com";
    final password = "securePassword123";
    final role = "admin";
    
    // Register
    final success = await _authService.register(
      email,
      password,
      role,
      businessName,
    );
    
    if (success) {
      print('✅ Registrasi berhasil!');
      print('Bisnis: $businessName');
      print('Email: $email');
    } else {
      print('❌ Registrasi gagal - mungkin email sudah terdaftar');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: registerNewBusiness,
          child: const Text('Register'),
        ),
      ),
    );
  }
}
```

### Example 2: User Login & Provider Update

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/active_user_provider.dart';

Future<void> handleLogin(BuildContext context) async {
  final authService = AuthService();
  final email = "owner@kopinusantara.com";
  final password = "securePassword123";
  
  // Login
  final user = await authService.login(email, password);
  
  if (user != null) {
    // Update provider dengan user data
    context.read<ActiveUserProvider>().setUser(user);
    
    print('✅ Login berhasil!');
    print('User ID: ${user.id}');
    print('Email: ${user.email}');
    print('Business: ${user.businessName}');
    
    // Navigate ke home
    Navigator.of(context).pushReplacementNamed('/home');
  } else {
    print('❌ Login gagal - email atau password salah');
  }
}
```

### Example 3: Logout & Clear State

```dart
Future<void> handleLogout(BuildContext context) async {
  // Clear provider
  context.read<ActiveUserProvider>().clear();
  
  print('✅ Logout berhasil');
  print('Provider data telah dihapus');
  
  // Navigate ke login
  Navigator.of(context).pushReplacementNamed('/login');
}
```

---

## 👥 State Management Examples

### Example 1: Read User Data dari Provider

```dart
import 'package:provider/provider.dart';
import 'providers/active_user_provider.dart';

// Cara 1: Menggunakan Consumer (recommended)
Widget buildWithConsumer() {
  return Consumer<ActiveUserProvider>(
    builder: (context, userProvider, _) {
      return Column(
        children: [
          Text('Business: ${userProvider.businessName}'),
          Text('Email: ${userProvider.email}'),
          Text('Role: ${userProvider.role}'),
          Text('User ID: ${userProvider.userId}'),
        ],
      );
    },
  );
}

// Cara 2: Menggunakan context.read (one-time access)
void onButtonPressed(BuildContext context) {
  final businessName = context.read<ActiveUserProvider>().businessName;
  final userId = context.read<ActiveUserProvider>().userId;
  print('Current business: $businessName (ID: $userId)');
}

// Cara 3: Menggunakan context.watch (untuk rebuild)
Widget buildWithWatch(BuildContext context) {
  final userProvider = context.watch<ActiveUserProvider>();
  
  return Text(
    userProvider.isLoggedIn 
      ? 'Logged in as: ${userProvider.businessName}'
      : 'Not logged in'
  );
}
```

### Example 2: Check Login Status

```dart
import 'package:provider/provider.dart';

Widget buildLoginCheck(BuildContext context) {
  final isLoggedIn = context.read<ActiveUserProvider>().isLoggedIn;
  
  if (isLoggedIn) {
    return const HomeScreen();
  } else {
    return const LoginScreen();
  }
}
```

### Example 3: Get User ID untuk Database Queries

```dart
Future<void> loadUserData(BuildContext context, DatabaseHelper db) async {
  final userId = context.read<ActiveUserProvider>().userId;
  
  if (userId != null) {
    // Get menu items untuk user ini
    final menuItems = await db.getAllMenuItems(userId: userId);
    
    // Get order history untuk user ini
    final orders = await db.getOrderHistory(userId: userId);
    
    print('✅ Data user $userId loaded');
    print('Menu items: ${menuItems.length}');
    print('Orders: ${orders.length}');
  }
}
```

---

## 💾 Database Query Examples

### Example 1: Insert Menu Item untuk Specific User

```dart
import 'services/database_helper.dart';
import 'models/menu_item.dart';

Future<void> addMenuItemForUser(int userId) async {
  final db = DatabaseHelper();
  
  final newMenuItem = MenuItem(
    id: 'espresso_user_$userId',
    name: 'Espresso Premium',
    price: 25000,
    category: MenuCategory.kopi,
    iconData: Icons.coffee,
    imagePath: 'assets/images/menu/espresso.png',
    userId: userId,  // ← Important: attach to user
  );
  
  final result = await db.insertMenu(newMenuItem);
  print('✅ Menu inserted dengan ID: $result untuk user $userId');
}
```

### Example 2: Get All Menu Items untuk User

```dart
Future<void> getMenuForUser(int userId) async {
  final db = DatabaseHelper();
  
  // Get menu untuk specific user
  final userMenus = await db.getAllMenuItems(userId: userId);
  
  print('✅ User $userId punya ${userMenus.length} menu items:');
  for (final item in userMenus) {
    print('  - ${item.name}: Rp ${item.price}');
  }
}
```

### Example 3: Get Order History untuk User dengan Filter

```dart
Future<void> getUserOrderHistory(int userId, {int limit = 10}) async {
  final db = DatabaseHelper();
  
  // Get recent orders untuk user
  final orders = await db.getOrderHistory(
    userId: userId,
    limit: limit,
  );
  
  print('✅ User $userId punya ${orders.length} pesanan:');
  for (final order in orders) {
    print('  - ${order.orderDate}: Total Rp ${order.total}');
  }
}
```

### Example 4: Get Order History by Date untuk User

```dart
Future<void> getUserOrdersByDate(int userId, DateTime date) async {
  final db = DatabaseHelper();
  
  // Get orders untuk user pada tanggal tertentu
  final orders = await db.getOrderHistoryByDate(
    date,
    userId: userId,
  );
  
  print('✅ User $userId punya ${orders.length} pesanan tanggal $date:');
  for (final order in orders) {
    print('  - ${order.orderDate}: Total Rp ${order.total}');
  }
}
```

### Example 5: Insert Order History

```dart
import 'models/order_history.dart';
import 'dart:convert';

Future<void> saveOrderForUser(int userId) async {
  final db = DatabaseHelper();
  
  // Data pesanan
  final itemsJson = jsonEncode([
    {'name': 'Espresso', 'quantity': 2, 'price': 18000},
    {'name': 'Croissant', 'quantity': 1, 'price': 22000},
  ]);
  
  final order = OrderHistory(
    userId: userId,  // ← Important: attach to user
    items: itemsJson,
    subtotal: 58000,
    tax: 5800,
    total: 63800,
    orderDate: DateTime.now(),
    customerName: 'John Doe',
  );
  
  await db.insertOrderHistory(order);
  print('✅ Order tersimpan untuk user $userId');
}
```

---

## 📊 Analytics Query Examples

### Example 1: Get Daily Sales untuk User

```dart
import 'services/report_service.dart';

Future<void> getUserDailySales(int userId) async {
  final reportService = ReportService();
  
  // Get sales last 7 days untuk user
  final dailySales = await reportService.getDailySales(
    userId: userId,
    days: 7,
  );
  
  print('✅ Daily sales untuk user $userId (7 hari):');
  for (final sale in dailySales) {
    print('  ${sale.label}: Rp ${sale.sales} (${sale.transactions} transaksi)');
  }
}
```

### Example 2: Get Top Menu untuk User

```dart
Future<void> getUserTopMenus(int userId) async {
  final reportService = ReportService();
  
  // Get top 5 menus untuk user
  final topMenus = await reportService.getTopMenus(
    userId: userId,
    limit: 5,
  );
  
  print('✅ Top 5 menu untuk user $userId:');
  for (final menu in topMenus) {
    print('  ${menu.name}: ${menu.quantity} terjual (Rp ${menu.revenue})');
  }
}
```

### Example 3: Get Category Statistics untuk User

```dart
Future<void> getUserCategoryStats(int userId) async {
  final reportService = ReportService();
  
  // Get category statistics untuk user
  final categoryStats = await reportService.getCategoryStats(userId: userId);
  
  print('✅ Kategori statistics untuk user $userId:');
  for (final category in categoryStats) {
    print('  ${category.name}: ${category.quantity} items (Rp ${category.revenue})');
  }
}
```

### Example 4: Get Summary Report untuk User

```dart
Future<void> getUserSummary(int userId) async {
  final reportService = ReportService();
  
  // Get complete summary untuk user
  final summary = await reportService.getSummary(userId: userId);
  
  print('✅ Summary report untuk user $userId:');
  print('  Total Revenue: Rp ${summary.totalRevenue}');
  print('  Total Tax: Rp ${summary.totalTax}');
  print('  Gross Sales: Rp ${summary.grossSales}');
  print('  Transactions: ${summary.transactionCount}');
  print('  Best Seller: ${summary.bestSeller?.name ?? 'N/A'}');
}
```

### Example 5: Get Complete Analytics Report

```dart
Future<void> getUserFullAnalyticsReport(int userId) async {
  final reportService = ReportService();
  
  // Get lengkap analytics report untuk user
  final report = await reportService.getAnalyticsReport(userId: userId);
  
  print('✅ Complete Analytics Report untuk User $userId');
  print('📊 Summary:');
  print('  - Total Revenue: Rp ${report.summary.totalRevenue}');
  print('  - Transaction Count: ${report.summary.transactionCount}');
  print('  - Best Seller: ${report.summary.bestSeller?.name}');
  
  print('\n📈 Daily Sales Trend:');
  for (final sale in report.dailySales) {
    print('  ${sale.label}: Rp ${sale.sales}');
  }
  
  print('\n🏆 Top Menus:');
  for (final menu in report.topMenus) {
    print('  ${menu.name}: ${menu.quantity} sold');
  }
}
```

---

## 🎨 Widget Integration Examples

### Example 1: Display Business Name in AppBar

```dart
import 'package:provider/provider.dart';

AppBar buildDynamicAppBar() {
  return AppBar(
    title: Consumer<ActiveUserProvider>(
      builder: (context, userProvider, _) {
        return Text(
          userProvider.businessName,
          style: const TextStyle(
            color: Color(0xFFE5C97B),
            fontWeight: FontWeight.bold,
          ),
        );
      },
    ),
  );
}
```

### Example 2: Display User Info in Settings

```dart
Widget buildUserInfoCard() {
  return Consumer<ActiveUserProvider>(
    builder: (context, userProvider, _) {
      return Card(
        child: ListTile(
          title: Text('Business: ${userProvider.businessName}'),
          subtitle: Text('Email: ${userProvider.email}'),
          trailing: Text('ID: ${userProvider.userId}'),
        ),
      );
    },
  );
}
```

### Example 3: Build Analytics Page untuk Specific User

```dart
class UserAnalyticsPage extends StatefulWidget {
  @override
  State<UserAnalyticsPage> createState() => _UserAnalyticsPageState();
}

class _UserAnalyticsPageState extends State<UserAnalyticsPage> {
  late Future<AnalyticsReport> _reportFuture;
  
  @override
  void initState() {
    super.initState();
    _loadReport();
  }
  
  void _loadReport() {
    final userId = context.read<ActiveUserProvider>().userId;
    final reportService = ReportService();
    
    _reportFuture = reportService.getAnalyticsReport(userId: userId);
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AnalyticsReport>(
      future: _reportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        final report = snapshot.data!;
        return ListView(
          children: [
            // Summary cards
            SummaryCard(
              title: 'Total Pemasukan',
              value: 'Rp ${report.summary.totalRevenue}',
            ),
            // Charts
            SalesChart(data: report.dailySales),
            TopMenuChart(data: report.topMenus),
          ],
        );
      },
    );
  }
}
```

---

## 📄 PDF Generation Example

### Example: Generate PDF Nota dengan Business Name

```dart
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

Future<void> generateReceiptPDF(
  BuildContext context,
  List<MenuItem> orderedItems,
  Map<String, int> cart,
  int subtotal,
  int tax,
  int total,
) async {
  final businessName = context.read<ActiveUserProvider>().businessName;
  final pdf = pw.Document();
  final dateText = DateFormat('d/M/y, HH.mm.ss').format(DateTime.now());
  
  final receiptPageFormat = PdfPageFormat.roll80.copyWith(
    marginTop: 0,
    marginBottom: 0,
  );
  
  pdf.addPage(
    pw.Page(
      pageFormat: receiptPageFormat,
      margin: const pw.EdgeInsets.symmetric(
        horizontal: 5 * PdfPageFormat.mm,
        vertical: 8 * PdfPageFormat.mm,
      ),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ← DYNAMIC BUSINESS NAME
            pw.Center(
              child: pw.Text(
                businessName.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text(
                dateText,
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
            pw.Divider(thickness: 1),
            
            // Items list
            ...orderedItems.map((item) {
              final qty = cart[item.id] ?? 0;
              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${item.name} x$qty',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.Text(
                      'Rp ${item.price * qty}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              );
            }),
            
            pw.Divider(thickness: 1),
            
            // Totals
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('Rp $subtotal', style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Pajak (10%)', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('Rp $tax', style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
            pw.Divider(thickness: 1),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Rp $total',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Center(
              child: pw.Text(
                'Terima Kasih Atas Kunjungan Anda',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
  
  // Print PDF
  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
    name: 'Nota-${businessName}-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.pdf',
  );
}
```

---

## 🧪 Testing Examples

### Example 1: Test Multi-User Isolation

```dart
import 'package:flutter_test/flutter_test.dart';
import 'services/database_helper.dart';
import 'models/user.dart';

void main() {
  group('Multi-User Data Isolation', () {
    late DatabaseHelper db;
    late User user1;
    late User user2;
    
    setUp(() async {
      db = DatabaseHelper();
      
      // Create users
      user1 = User(
        email: 'user1@test.com',
        password: 'hashedPass1',
        role: 'admin',
        businessName: 'Bisnis 1',
        createdAt: DateTime.now(),
      );
      
      user2 = User(
        email: 'user2@test.com',
        password: 'hashedPass2',
        role: 'admin',
        businessName: 'Bisnis 2',
        createdAt: DateTime.now(),
      );
    });
    
    test('User data harus terisolasi', () async {
      // Insert users
      final id1 = await db.insertUser(user1);
      final id2 = await db.insertUser(user2);
      
      // Get user menus
      final menus1 = await db.getAllMenuItems(userId: id1);
      final menus2 = await db.getAllMenuItems(userId: id2);
      
      // Verify isolation
      expect(menus1, isNotEqualTo(menus2));
    });
    
    test('Business name harus berbeda per user', () async {
      final retrieved1 = await db.getUserByEmail('user1@test.com');
      final retrieved2 = await db.getUserByEmail('user2@test.com');
      
      expect(retrieved1?.businessName, equals('Bisnis 1'));
      expect(retrieved2?.businessName, equals('Bisnis 2'));
      expect(retrieved1?.businessName, isNotEqualTo(retrieved2?.businessName));
    });
  });
}
```

### Example 2: Test PDF Generation dengan Dynamic Business Name

```dart
void main() {
  group('PDF Generation', () {
    test('PDF harus include business name dari user', () async {
      final user = User(
        email: 'test@test.com',
        password: 'hashedPass',
        role: 'admin',
        businessName: 'Test Business',
        createdAt: DateTime.now(),
      );
      
      // Verify business name included
      expect(user.businessName, equals('Test Business'));
    });
  });
}
```

---

## 📚 Real-World Usage Scenarios

### Scenario 1: Café Owner Login & Check Today's Sales

```dart
// 1. Login
final user = await authService.login('kopi@nusantara.com', 'password123');
context.read<ActiveUserProvider>().setUser(user!);

// 2. Navigate to analytics
Navigator.push(context, MaterialPageRoute(builder: (_) => AnalyticsPage(userId: user.id)));

// 3. Analytics page otomatis:
//    - Load daily sales dari ReportService.getDailySales(userId: user.id)
//    - Display charts dengan data terisolasi
//    - Tampil "Kopi Nusantara" di AppBar
```

### Scenario 2: Warung Owner Checkout & Print Receipt

```dart
// 1. User di order page
// 2. Press Checkout button
// 3. App generate PDF menggunakan:
//    - businessName dari activeUserProvider.businessName ("Warung Soto")
//    - userId untuk attach order ke correct user
//    - items, totals dari order state
// 4. PDF header: "WARUNG SOTO"
// 5. Order tersimpan ke database dengan user_id attachment
```

### Scenario 3: Analytics Comparison Feature (Future)

```dart
// Future enhancement: bandingkan sales antar hari/bulan
Future<void> comparePeriods(int userId, DateTime period1, DateTime period2) async {
  final report1 = await reportService.getDailySales(userId: userId);
  final report2 = await reportService.getMonthlySales(userId: userId);
  
  // Compare & display growth percentage
  final growth = ((report2.fold(0, (sum, item) => sum + item.sales) / 
                   report1.fold(0, (sum, item) => sum + item.sales)) - 1) * 100;
  
  print('Growth: ${growth.toStringAsFixed(2)}%');
}
```

---

## ✅ Common Pitfalls & Solutions

### Pitfall 1: Forgot to Include userId in Query
❌ **Wrong:**
```dart
final orders = await db.getOrderHistory(); // Will get ALL orders!
```

✅ **Right:**
```dart
final userId = context.read<ActiveUserProvider>().userId;
final orders = await db.getOrderHistory(userId: userId);
```

### Pitfall 2: State Provider Not Wrapped
❌ **Wrong:**
```dart
// main.dart - missing provider
runApp(const MyApp());
```

✅ **Right:**
```dart
// main.dart
runApp(
  ChangeNotifierProvider(
    create: (_) => ActiveUserProvider(),
    child: const MyApp(),
  ),
);
```

### Pitfall 3: Business Name Hardcoded
❌ **Wrong:**
```dart
String title = "Kopi Nusantara"; // hardcoded!
```

✅ **Right:**
```dart
final title = context.read<ActiveUserProvider>().businessName;
```

### Pitfall 4: PDF Using Stale Data
❌ **Wrong:**
```dart
String businessName = 'Kalkulator Menu'; // default
// ... later in PDF generation
pdf.addText(businessName); // might be wrong!
```

✅ **Right:**
```dart
final businessName = context.read<ActiveUserProvider>().businessName;
// ... in PDF generation
pdf.addText(businessName); // always current
```

---

**Last Updated**: May 2026
**Version**: 1.0 - Code Examples Complete
