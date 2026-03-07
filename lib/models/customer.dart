class Customer {
  final String id;
  final String name;
  final String phone;
  final int totalVisits;
  final int totalHaircuts;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.totalVisits = 0,
    this.totalHaircuts = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'totalVisits': totalVisits,
      'totalHaircuts': totalHaircuts,
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      totalVisits: json['totalVisits'] as int? ?? 0,
      totalHaircuts: json['totalHaircuts'] as int? ?? 0,
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    int? totalVisits,
    int? totalHaircuts,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      totalVisits: totalVisits ?? this.totalVisits,
      totalHaircuts: totalHaircuts ?? this.totalHaircuts,
    );
  }
}
