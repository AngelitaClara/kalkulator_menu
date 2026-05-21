# 📚 File Reference Guide

Quick reference untuk semua file yang baru dibuat atau diupdate.

---

## 📁 New Service Files

### `lib/services/auth_service.dart`
**Purpose:** Handle login & register logic
**Key Methods:**
- `register(email, password, role)` → Create new user
- `login(email, password)` → Authenticate user
- `emailExists(email)` → Check if email already exists
- `_hashPassword(password)` → SHA-256 hashing

**Used By:** login_page.dart, app.dart

---

### `lib/services/database_helper.dart`
**Purpose:** Database initialization & CRUD operations
**Key Methods:**
- `database` → Get or create database
- `_initializeDatabase()` → Initialize SQLite
- `_createTables(db, version)` → Create users & order_history tables
- `insertUser(user)` → Save user to DB
- `getUserByEmail(email)` → Find user by email
- `insertOrderHistory(order)` → Save order to DB
- `getOrderHistory(limit)` → Get all orders
- `getOrderHistoryByDate(date)` → Get orders for specific date

**Used By:** auth_service.dart, app.dart, history_page.dart

---

## 📁 New Model Files

### `lib/models/user.dart`
**Purpose:** User data model
**Fields:**
- `id` → Database ID
- `email` → User email (UNIQUE)
- `password` → Hashed password
- `role` → 'kasir' or 'admin'
- `createdAt` → Account creation date

**Methods:**
- `toMap()` → Convert to database map
- `fromMap()` → Create from database map

**Used By:** auth_service.dart, database_helper.dart

---

### `lib/models/order_history.dart`
**Purpose:** Order transaction model
**Fields:**
- `id` → Database ID
- `items` → JSON string of items
- `subtotal` → Before tax amount
- `tax` → Tax amount (10%)
- `total` → Final total
- `orderDate` → Transaction date
- `customerName` → Optional customer name

**Methods:**
- `toMap()` → Convert to database map
- `fromMap()` → Create from database map

**Used By:** app.dart, history_page.dart, database_helper.dart

---

## 📁 New Page Files

### `lib/pages/login_page.dart`
**Purpose:** Login & Registration UI

**Components:**
1. **LoginPage StatefulWidget**
   - Email input field
   - Password input field (masked)
   - Show/hide password toggle
   - Login button
   - Register link
   - Error messages

2. **RegisterPage StatefulWidget**
   - Email input field
   - Password input field (masked)
   - Confirm password field
   - Password toggle buttons
   - Register button
   - Success/error messages
   - Back button to login

**Used By:** app.dart (main authentication entry point)

---

## 📝 Updated Core Files

### `lib/app.dart`
**Changes Made:**
- Added imports: login_page, database_helper, order_history, json
- Added fields: `_isLoggedIn`, `_userEmail`, `_databaseHelper`, `_orderHistory`
- Added methods:
  - `_handleLoginSuccess(email, role)` → Set logged in state
  - `_handleLogout()` → Clear session & logout
  - `_loadOrderHistory()` → Load from database
- Updated `_generateAndPrintPdf()` → Save to database
- Updated `build()` → Show login or main app based on `_isLoggedIn`
- Updated AppBar → Show user email & logout button

**Why:** Main app now requires authentication

---

### `lib/pages/history_page.dart`
**Changes Made:**
- Changed parameter type: `List<Map<String, dynamic>>` → `List<OrderHistory>`
- Added `_parseOrderItems(itemsJson)` → Decode JSON items
- Updated item display → Parse from JSON and show details
- Added subtotal & tax display

**Why:** Now loads from database OrderHistory model

---

### `lib/widgets/menu_item_card.dart`
**Changes Made:**
- Replaced Icon display with `_buildMenuIcon()` method
- `_buildMenuIcon()` → Show image if available, fallback to icon
- Image error handler → Falls back to icon on error

**Why:** Support displaying menu images instead of just icons

---

### `lib/models/menu_item.dart`
**Changes Made:**
- Added field: `imagePath` (optional String)
- Updated constructor to include `imagePath`

**Why:** Enable image path association with menu items

---

### `lib/data/menu_data.dart`
**Changes Made:**
- Updated each MenuItem to include `imagePath` parameter
- Paths follow pattern: `'assets/images/menu/[item_id].png'`

**Why:** Connect menu items to their image files

---

### `pubspec.yaml`
**Changes Made:**
- Added dependency: `sqflite: ^2.3.0`
- Added dependency: `path: ^1.8.3`
- Added dependency: `crypto: ^3.0.3`
- Added assets configuration:
  - `assets/images/`
  - `assets/images/menu/`

**Why:** Support database and image assets

---

## 📁 Documentation Files

### `QUICK_START.md`
- Fast 5-minute setup guide
- Minimal steps to get running
- Testing flow

**Use:** First time setup

---

### `SETUP_GUIDE.md`
- Detailed setup instructions
- Image specifications
- Database explanation
- Troubleshooting

**Use:** Complete setup reference

---

### `IMPLEMENTATION_SUMMARY.md`
- Feature breakdown
- File list with descriptions
- Database schema
- Dependencies info

