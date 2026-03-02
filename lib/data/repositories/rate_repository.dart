import '../models/rate_snapshot.dart';
import '../services/rate_api_service.dart';
import '../services/rate_local_cache.dart';

class RatesResult {
  RatesResult({required this.snapshot, required this.fromCache});

  final RateSnapshot snapshot;
  final bool fromCache;
}

class RateRepository {
  RateRepository({required this.api, required this.cache});

  final RateApiService api;
  final RateLocalCache cache;

  Future<RatesResult> fetchLatest({bool forceRefresh = false}) async {
    if (forceRefresh) {
      return _fetchAndCache();
    }

    try {
      return await _fetchAndCache();
    } catch (_) {
      final cached = await cache.read();
      if (cached != null) {
        return RatesResult(snapshot: cached, fromCache: true);
      }
      rethrow;
    }
  }

  Future<RatesResult> _fetchAndCache() async {
    final snapshot = await api.fetchLatest();
    await cache.save(snapshot);
    return RatesResult(snapshot: snapshot, fromCache: false);
  }
}
