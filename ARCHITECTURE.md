# 🏗️ System Architecture - Kalkulator Menu v2.0

## 📱 Application Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER APPLICATION                       │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │            main.dart → CafeCalculatorApp             │   │
│  └──────────────┬───────────────────────────────────────┘   │
│                 │                                             │
│     ┌───────────▼──────────────────────┐                     │
│     │ _CafeCalculatorAppState          │                     │
│     │ (Authentication Check)           │                     │
│     └───────────┬─────────────────┬────┘                     │
│                 │                 │                           │
│         ✓ Logged In      ✗ Not Logged In                     │
│                 │                 │                           │
│         ┌───────▼─────┐    ┌──────▼─────────┐               │
│         │ Main App    │    │ Login Page     │               │
│         │ (3 Tabs)    │    │ & Register     │               │
│         └─────────────┘    └────────────────┘               │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔐 Authentication Flow

```
START
  │
  ├─► User Opens App
  │    │
  │    └─► Check _isLoggedIn flag
  │         │
  │         ├─ TRUE  → Show Main App
  │         └─ FALSE → Show Login Page
  │
  └─► Login Page Options:
       │
       ├─► Existing User
       │    │
       │    └─► Enter email & password
       │         │
       │         └─► AuthService.login()
       │              │
       │              ├─ Valid → _handleLoginSuccess() → Main App
       │              └─ Invalid → Show error
       │
       └─► New User
            │
            └─► Click "Daftar di sini"
                 │
                 └─► Register Page
                      │
                      └─► Enter email, password, confirm
                           │
                           └─► AuthService.register()
                                │
                                ├─ Success → Show message → Back to Login
                                └─ Failed → Show error
```

---

## 💾 Database Architecture

```
┌────────────────────────────────────────────────────┐
│              SQLite Database (cafe_app.db)        │
├────────────────────────────────────────────────────┤
│                                                    │
│  ┌──────────────┐         ┌──────────────────┐  │
│  │   users      │         │  order_history   │  │
│  ├──────────────┤         ├──────────────────┤  │
│  │ id (PK)      │         │ id (PK)          │  │
│  │ email (UQ)   │         │ items (JSON)     │  │
│  │ password     │         │ subtotal         │  │
│  │ role         │         │ tax              │  │
│  │ created_at   │         │ total            │  │
│  │              │         │ order_date       │  │
│  │              │         │ customer_name    │  │
│  └──────────────┘         └──────────────────┘  │
│                                                    │
└────────────────────────────────────────────────────┘
         ▲                           ▲
         │                           │
         │ INSERT/SELECT            │ INSERT/SELECT
         │ READ/UPDATE              │ READ
         │                           │
    ┌────┴─────────────────────┬────┴──────┐
    │                          │           │
    │                          │           │
 (Auth)                    (Checkout)  (History)
AuthService         _generateAndPrintPdf  HistoryPage
                   app.dart              pages/history_page.dart
```

---

## 📁 File Organization & Dependencies

```
lib/
│
├── main.dart
│   └─► runApp(CafeCalculatorApp())
│
├── app.dart (Main State Management)
│   ├─► imports: pages, services, models
│   ├─► _isLoggedIn flag
│   ├─► _userEmail storage
│   └─► routes to LoginPage or MainApp
│
├── services/
│   ├── auth_service.dart
│   │   ├─ login(email, password)
│   │   ├─ register(email, password, role)
│   │   └─ emailExists(email)
│   │
│   └── database_helper.dart
│       ├─ insertUser(user)
│       ├─ getUserByEmail(email)
│       ├─ insertOrderHistory(order)
│       ├─ getOrderHistory()
│       └─ getOrderHistoryByDate(date)
│
├── models/
│   ├── user.dart
│   │   └─ User(id, email, password, role, createdAt)
│   │
│   ├── order_history.dart
│   │   └─ OrderHistory(items, subtotal, tax, total, date)
│   │
│   └── menu_item.dart (UPDATED)
│       └─ MenuItem(..., imagePath)
│
├── pages/
│   ├── login_page.dart
│   │   ├─ LoginPage (login form)
│   │   └─ RegisterPage (register form)
│   │
│   ├── cafe_menu_page.dart
│   │   └─ CafeMenuPage (menu items grid)
│   │
│   ├── order_page.dart
│   │   └─ OrderPage (cart & checkout)
│   │
│   └── history_page.dart (UPDATED)
│       └─ HistoryPage (order history from DB)
│
├── widgets/
│   ├── menu_item_card.dart (UPDATED)
│   │   └─ _buildMenuIcon() with image support
│   ├── category_chip.dart
│   └── receipt_dialog.dart
│
├── data/
│   └── menu_data.dart (UPDATED)
│       └─ MenuItem entries with imagePath
│
└── utils/
    └── currency_formatter.dart
```

