import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasa_ve/app.dart';
import 'package:tasa_ve/core/config/app_config.dart';
import 'package:tasa_ve/data/models/rate.dart';
import 'package:tasa_ve/data/models/rate_snapshot.dart';
import 'package:tasa_ve/data/repositories/rate_repository.dart';
import 'package:tasa_ve/data/services/rate_api_service.dart';
import 'package:tasa_ve/data/services/rate_local_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Muestra tasas y calculadora', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final repository = RateRepository(
      api: _FakeRateApiService(),
      cache: RateLocalCache(),
    );

    await tester.pumpWidget(TasaApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text(AppConfig.appName), findsOneWidget);
    expect(find.textContaining('Ultima actualización'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}

class _FakeRateApiService extends RateApiService {
  _FakeRateApiService() : super(client: _FakeClient(), baseUrl: '');

  @override
  Future<RateSnapshot> fetchLatest() async {
    return RateSnapshot(
      rates: [
        Rate(
          source: 'BCV',
          pair: 'USD/VES',
          value: 40.0,
          updatedAt: DateTime.now(),
          delta24h: 0.5,
        ),
        Rate(
          source: 'BCV',
          pair: 'EUR/VES',
          value: 44.0,
          updatedAt: DateTime.now(),
          delta24h: -0.1,
        ),
        Rate(
          source: 'Binance P2P',
          pair: 'USDT/VES',
          value: 40.5,
          updatedAt: DateTime.now(),
          delta24h: 0.2,
        ),
      ],
      fetchedAt: DateTime.now(),
    );
  }
}

class _FakeClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw UnimplementedError();
  }
}
