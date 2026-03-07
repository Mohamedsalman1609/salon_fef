class Service {
  final String id;
  final String name;
  final String category;
  final double price;
  final bool isStartsFrom;
  final String? image; // Base64 string or URL

  Service({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.isStartsFrom = false,
    this.image,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'isStartsFrom': isStartsFrom,
      'image': image,
    };
  }

  // Create from JSON
  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      isStartsFrom: json['isStartsFrom'] as bool? ?? false,
      image: json['image'] as String?,
    );
  }

  // Create a copy with updated fields
  Service copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    bool? isStartsFrom,
    String? image,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      isStartsFrom: isStartsFrom ?? this.isStartsFrom,
      image: image ?? this.image,
    );
  }
}
