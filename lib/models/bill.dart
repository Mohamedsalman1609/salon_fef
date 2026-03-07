import 'customer.dart';
import 'cart_item.dart';

class Bill {
  final String id;
  final String billNumber;
  final DateTime date;
  final Customer? customer;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final bool gstEnabled;
  final double gstAmount;
  final double total;
  final double cashPaid;
  final double upiPaid;

  Bill({
    required this.id,
    required this.billNumber,
    required this.date,
    this.customer,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.gstEnabled = true,
    this.gstAmount = 0,
    required this.total,
    this.cashPaid = 0,
    this.upiPaid = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'billNumber': billNumber,
      'date': date.toIso8601String(),
      'customer': customer?.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'gstEnabled': gstEnabled,
      'gstAmount': gstAmount,
      'total': total,
      'cashPaid': cashPaid,
      'upiPaid': upiPaid,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as String,
      billNumber: json['billNumber'] as String,
      date: DateTime.parse(json['date'] as String),
      customer: json['customer'] != null
          ? Customer.fromJson(json['customer'] as Map<String, dynamic>)
          : null,
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      gstEnabled: json['gstEnabled'] as bool? ?? true,
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      cashPaid: (json['cashPaid'] as num?)?.toDouble() ?? 0,
      upiPaid: (json['upiPaid'] as num?)?.toDouble() ?? 0,
    );
  }

  double get totalPaid => cashPaid + upiPaid;
  double get change => totalPaid - total;
  double get pending => total - totalPaid;
}
