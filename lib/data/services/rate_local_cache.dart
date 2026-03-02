import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/rate_snapshot.dart';

class RateLocalCache {
  static const _key = 'cached_rate_snapshot';

  Future<void> save(RateSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(snapshot.toJson());
    await prefs.setString(_key, jsonString);
  }

  Future<RateSnapshot?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return null;
    final Map<String, dynamic> body = jsonDecode(jsonString) as Map<String, dynamic>;
    return RateSnapshot.fromJson(body);
  }
}