**Use:** Understand what was implemented

---

### `ARCHITECTURE.md`
- System design diagrams
- Data flow charts
- Component interaction maps
- Security layers
- Lifecycle flows

**Use:** Understand system architecture

---

### `README_IMPLEMENTATION.md`
- Comprehensive implementation guide
- Features per tab
- UI description
- Getting started
- Testing checklist
- Troubleshooting

**Use:** Main reference document

---

### `FINAL_VERIFICATION.md`
- Complete checklist
- Feature status
- File summary
- Integration points
- Known limitations

**Use:** Verify all features implemented

---

### `assets/images/menu/README.md`
- Required image files list
- Image specifications (size, format, DPI)
- File naming convention
- Folder structure

**Use:** Reference for adding images

---

## 🎯 File Dependency Map

```
app.dart (main)
├── imports
│   ├── login_page.dart
│   ├── database_helper.dart
│   ├── order_history.dart
│   ├── auth_service.dart (used in login)
│   └── pages/*
│
├── shows
│   ├── LoginPage (login_page.dart)
│   │   └── uses AuthService
│   │       └── uses DatabaseHelper
│   │
│   └── MainApp (3 tabs)
│       ├── CafeMenuPage
│       │   └── uses MenuItemCard
│       │       └── displays MenuItem (with imagePath)
│       ├── OrderPage
│       │   └── calls _generateAndPrintPdf
│       │       └── saves to DatabaseHelper
│       └── HistoryPage
│           └── displays OrderHistory from DatabaseHelper
```

---

## 🔑 Key Integration Points

### Authentication Flow
```
login_page.dart (UI)
    ↓
AuthService (logic)
    ↓
DatabaseHelper (storage)
    ↓
app.dart (_handleLoginSuccess)
```

### Order to Database Flow
```
app.dart (_generateAndPrintPdf)
    ↓
OrderHistory (model)
    ↓
DatabaseHelper.insertOrderHistory
    ↓
SQLite Database
    ↓
history_page.dart (_loadOrderHistory)
```

### Image Display Flow
```
menu_data.dart (imagePath)
    ↓
menu_item_card.dart (_buildMenuIcon)
    ↓
Image.asset() or Icon()
```

---

## 📊 File Statistics

- **New Files Created:** 8
  - Services: 2
  - Models: 2
  - Pages: 1
  - Docs: 4

- **Files Updated:** 6
  - Core: 1 (app.dart)
  - Pages: 1 (history_page.dart)
  - Widgets: 1 (menu_item_card.dart)
  - Models: 1 (menu_item.dart)
  - Data: 1 (menu_data.dart)
  - Config: 1 (pubspec.yaml)

- **Documentation:** 8 files
  - Quick start: 1
  - Setup: 1
  - Implementation: 1
  - Architecture: 1
  - Full guide: 1
  - Verification: 1
  - Reference: 1
  - Assets: 1

---

## 🚀 Setup Order

When setting up, process files in this order:

1. ✅ Update pubspec.yaml (dependencies)
2. ✅ Create models/ files (user.dart, order_history.dart)
3. ✅ Create services/ files (database_helper.dart, auth_service.dart)
4. ✅ Create pages/login_page.dart
5. ✅ Update menu_item.dart model
6. ✅ Update menu_data.dart with imagePaths
7. ✅ Update menu_item_card.dart widget
8. ✅ Update history_page.dart
9. ✅ Update app.dart (main integration)
10. ✅ Create assets folder structure

**Status:** ✅ All complete!

---

## 🔍 How to Find Things

**Need to add login?**
→ Look in: `lib/pages/login_page.dart`

**Need to modify user data?**
→ Look in: `lib/models/user.dart`

**Need to change database?**
→ Look in: `lib/services/database_helper.dart`

**Need to save order?**
→ Look in: `lib/app.dart` (_generateAndPrintPdf method)

**Need to display images?**
→ Look in: `lib/widgets/menu_item_card.dart`

**Need to understand system?**
→ Look in: `ARCHITECTURE.md`

**Need quick setup?**
→ Look in: `QUICK_START.md`

**Need troubleshooting?**
→ Look in: `SETUP_GUIDE.md`

---

## ✅ Implementation Checklist

By File:

- [x] lib/services/auth_service.dart - ✅ Created
- [x] lib/services/database_helper.dart - ✅ Created
- [x] lib/models/user.dart - ✅ Created
- [x] lib/models/order_history.dart - ✅ Created
- [x] lib/pages/login_page.dart - ✅ Created
- [x] lib/app.dart - ✅ Updated
- [x] lib/pages/history_page.dart - ✅ Updated
- [x] lib/widgets/menu_item_card.dart - ✅ Updated
- [x] lib/models/menu_item.dart - ✅ Updated
- [x] lib/data/menu_data.dart - ✅ Updated
- [x] pubspec.yaml - ✅ Updated
- [x] assets/images/menu/ - ✅ Created
- [x] Documentation files - ✅ Created (8 files)

---

**All files in place and ready to go!** ✅