---

## 🔄 Data Flow: Order → Database

```
┌─────────────────────────────────────┐
│  User Adds Items to Cart            │
│  (_addItem called in CafeMenuPage)  │
└────────────────┬────────────────────┘
                 │
                 ▼
        ┌────────────────┐
        │  Order Review  │
        │  (OrderPage)   │
        └────────┬───────┘
                 │
        ┌────────▼────────┐
        │ Checkout Clicked│
        └────────┬────────┘
                 │
        ┌────────▼─────────────────┐
        │ _generateAndPrintPdf()   │
        │ (app.dart)               │
        └────────┬─────────────────┘
                 │
        ┌────────▼──────────────────┐
        │ Create OrderHistory model │
        │ Convert cart to JSON      │
        └────────┬──────────────────┘
                 │
        ┌────────▼──────────────────┐
        │ DatabaseHelper            │
        │ .insertOrderHistory()     │
        └────────┬──────────────────┘
                 │
        ┌────────▼──────────────────┐
        │ SQLite Database           │
        │ INSERT INTO order_history │
        └──────────────────────────┘
                 │
        ┌────────▼──────────────────┐
        │ Update _orderHistory List │
        │ in setState()             │
        └──────────────────────────┘
                 │
        ┌────────▼──────────────────┐
        │ HistoryPage rebuilds      │
        │ Shows new order           │
        └──────────────────────────┘
```

---

## 🎯 Component Interaction Map

```
┌──────────────────────────────────────────────────────────────┐
│                    CafeCalculatorApp                         │
│                  (Main StatefulWidget)                       │
├──────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─ _isLoggedIn? ─────┬──────────────────────────────────┐  │
│  │                    │                                  │  │
│  NO                  YES                                  │  │
│  │                    │                                  │  │
│  ▼                    ▼                                  ▼  │
│ LoginPage ──► RegisterPage    ┌───────────────────────────┐ │
│              (AuthService)    │   Main App (3 Tabs)       │ │
│              (DB: users)      │                           │ │
│                              │ ┌───────────────────────┐ │ │
│                              │ │ 1. Menu Page          │ │ │
│                              │ │ ├─ filter by category │ │ │
│                              │ │ ├─ show items + image │ │ │
│                              │ │ └─ add to cart        │ │ │
│                              │ │                       │ │ │
│                              │ │ 2. Order Page         │ │ │
│                              │ │ ├─ review cart        │ │ │
│                              │ │ ├─ calc total         │ │ │
│                              │ │ └─ checkout           │ │ │
│                              │ │     (save to DB)      │ │ │
│                              │ │                       │ │ │
│                              │ │ 3. History Page       │ │ │
│                              │ │ ├─ fetch from DB      │ │ │
│                              │ │ └─ display orders     │ │ │
│                              │ └───────────────────────┘ │ │
│                              │ (DB: order_history)       │ │
│                              └───────────────────────────┘ │
│                                                               │
└──────────────────────────────────────────────────────────────┘
```

---

## 🖼️ Image/Asset Loading Pipeline

```
┌─────────────────────────────────┐
│  MenuItem with imagePath        │
│  id: 'espresso'                 │
│  imagePath: 'assets/images/.../ │
│           espresso.png'         │
└────────────┬────────────────────┘
             │
             ▼
┌─────────────────────────────────┐
│  MenuItemCard widget            │
│  _buildMenuIcon()               │
└────────────┬────────────────────┘
             │
        ┌────▼─────────────┐
        │ imagePath ≠ null?│
        └────┬──────────┬──┘
        YES  │          │ NO
            ▼           ▼
    ┌──────────────┐  ┌──────────────┐
    │ Image.asset()│  │ Icon()       │
    │              │  │ (fallback)   │
    └──────┬───────┘  └──────┬───────┘
           │                 │
           ├─ SUCCESS ───┐   │
           │             │   │
           └─ ERROR ─────┼───┘
                         │
                         ▼
                  ┌─────────────┐
                  │ Display Icon│
                  └─────────────┘
```

