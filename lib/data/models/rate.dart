class Rate {
  Rate({
    required this.source,
    required this.pair,
    required this.value,
    required this.updatedAt,
    this.delta24h,
  });

  final String source; // e.g., BCV, Binance P2P
  final String pair; // e.g., USD/VES
  final double value; // quoted in VES per unit of base
  final DateTime updatedAt;
  final double? delta24h; // percentage change vs. previous day

  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      source: json['source'] as String? ?? 'Unknown',
      pair: json['pair'] as String? ?? 'USD/VES',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      delta24h: (json['delta24h'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'source': source,
        'pair': pair,
        'value': value,
        'updatedAt': updatedAt.toIso8601String(),
        if (delta24h != null) 'delta24h': delta24h,
      };
}
