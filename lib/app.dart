import 'package:flutter/material.dart';
import 'dart:convert';
import 'pages/cafe_menu_page.dart';
import 'pages/order_page.dart';
import 'pages/history_page.dart';
import 'pages/login_page.dart';
import 'data/menu_data.dart';
import 'models/menu_item.dart';
import 'models/order_history.dart';
import 'services/database_helper.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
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
  bool _isLoggedIn = false;
  String? _userEmail;
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  int get _subtotal {
    return cafeMenuItems.fold(0, (sum, item) {
      return sum + (item.price * (_cart[item.id] ?? 0));
    });
  }

  int get _totalItems => _cart.values.fold(0, (sum, qty) => sum + qty);
  int get _tax => ((_subtotal * _taxPercent) / 100).round();
  int get _total => _subtotal + _tax;

  List<MenuItem> get _orderedItems {
    return cafeMenuItems.where((item) => (_cart[item.id] ?? 0) > 0).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadOrderHistory();
  }

  Future<void> _loadOrderHistory() async {
    final history = await _databaseHelper.getOrderHistory(limit: 100);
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
        margin: const pw.EdgeInsets.symmetric(horizontal: 5 * PdfPageFormat.mm, vertical: 8 * PdfPageFormat.mm),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('KOPI NUSANTARA', 
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Center(child: pw.Text(dateText, style: const pw.TextStyle(fontSize: 8))),
              pw.Divider(thickness: 1),
              ..._orderedItems.map((item) {
                final qty = _cart[item.id] ?? 0;
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(child: pw.Text('${item.name} x$qty', style: const pw.TextStyle(fontSize: 9))),
                      pw.Text(formatCurrency(item.price * qty), style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                );
              }),
              pw.Divider(thickness: 1),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: const pw.TextStyle(fontSize: 9)),
                  pw.Text(formatCurrency(_subtotal), style: const pw.TextStyle(fontSize: 9)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Pajak ($_taxPercent%)', style: const pw.TextStyle(fontSize: 9)),
                  pw.Text(formatCurrency(_tax), style: const pw.TextStyle(fontSize: 9)),
                ],
              ),
              pw.Divider(thickness: 1),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text(formatCurrency(_total), style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Center(child: pw.Text('Terima Kasih Atas Kunjungan Anda', 
                  style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic))),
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
      _orderedItems.map((item) => {
        'name': item.name,
        'quantity': _cart[item.id],
        'price': item.price,
      }).toList(),
    );

    final orderHistory = OrderHistory(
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
  }

  void _handleLoginSuccess(String email, String role) {
    setState(() {
      _isLoggedIn = true;
      _userEmail = email;
    });
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2E241A),
        title: const Text(
          'Logout?',
          style: TextStyle(color: Color(0xFFE5C97B)),
        ),
        content: const Text(
          'Apakah Anda yakin ingin logout?',
          style: TextStyle(color: Color(0xFFA79B8D)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Color(0xFFE5C97B))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isLoggedIn = false;
                _userEmail = null;
                _cart.clear();
                _currentIndex = 0;
              });
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Kalkulator Cafe',
        theme: ThemeData(primarySwatch: Colors.brown),
        home: LoginPage(
          onLoginSuccess: _handleLoginSuccess,
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator Cafe',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: ScaffoldMessenger(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF1A120E),
            title: Row(
              children: [
                const Text(
                  'Kopi Nusantara',
                  style: TextStyle(
                    color: Color(0xFFE5C97B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_userEmail != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      'User: $_userEmail',
                      style: const TextStyle(
                        color: Color(0xFFA79B8D),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Color(0xFFE5C97B)),
                onPressed: _handleLogout,
                tooltip: 'Logout',
              ),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              CafeMenuPage(
                cart: _cart,
                cafeMenuItems: cafeMenuItems,
                onAddItem: _addItem,
                onRemoveItem: _removeItem,
                totalItems: _totalItems,
              ),
              OrderPage(
                cart: _cart,
                subtotal: _subtotal,
                tax: _tax,
                total: _total,
                taxPercent: _taxPercent,
                cafeMenuItems: cafeMenuItems,
                onAddItem: _addItem,
                onRemoveItem: _removeItem,
                onReset: _resetOrder,
                onCheckout: _generateAndPrintPdf,
              ),
              HistoryPage(
                orderHistory: _orderHistory,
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5C97B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.restaurant_menu_rounded),
                ),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.shopping_cart_outlined),
                label: 'Pesanan',
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5C97B).withValues(alpha: 0.2),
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5C97B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.history_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}