---

## 🔐 Security Layers

```
┌────────────────────────────────────┐
│     User Input (Email/Password)    │
└──────────────┬─────────────────────┘
               │
        ┌──────▼──────┐
        │ Validation  │
        │ - Email fmt │
        │ - Pwd len   │
        └──────┬──────┘
               │
        ┌──────▼──────┐
        │ Hash Pass   │
        │ SHA-256     │
        └──────┬──────┘
               │
        ┌──────▼──────┐
        │ Check DB    │
        │ - Unique    │
        │ - Match     │
        └──────┬──────┘
               │
        ┌──────▼──────┐
        │ Store/Auth  │
        │ SQLite      │
        └─────────────┘
```

---

## 📊 State Management Overview

```
_CafeCalculatorAppState
├─ _isLoggedIn: bool
├─ _userEmail: String?
├─ _currentIndex: int (tab index)
├─ _cart: Map<String, int>
├─ _orderHistory: List<OrderHistory>
├─ _databaseHelper: DatabaseHelper
│
└─ Methods:
   ├─ _handleLoginSuccess(email, role)
   ├─ _handleLogout()
   ├─ _addItem(item)
   ├─ _removeItem(item)
   ├─ _resetOrder()
   ├─ _generateAndPrintPdf() ← saves to DB
   ├─ _loadOrderHistory()
   └─ setState() triggers rebuilds
```

---

## 🔄 Lifecycle Flow

```
App Start
   │
   ├─► initState()
   │    └─► _loadOrderHistory() from DB
   │
   ├─► Build()
   │    │
   │    ├─ Check _isLoggedIn
   │    │   │
   │    │   ├─ FALSE → Show LoginPage
   │    │   │          (AuthService ready)
   │    │   │
   │    │   └─ TRUE → Show MainApp
   │    │              (Database ready)
   │    │
   │    └─ Bottom Nav → switch tabs
   │
   ├─► User Actions
   │    │
   │    ├─ Login/Register
   │    │  └─► _handleLoginSuccess()
   │    │       └─► setState() rebuild
   │    │
   │    ├─ Add/Remove Items
   │    │  └─► setState() rebuild
   │    │
   │    ├─ Checkout
   │    │  └─► _generateAndPrintPdf()
   │    │       └─► Save to DB
   │    │       └─► setState() rebuild
   │    │
   │    └─ Logout
   │       └─► _handleLogout()
   │            └─► setState() rebuild
   │            └─► Back to LoginPage
   │
   └─► Dispose
        └─► Clean up resources
```

---

## 🎯 Key Design Patterns

| Pattern | Usage | File |
|---------|-------|------|
| StatefulWidget | Main app state | app.dart |
| MVC | Models + Services + Pages | models/, services/, pages/ |
| Singleton | DatabaseHelper | database_helper.dart |
| Factory | User.fromMap() | user.dart |
| Provider | No external provider, just setState | app.dart |
| Validation | Input validation before DB | auth_service.dart |
| Error Handling | Fallback for images | menu_item_card.dart |

---

## 🚀 Performance Considerations

✅ **Database Queries**: Indexed by email (unique), sorted by date
✅ **Image Loading**: Async with errorBuilder fallback
✅ **State Management**: Minimal rebuilds with IndexedStack
✅ **Memory**: OrderHistory cached in memory (configurable limit)
✅ **UI**: GridView.builder for efficient list rendering

---

## 📈 Future Scalability

Dapat di-extend dengan:
- Admin dashboard (analytics, reports)
- Multiple branches (location field in tables)
- Payment integration (transaction ID)
- Receipt printing (already have PDF)
- Customer profiles (customer_name field)
- Inventory management (stock tracking)
- Sales forecasting (analytics on order_history)

---

**Architecture Design Completed** ✅

