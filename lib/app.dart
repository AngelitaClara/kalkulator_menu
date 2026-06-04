import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'models/user.dart';
import 'pages/analytics_page.dart';
import 'pages/cafe_menu_page.dart';
import 'pages/order_page.dart';
import 'pages/history_page.dart';
import 'pages/login_page.dart';
import 'pages/menu_management_page.dart';
import 'pages/admin_dashboard.dart';
import 'data/menu_data.dart';
import 'models/menu_item.dart';
import 'models/order_history.dart';
import 'providers/active_user_provider.dart';
import 'services/database_helper.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'utils/currency_formatter.dart';

class CafeCalculatorApp extends StatefulWidget {
  const CafeCalculatorApp({super.key});

  @override
  State<CafeCalculatorApp> createState() => _CafeCalculatorAppState();
}

class _CafeCalculatorAppState extends State<CafeCalculatorApp> {
  static const int _taxPercent = 10;

  int _currentIndex = 0;
  final Map<String, int> _cart = {};
  final List<OrderHistory> _orderHistory = [];
  List<MenuItem> _cafeMenuItems = [];
  bool _isLoggedIn = false;
  int? _userId;
  String _businessName = 'Kalkulator Menu';
  int _reportRefreshToken = 0;
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final GlobalKey<MenuManagementPageState> _menuManagementKey =
      GlobalKey<MenuManagementPageState>();

  int get _subtotal {
    return _cafeMenuItems.fold(0, (sum, item) {
      return sum + (item.price * (_cart[item.id] ?? 0));
    });
  }

  int get _totalItems => _cart.values.fold(0, (sum, qty) => sum + qty);
  int get _tax => ((_subtotal * _taxPercent) / 100).round();
  int get _total => _subtotal + _tax;

  List<MenuItem> get _orderedItems {
    return _cafeMenuItems.where((item) => (_cart[item.id] ?? 0) > 0).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadMenuItems(userId: _userId, businessName: _businessName);
    await _loadOrderHistory(userId: _userId);
  }

  Future<void> _loadMenuItems({int? userId, String? businessName}) async {
    try {
      final menuCount = await _databaseHelper.getMenuCount(userId: userId);

      // Only auto-populate default menu for a specific business (e.g. "Kopi Nusantara")
      final isKopiNusantara =
          businessName != null &&
          businessName.toLowerCase().contains('kopi') &&
          businessName.toLowerCase().contains('nusantara');

      if (userId != null && menuCount == 0 && isKopiNusantara) {
        for (final item in cafeMenuItems) {
          await _databaseHelper.insertMenu(
            item.copyWith(id: 'u${userId}_${item.id}', userId: userId),
          );
        }
      }

      final items = await _databaseHelper.getAllMenuItems(userId: userId);
      if (items.isEmpty && userId == null) {
        // Keep original behavior for anonymous/default app install
        for (final item in cafeMenuItems) {
          await _databaseHelper.insertMenu(item);
        }
        final newItems = await _databaseHelper.getAllMenuItems();
        setState(() {
          _cafeMenuItems = newItems;
        });
      } else {
        setState(() {
          _cafeMenuItems = items;
        });
      }
    } catch (e) {
      print('Error loading menu items: $e');
      // Fallback to hardcoded menu
      setState(() {
        _cafeMenuItems = List.from(cafeMenuItems);
      });
    }
  }

  Future<void> _loadOrderHistory({int? userId}) async {
    final history = await _databaseHelper.getOrderHistory(
      limit: 100,
      userId: userId,
    );
    setState(() {
      _orderHistory.clear();
      _orderHistory.addAll(history);
    });
  }

  void _addItem(MenuItem item) {
    setState(() {
      _cart[item.id] = (_cart[item.id] ?? 0) + 1;
    });
  }

  void _removeItem(MenuItem item) {
    setState(() {
      final current = _cart[item.id] ?? 0;
      if (current <= 1) {
        _cart.remove(item.id);
      } else {
        _cart[item.id] = current - 1;
      }
    });
  }

  void _resetOrder() {
    setState(_cart.clear);
  }

