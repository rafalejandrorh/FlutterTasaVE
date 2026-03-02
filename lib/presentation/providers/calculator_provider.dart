import 'package:flutter/foundation.dart';

import '../../data/models/rate.dart';
import '../../data/models/rate_snapshot.dart';

class CalculatorProvider extends ChangeNotifier {
  double amount = 100;
  String baseCurrency = 'VES';

  void setAmount(double value) {
    amount = value;
    notifyListeners();
  }

  void setBaseCurrency(String currency) {
    baseCurrency = currency;
    notifyListeners();
  }

  Map<String, double> computeConversions(RateSnapshot snapshot) {
    final ratesMap = _vesPerUnitByCurrency(snapshot.rates);
    if (ratesMap.isEmpty) return {};

    final result = <String, double>{};
    for (final currency in ratesMap.keys) {
      result[currency] = _convert(amount, from: baseCurrency, to: currency, rates: ratesMap) ?? 0;
    }
    result['VES'] = _convert(amount, from: baseCurrency, to: 'VES', rates: ratesMap) ?? amount;
    return result;
  }

  Map<String, double> _vesPerUnitByCurrency(List<Rate> rates) {
    final map = <String, double>{};
    for (final rate in rates) {
      final base = rate.pair.split('/').first.trim().toUpperCase();
      map[base] = rate.value;
    }
    return map;
  }

  double? _convert(double input,
      {required String from, required String to, required Map<String, double> rates}) {
    final upperFrom = from.toUpperCase();
    final upperTo = to.toUpperCase();
    if (upperFrom == upperTo) return input;

    double? vesPerFrom = upperFrom == 'VES' ? 1 : rates[upperFrom];
    double? vesPerTo = upperTo == 'VES' ? 1 : rates[upperTo];
    if (vesPerFrom == null || vesPerTo == null) return null;

    // Convert origin to VES
    final amountInVes = upperFrom == 'VES' ? input : input * vesPerFrom;
    // Convert VES to target
    return upperTo == 'VES' ? amountInVes : amountInVes / vesPerTo;
  }
}
