class SalonSettings {
  final String name;
  final String logo;
  final bool gstEnabled;
  final double gstRate;
  final String billFooter;
  final String language;

  SalonSettings({
    required this.name,
    this.logo = '✂️',
    this.gstEnabled = true,
    this.gstRate = 18.0,
    this.billFooter = 'Thank you for visiting! Come again.',
    this.language = 'english',
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logo': logo,
      'gstEnabled': gstEnabled,
      'gstRate': gstRate,
      'billFooter': billFooter,
      'language': language,
    };
  }

  factory SalonSettings.fromJson(Map<String, dynamic> json) {
    return SalonSettings(
      name: json['name'] as String? ?? 'Premium Gents Salon',
      logo: json['logo'] as String? ?? '✂️',
      gstEnabled: json['gstEnabled'] as bool? ?? true,
      gstRate: (json['gstRate'] as num?)?.toDouble() ?? 18.0,
      billFooter: json['billFooter'] as String? ?? 'Thank you for visiting! Come again.',
      language: json['language'] as String? ?? 'english',
    );
  }

  SalonSettings copyWith({
    String? name,
    String? logo,
    bool? gstEnabled,
    double? gstRate,
    String? billFooter,
    String? language,
  }) {
    return SalonSettings(
      name: name ?? this.name,
      logo: logo ?? this.logo,
      gstEnabled: gstEnabled ?? this.gstEnabled,
      gstRate: gstRate ?? this.gstRate,
      billFooter: billFooter ?? this.billFooter,
      language: language ?? this.language,
    );
  }
}
