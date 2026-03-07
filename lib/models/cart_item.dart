class CartItem {
  final String id;
  final String serviceId;
  final String serviceName;
  final double price;
  final int quantity;
  final String staffId;
  final String staffName;

  CartItem({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.price,
    this.quantity = 1,
    this.staffId = '',
    this.staffName = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'price': price,
      'quantity': quantity,
      'staffId': staffId,
      'staffName': staffName,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int? ?? 1,
      staffId: json['staffId'] as String? ?? '',
      staffName: json['staffName'] as String? ?? '',
    );
  }

  CartItem copyWith({
    String? id,
    String? serviceId,
    String? serviceName,
    double? price,
    int? quantity,
    String? staffId,
    String? staffName,
  }) {
    return CartItem(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
    );
  }

  double get total => price * quantity;
}
