import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/services_page_data.dart';
import '../utils/app_constants.dart';

class ServicesPageClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  ServicesPageClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client();

  Future<ServicesPageData?> fetchPage() async {
    try {
      final response = await _get('$baseUrl/pages/services');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      return ServicesPageData.fromJson(Map<String, dynamic>.from(decoded['data'] as Map));
    } on Object {
      return null;
    }
  }

  Future<List<PublicService>?> fetchServices() async {
    try {
      final response = await _get('$baseUrl/services?per_page=100');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! List) return null;
      final services = <PublicService>[];
      for (final item in decoded['data'] as List) {
        if (item is! Map) continue;
        try {
          final service = PublicService.fromJson(Map<String, dynamic>.from(item));
          if (service.isUsable) services.add(service);
        } on Object {
          continue;
        }
      }
      services.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return services;
    } on Object {
      return null;
    }
  }

  Future<http.Response> _get(String url) =>
      _client.get(Uri.parse(url), headers: const {'Accept': 'application/json'}).timeout(timeout);
}