  Future<void> _generateAndPrintPdf() async {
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
              pw.Center(
                child: pw.Text(
                  _businessName.toUpperCase(),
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
              ..._orderedItems.map((item) {
                final qty = _cart[item.id] ?? 0;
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
                        formatCurrency(item.price * qty),
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                );
              }),
              pw.Divider(thickness: 1),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 9)),
                  pw.Text(
                    formatCurrency(_subtotal),
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Pajak ($_taxPercent%)',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                  pw.Text(
                    formatCurrency(_tax),
                    style: const pw.TextStyle(fontSize: 9),
                  ),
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
                    formatCurrency(_total),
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

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Nota-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.pdf',
    );

    if (!mounted) return;

    // Save to database
    final itemsJson = jsonEncode(
      _orderedItems
          .map(
            (item) => {
              'name': item.name,
              'quantity': _cart[item.id],
              'price': item.price,
              'category': item.category,
            },
          )
          .toList(),
    );

    final orderHistory = OrderHistory(
      userId: _userId,
      items: itemsJson,
      subtotal: _subtotal,
      tax: _tax,
      total: _total,
      orderDate: DateTime.now(),
      customerName: null,
    );

    await _databaseHelper.insertOrderHistory(orderHistory);

    setState(() {
      _orderHistory.insert(0, orderHistory);
      _reportRefreshToken++;
    });

    _resetOrder();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nota berhasil dicetak & pesanan di-reset'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    // Reload menu items when navigating to menu or menu management pages
    if (index == 0) {
      _loadMenuItems(userId: _userId, businessName: _businessName);
    }
    if (index == 4) {
      _menuManagementKey.currentState?.refreshMenuItems();
    }
    if (index == 3) {
      setState(() {
        _reportRefreshToken++;
      });
    }
  }

  Future<void> _handleLoginSuccess(User user) async {
    context.read<ActiveUserProvider>().setUser(user);
    setState(() {
      _isLoggedIn = true;
      _userId = user.id;
      _businessName = user.businessName;
    });
    await _loadData();
  }

  void _handleLogout(BuildContext scaffoldContext) {
    showDialog(
      context: scaffoldContext,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF2E241A),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: const Text(
          'Apakah Anda yakin ingin logout dan keluar dari akun?',
          style: TextStyle(color: Color(0xFFA79B8D), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFFE5C97B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();

              if (mounted) {
                setState(() {
                  _isLoggedIn = false;
                  _userId = null;
                  _businessName = 'Kalkulator Menu';
                  _cart.clear();
                  _currentIndex = 0;
                });

                context.read<ActiveUserProvider>().clear();
              }
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator Menu',
      theme: ThemeData(primarySwatch: Colors.brown),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US')],
      home: _isLoggedIn
          ? Consumer<ActiveUserProvider>(
              builder: (context, activeUserProvider, _) {
                final displayBusinessName = activeUserProvider.businessName;
                return Scaffold(
                  appBar: AppBar(
                    backgroundColor: const Color(0xFF1A120E),
                    centerTitle: false,
                    titleSpacing: 16,
                    title: Text(
                      displayBusinessName,
                      style: const TextStyle(
                        color: Color(0xFFE5C97B),
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                    actions: [
                      if (activeUserProvider.role == 'admin')
                        IconButton(
                          icon: const Icon(
                            Icons.dashboard,
                            color: Color(0xFFE5C97B),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AdminDashboardPage(),
                              ),
                            );
                          },
                          tooltip: 'Dashboard Admin',
                        ),
                      IconButton(
                        icon: const Icon(
                          Icons.logout,
                          color: Color(0xFFE5C97B),
                        ),
                        onPressed: () => _handleLogout(context),
                        tooltip: 'Logout',
                      ),
                    ],
                  ),
                  body: IndexedStack(
                    index: _currentIndex,
                    children: [
                      CafeMenuPage(
                        cart: _cart,
                        cafeMenuItems: _cafeMenuItems,
                        onAddItem: _addItem,
                        onRemoveItem: _removeItem,
                        totalItems: _totalItems,
                        onNoMenuAction: () => _onPageChanged(4),
                      ),
                      OrderPage(
                        cart: _cart,
                        subtotal: _subtotal,
                        tax: _tax,
                        total: _total,
                        taxPercent: _taxPercent,
                        cafeMenuItems: _cafeMenuItems,
                        onAddItem: _addItem,
                        onRemoveItem: _removeItem,
                        onReset: _resetOrder,
                        onCheckout: _generateAndPrintPdf,
                      ),
                      HistoryPage(orderHistory: _orderHistory),
                      AnalyticsPage(
                        userId: _userId,
                        refreshToken: _reportRefreshToken,
                      ),
                      MenuManagementPage(
                        key: _menuManagementKey,
                        userId: _userId,
                      ),
                    ],
                  ),
                  bottomNavigationBar: BottomNavigationBar(
                    currentIndex: _currentIndex,
                    onTap: _onPageChanged,
                    backgroundColor: const Color(0xFF1A120E),
                    selectedItemColor: const Color(0xFFE5C97B),
                    unselectedItemColor: const Color(0xFFA79B8D),
                    type: BottomNavigationBarType.fixed,
                    items: [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.restaurant_menu_rounded),
                        label: 'Menu',
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5C97B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.restaurant_menu_rounded),
                        ),
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: 'Pesanan',
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5C97B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Badge(
                            label: Text('$_totalItems'),
                            child: const Icon(Icons.shopping_cart_outlined),
                          ),
                        ),
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.history_rounded),
                        label: 'Riwayat',
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5C97B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.history_rounded),
                        ),
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.analytics_outlined),
                        label: 'Laporan',
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5C97B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.analytics_outlined),
                        ),
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.settings_rounded),
                        label: 'Kelola',
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5C97B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.settings_rounded),
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : LoginPage(onLoginSuccess: _handleLoginSuccess),
    );
  }
}
