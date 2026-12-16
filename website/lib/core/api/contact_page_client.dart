import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/contact_page_data.dart';
import '../utils/app_constants.dart';

class ContactPageClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  ContactPageClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client();

  Future<ContactPageData?> fetch() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/pages/contact'), headers: const {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      final data = Map<String, dynamic>.from(decoded['data'] as Map);
      if (data['is_published'] == false) return null;
      if (data['status'] is String) {
        final status = (data['status'] as String).toLowerCase();
        if (status == 'draft' || status == 'unpublished') return null;
      }
      return ContactPageData.fromJson(data);
    } on Object {
      return null;
    }
  }
}
