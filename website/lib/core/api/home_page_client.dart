import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/home_page_data.dart';
import '../utils/app_constants.dart';

class HomePageClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  HomePageClient({http.Client? client, this.timeout = const Duration(seconds: 5), this.baseUrl = AppConstants.baseUrl})
    : _client = client ?? http.Client();

  Future<HomePageData?> fetch() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/pages/home'), headers: const {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      return HomePageData.fromJson(Map<String, dynamic>.from(decoded['data'] as Map));
    } on Object {
      return null;
    }
  }
}
