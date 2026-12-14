import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/projects_page_data.dart';
import '../utils/app_constants.dart';

class ProjectsPageClient {
  final http.Client _client;
  final Duration timeout;
  final String baseUrl;

  ProjectsPageClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client();

  Future<ProjectsPageData?> fetchPage() async {
    try {
      final response = await _get('$baseUrl/pages/projects');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      final data = Map<String, dynamic>.from(decoded['data'] as Map);
      if (data['is_published'] == false) return null;
      if (data['status'] is String) {
        final status = (data['status'] as String).toLowerCase();
        if (status == 'draft' || status == 'unpublished') return null;
      }
      return ProjectsPageData.fromJson(data);
    } on Object {
      return null;
    }
  }

  Future<List<ProjectSummary>?> fetchProjects() async {
    try {
      final response = await _get('$baseUrl/entries?kind=project&per_page=100');
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! List) return null;
      final projects = <ProjectSummary>[];
      for (final item in decoded['data'] as List) {
        if (item is! Map) continue;
        try {
          final project = ProjectSummary.fromJson(Map<String, dynamic>.from(item));
          if (project.isUsable) projects.add(project);
        } on Object {
          continue;
        }
      }
      projects.sort((a, b) {
        if (a.featured != b.featured) return a.featured ? -1 : 1;
        return a.sortOrder.compareTo(b.sortOrder);
      });
      return projects;
    } on Object {
      return null;
    }
  }

  Future<http.Response> _get(String url) =>
      _client.get(Uri.parse(url), headers: const {'Accept': 'application/json'}).timeout(timeout);
}
