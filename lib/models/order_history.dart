class OrderHistory {
  final String? id;
  final String? userId;
  final String items; // JSON string of ordered items
  final int subtotal;
  final int tax;
  final int total;
  final DateTime orderDate;
  final String? customerName;

  OrderHistory({
    this.id,
    this.userId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.orderDate,
    this.customerName,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'items': items,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'order_date': orderDate.toIso8601String(),
      'customer_name': customerName,
    };
  }

  factory OrderHistory.fromMap(Map<String, dynamic> map) {
    return OrderHistory(
      id: map['id']?.toString(),
      userId: map['user_id']?.toString(),
      items: map['items'] as String,
      subtotal: map['subtotal'] as int,
      tax: map['tax'] as int,
      total: map['total'] as int,
      orderDate: DateTime.parse(map['order_date'] as String),
      customerName: map['customer_name'] as String?,
    );
  }
}
