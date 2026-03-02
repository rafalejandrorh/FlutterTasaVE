import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rate_snapshot.dart';

class RateApiService {
  RateApiService({required this.client, required this.baseUrl});

  final http.Client client;
  final String baseUrl;

  Future<RateSnapshot> fetchLatest() async {
    final uri = Uri.parse('$baseUrl/rates/latest');
    final response = await client.get(uri, headers: {'accept': 'application/json'});
    if (response.statusCode != 200) {
      throw Exception('Error ${response.statusCode} al obtener tasas');
    }

    final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
    return RateSnapshot.fromJson(body);
  }
}
