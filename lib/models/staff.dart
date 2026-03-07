class Staff {
  final String id;
  final String name;
  final bool active;

  Staff({
    required this.id,
    required this.name,
    this.active = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'active': active,
    };
  }

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String,
      name: json['name'] as String,
      active: json['active'] as bool? ?? true,
    );
  }

  Staff copyWith({
    String? id,
    String? name,
    bool? active,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      active: active ?? this.active,
    );
  }
}
