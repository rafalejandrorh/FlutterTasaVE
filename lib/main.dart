import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/repositories/rate_repository.dart';
import 'data/services/rate_api_service.dart';
import 'data/services/rate_local_cache.dart';

void main() {
  final client = http.Client();
  final apiService = RateApiService(client: client, baseUrl: AppConfig.apiBaseUrl);
  final repository = RateRepository(api: apiService, cache: RateLocalCache());

  runApp(TasaApp(repository: repository));
}
