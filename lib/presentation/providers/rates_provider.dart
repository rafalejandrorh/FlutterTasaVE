import 'package:flutter/foundation.dart';

import '../../data/models/rate_snapshot.dart';
import '../../data/repositories/rate_repository.dart';

enum RatesStatus { idle, loading, ready, error }

class RatesProvider extends ChangeNotifier {
  RatesProvider({required this.repository});

  final RateRepository repository;

  RatesStatus status = RatesStatus.idle;
  RateSnapshot? snapshot;
  bool usingCache = false;
  String? errorMessage;

  bool get hasData => snapshot?.hasData == true;

  Future<void> loadRates({bool refresh = false}) async {
    status = RatesStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await repository.fetchLatest(forceRefresh: refresh);
      snapshot = result.snapshot;
      usingCache = result.fromCache;
      status = RatesStatus.ready;
    } catch (e) {
      errorMessage = e.toString();
      status = RatesStatus.error;
    }
    notifyListeners();
  }
}
