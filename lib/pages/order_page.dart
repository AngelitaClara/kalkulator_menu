import 'package:flutter/material.dart';
import '../utils/currency_formatter.dart';
import '../models/menu_item.dart';

enum PaymentMethod { cash, qris }

class OrderPage extends StatefulWidget {
  final Map<String, int> cart;
  final int subtotal;
  final int tax;
  final int total;
  final int taxPercent;
  final List<MenuItem> cafeMenuItems;
  final Function(MenuItem) onAddItem;
  final Function(MenuItem) onRemoveItem;
  final VoidCallback onReset;
  final void Function(int, PaymentMethod) onCheckout;

  const OrderPage({
    super.key,
    required this.cart,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.taxPercent,
    required this.cafeMenuItems,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onReset,
    required this.onCheckout,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final TextEditingController _paymentController = TextEditingController();
  int _paidAmount = 0;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _qrisVerified = false;

  int get _totalItems => widget.cart.values.fold(0, (sum, qty) => sum + qty);

  bool get _paymentIsEnough => _paidAmount >= widget.total;

  bool get _isCheckoutEnabled {
    if (_paymentMethod == PaymentMethod.qris) {
      return _qrisVerified && _totalItems > 0;
    }
    return _paymentIsEnough && _totalItems > 0;
  }

  List<MenuItem> get _orderedItems {
    return widget.cafeMenuItems
        .where((item) => (widget.cart[item.id] ?? 0) > 0)
        .toList();
  }

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Pesanan',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
            child: ElevatedButton.icon(
              onPressed: _totalItems == 0 ? null : widget.onReset,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D2117),
                foregroundColor: const Color(0xFFE5C97B),
                disabledBackgroundColor: const Color(
                  0xFF2D2117,
                ).withOpacity(0.5),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Reset', style: TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
      body: _totalItems == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Keranjang Anda Kosong',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orderedItems.length,
                    separatorBuilder: (context, index) =>
                        Divider(color: Colors.white.withOpacity(0.1)),
                    itemBuilder: (context, index) {
                      final item = _orderedItems[index];
                      final qty = widget.cart[item.id] ?? 0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      color: Color(0xFFE5C97B),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatCurrency(item.price),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2D2117),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => widget.onRemoveItem(item),
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Icon(
                                            Icons.remove,
                                            size: 16,
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            color: Color(0xFFE5C97B),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => widget.onAddItem(item),
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Icon(
                                            Icons.add,
                                            size: 16,
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  formatCurrency(item.price * qty),
                                  style: const TextStyle(
                                    color: Color(0xFFE5C97B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F160F),
                    border: Border(
                      top: BorderSide(color: Colors.white.withOpacity(0.08)),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    20 + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal',
                            style: TextStyle(
                              color: Color(0xFFA79B8D),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            formatCurrency(widget.subtotal),
                            style: const TextStyle(
                              color: Color(0xFFE5C97B),
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Pajak (${widget.taxPercent}%)',
                            style: const TextStyle(
                              color: Color(0xFFA79B8D),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            formatCurrency(widget.tax),
                            style: const TextStyle(
                              color: Color(0xFFE5C97B),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Color(0xFFA79B8D), height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL',
                            style: TextStyle(
                              color: Color(0xFFE5C97B),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            formatCurrency(widget.total),
                            style: const TextStyle(
                              color: Color(0xFFE5C97B),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<PaymentMethod>(
                              value: PaymentMethod.cash,
                              groupValue: _paymentMethod,
                              title: const Text(
                                'Tunai',
                                style: TextStyle(color: Color(0xFFE5C97B)),
                              ),
                              activeColor: const Color(0xFFE5C97B),
                              tileColor: const Color(0xFF2D2117),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _paymentMethod = value;
                                    _qrisVerified = false;
                                    _paymentController.text = '';
                                    _paidAmount = 0;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RadioListTile<PaymentMethod>(
                              value: PaymentMethod.qris,
                              groupValue: _paymentMethod,
                              title: const Text(
                                'QRIS',
                                style: TextStyle(color: Color(0xFFE5C97B)),
                              ),
                              activeColor: const Color(0xFFE5C97B),
                              tileColor: const Color(0xFF2D2117),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _paymentMethod = value;
                                    _qrisVerified = false;
                                    _paymentController.text = '';
                                    _paidAmount = widget.total;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_paymentMethod == PaymentMethod.cash) ...[
                        TextField(
                          controller: _paymentController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Color(0xFFE5C97B)),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF2D2117),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hintText: 'Masukkan uang bayar',
                            hintStyle: TextStyle(color: Colors.white54),
                            prefixText: 'Rp ',
                            prefixStyle: const TextStyle(
                              color: Color(0xFFE5C97B),
                            ),
                          ),
                          onChanged: (value) {
                            final parsed =
                                int.tryParse(
                                  value.replaceAll(RegExp(r'[^0-9]'), ''),
                                ) ??
                                0;
                            setState(() {
                              _paidAmount = parsed;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        if (_paidAmount > 0) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _paymentIsEnough ? 'Kembalian' : 'Kekurangan',
                                style: const TextStyle(
                                  color: Color(0xFFA79B8D),
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                formatCurrency(_paidAmount - widget.total),
                                style: TextStyle(
                                  color: _paymentIsEnough
                                      ? const Color(0xFFE5C97B)
                                      : Colors.redAccent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D2117),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'QRIS selected. Tandai pembayaran telah diverifikasi.',
                                style: TextStyle(
                                  color: Color(0xFFE5C97B),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Total Dibayar',
                                    style: TextStyle(
                                      color: Color(0xFFA79B8D),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    formatCurrency(widget.total),
                                    style: const TextStyle(
                                      color: Color(0xFFE5C97B),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _qrisVerified,
                                    onChanged: (value) {
                                      setState(() {
                                        _qrisVerified = value ?? false;
                                      });
                                    },
                                    fillColor: MaterialStateProperty.all(
                                      const Color(0xFFE5C97B),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Text(
                                      'Pembayaran QRIS telah diterima',
                                      style: TextStyle(
                                        color: Color(0xFFE5C97B),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: !_isCheckoutEnabled
                              ? null
                              : () => widget.onCheckout(
                                  _paymentMethod == PaymentMethod.qris
                                      ? widget.total
                                      : _paidAmount,
                                  _paymentMethod,
                                ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE5C97B),
                            foregroundColor: const Color(0xFF1A120E),
                          ),
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: const Text(
                            'Cetak Nota',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
