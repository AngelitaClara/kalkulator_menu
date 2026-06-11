# Migration Guide: Update Pages untuk Supabase

Panduan lengkap untuk update setiap page agar menggunakan Supabase services.

---

## Overview Perubahan

### Sebelum (Local Database):
```dart
import '../services/auth_service.dart';
final _authService = AuthService(); // Use lokal SQLite

final user = await _authService.login(email, password);
```

### Sesudah (Supabase):
```dart
import '../services/supabase/supabase_services.dart';
// Use Supabase auth service

final user = await SupabaseServices.authService.login(email, password);
```

---

## 1. Login Page Migration

**File**: `lib/pages/login_page.dart`

### Change 1: Import
Ganti:
```dart
import '../services/auth_service.dart';
```

Dengan:
```dart
import '../services/supabase/supabase_services.dart';
```

### Change 2: Update AuthService reference
Ganti:
```dart
final _authService = AuthService();
```

Dengan:
```dart
// Supabase services sudah globally initialized
```

### Change 3: Update login call
Ganti:
```dart
final user = await _authService.login(email, password);
```

Dengan:
```dart
final user = await SupabaseServices.authService.login(email, password);
```

### Change 4: Update register call
Ganti:
```dart
final success = await _authService.register(
  email,
  password,
  _selectedRole,
  businessName,
);
```

Dengan:
```dart
final success = await SupabaseServices.authService.register(
  email,
  password,
  _selectedRole,
  businessName,
);
```

---

## 2. Cafe Menu Page Migration

**File**: `lib/pages/cafe_menu_page.dart`

### Add Supabase import:
```dart
import '../services/supabase/supabase_services.dart';
```

### Update menu loading:
```dart
// Old:
final items = await _databaseHelper.getAllMenuItems(userId: _userId);

// New:
final items = await SupabaseServices.menuService.getAllMenuItems(
  userId: _userId != null ? int.parse(_userId.toString()) : null,
);
```

---

## 3. Menu Management Page Migration

**File**: `lib/pages/menu_management_page.dart`

### Import changes:
```dart
import '../services/supabase/supabase_services.dart';
```

### Update menu operations:

#### Get all items:
```dart
// Old:
final items = await _databaseHelper.getAllMenuItems(
  userId: _userId,
);

// New:
final items = await SupabaseServices.menuService.getAllMenuItems(
  userId: _userId,
);
```

#### Insert menu:
```dart
// Old:
await _databaseHelper.insertMenu(item);

// New:
await SupabaseServices.menuService.insertMenu(item);
```

#### Update menu:
```dart
// Old:
await _databaseHelper.updateMenu(item);

// New:
await SupabaseServices.menuService.updateMenu(item);
```

#### Delete menu:
```dart
// Old:
await _databaseHelper.deleteMenu(item.id);

// New:
await SupabaseServices.menuService.deleteMenu(item.id);
```

### Upload image to storage:
```dart
// Old:
imagePath = _selectedImagePath; // Save lokal path

// New:
if (_selectedImagePath != null) {
  final imageFile = File(_selectedImagePath!);
  final imageUrl = await SupabaseServices.storageService.uploadMenuImage(
    imageFile,
    menuItem.id,
  );
  if (imageUrl != null) {
    menuItem.imagePath = imageUrl;
  }
}
```

---

## 4. Order Page Migration

**File**: `lib/pages/order_page.dart`

### No changes needed untuk display menu

Karena order page menerima menu items dari parent, tidak perlu fetch dari database sendiri.

---

## 5. History Page Migration

**File**: `lib/pages/history_page.dart`

### No direct changes needed

History page menerima order history dari parent (app.dart).

---

## 6. App.dart Migration

**File**: `lib/app.dart`

Ini adalah perubahan terbesar karena app.dart manage state lokal.

### Import changes:
```dart
import 'services/supabase/supabase_services.dart';
```

