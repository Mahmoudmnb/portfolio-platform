import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/about_page_data.dart';
import '../models/team_member.dart';
import '../utils/app_constants.dart';

class AboutPageClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  AboutPageClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client();

  Future<AboutPageData?> fetchPage() async {
    try {
      final response = await _get('$baseUrl/pages/about');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      final data = Map<String, dynamic>.from(decoded['data'] as Map);
      if (data['is_published'] == false) return null;
      if (data['status'] is String) {
        final status = (data['status'] as String).toLowerCase();
        if (status == 'draft' || status == 'unpublished') return null;
      }
      return AboutPageData.fromJson(data);
    } on Object {
      return null;
    }
  }

  Future<List<TeamMember>?> fetchTeamMembers() async {
    try {
      final response = await _get('$baseUrl/team-members?per_page=100');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! List) return null;
      final members = <TeamMember>[];
      for (final item in decoded['data'] as List) {
        if (item is! Map) continue;
        try {
          final member = TeamMember.fromJson(Map<String, dynamic>.from(item));
          if (member.name.trim().isNotEmpty &&
              member.roleTitle.trim().isNotEmpty &&
              member.bio.trim().isNotEmpty &&
              member.photo?.url.trim().isNotEmpty == true) {
            members.add(member);
          }
        } on Object {
          continue;
        }
      }
      members.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return members;
    } on Object {
      return null;
    }
  }

  Future<http.Response> _get(String url) =>
      _client.get(Uri.parse(url), headers: const {'Accept': 'application/json'}).timeout(timeout);
}
