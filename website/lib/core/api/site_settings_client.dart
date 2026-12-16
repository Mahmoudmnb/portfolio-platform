import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/site_settings.dart';
import '../utils/app_constants.dart';

class SiteSettingsClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  SiteSettingsClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client();

  Future<SiteSettings?> fetch() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/site-settings'), headers: const {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      return SiteSettings.fromJson(Map<String, dynamic>.from(decoded['data'] as Map));
    } on Object {
      return null;
    }
  }
}