### Update _loadMenuItems:
```dart
Future<void> _loadMenuItems({int? userId, String? businessName}) async {
  try {
    final menuCount = await SupabaseServices.menuService.getMenuCount(
      userId: userId,
    );

    final items = await SupabaseServices.menuService.getAllMenuItems(
      userId: userId,
    );
    
    setState(() {
      _cafeMenuItems = items;
    });
  } catch (e) {
    print('Error loading menu items: $e');
    setState(() {
      _cafeMenuItems = [];
    });
  }
}
```

### Update _loadOrderHistory:
```dart
Future<void> _loadOrderHistory({int? userId}) async {
  final history = await SupabaseServices.orderService.getOrderHistory(
    limit: 100,
    userId: userId,
  );
  setState(() {
    _orderHistory.clear();
    _orderHistory.addAll(history);
  });
}
```

### Update _handleOrderSubmit:
```dart
Future<void> _handleOrderSubmit(String? customerName) async {
  final orderHistory = OrderHistory(
    id: null,
    userId: _userId,
    items: _orderedItems,
    subtotal: _subtotal,
    tax: _tax,
    total: _total,
    orderDate: DateTime.now(),
    customerName: customerName,
  );

  await SupabaseServices.orderService.insertOrderHistory(orderHistory);
  
  // Reload history
  await _loadOrderHistory(userId: _userId);
  _resetOrder();
}
```

### Update _handleLoginSuccess:
```dart
Future<void> _handleLoginSuccess(User user) async {
  setState(() {
    _isLoggedIn = true;
    _userId = user.id;
    _businessName = user.businessName;
  });

  await _loadData();
}
```

---

## 7. Admin Dashboard Migration

**File**: `lib/pages/admin_dashboard.dart`

### Import changes:
```dart
import '../services/supabase/supabase_services.dart';
```

### Update analytics queries:
```dart
// Old:
final orders = await _databaseHelper.getOrderHistory(userId: _userId);

// New:
final orders = await SupabaseServices.orderService.getOrderHistory(
  userId: _userId,
);
```

### Update sales summary:
```dart
final summary = await SupabaseServices.orderService.getSalesSummary(
  startDate: startDate,
  endDate: endDate,
  userId: _userId,
);
```

---

## 8. Remove Local Database Helper

Setelah semua pages migrasi, kamu bisa delete:
- `lib/services/database_helper.dart`
- `lib/services/auth_service.dart`

Tapi optional - bisa keep untuk fallback/offline mode.

---

## Testing Checklist

Setelah migrasi, test fitur:

- [ ] Login/Register bekerja
- [ ] Menu loading dari Supabase
- [ ] Add menu item → tersimpan di Supabase
- [ ] Edit menu item → tersimpan di Supabase
- [ ] Delete menu item → terhapus di Supabase
- [ ] Upload foto menu → tersimpan di Supabase Storage
- [ ] Create order → tersimpan di Supabase
- [ ] Order history loaded dari Supabase
- [ ] Analytics menampilkan data dari Supabase
- [ ] Multi-user: login user berbeda → lihat data berbeda
- [ ] Logout → clear data local

---

## Troubleshooting

### Error: "PlatformException(sign_up failed, ...)"
- Pastikan email belum terdaftar
- Check Supabase credentials benar di `supabase_config.dart`

### Error: "Connection timeout"
- Pastikan internet connection aktif
- Check SUPABASE_URL format benar

### Foto tidak muncul
- Check bucket `menu-images` sudah dibuat di Supabase Storage
- Check RLS policies di storage

### Data tidak muncul
- Buka Supabase dashboard
- Check table `menu_items` ada data
- Check RLS policies allow read

---

## Optional: Offline Support

Jika ingin add offline mode dengan SQLite cache:

1. Keep local database
2. Add syncing logic:
   ```dart
   // Save to local immediately
   await _databaseHelper.insertMenu(item);
   
   // Sync to Supabase di background
   try {
     await SupabaseServices.menuService.insertMenu(item);
   } catch (e) {
     print('Will sync later: $e');
   }
   ```

---

## Next Steps

1. Setup Supabase project (ikuti `SUPABASE_SETUP.md`)
2. Update login_page.dart dengan changes di atas
3. Test login/register
4. Update menu pages
5. Test menu operations
6. Update admin dashboard
7. Final testing

---

Selamat migrasi! 🚀
