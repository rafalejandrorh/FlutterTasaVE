import 'rate.dart';

class RateSnapshot {
  RateSnapshot({required this.rates, required this.fetchedAt});

  final List<Rate> rates;
  final DateTime fetchedAt;

  bool get hasData => rates.isNotEmpty;

  factory RateSnapshot.fromJson(Map<String, dynamic> json) {
    final ratesJson = json['rates'] as List<dynamic>? ?? [];
    return RateSnapshot(
      rates: ratesJson.map((e) => Rate.fromJson(e as Map<String, dynamic>)).toList(),
      fetchedAt: DateTime.tryParse(json['fetchedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'rates': rates.map((r) => r.toJson()).toList(),
        'fetchedAt': fetchedAt.toIso8601String(),
      };
}
