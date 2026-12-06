import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content.dart';
import '../models/project.dart';
import '../models/team_member.dart';
import '../utils/app_constants.dart';

enum ApiFailureKind { notFound, validation, rateLimited, server, network, malformed }

class ApiFailure implements Exception {
  const ApiFailure(this.kind, this.message, {this.retryAfter, this.errors = const {}});
  final ApiFailureKind kind;
  final String message;
  final Duration? retryAfter;
  final Map<String, List<String>> errors;
  @override
  String toString() => message;
}

class PublicApi {
  PublicApi({http.Client? client, this.timeout = const Duration(seconds: 8)}) : _client = client ?? http.Client();
  final http.Client _client;
  final Duration timeout;

  Future<SiteSettings> siteSettings() async => SiteSettings.fromJson(await _getData('site-settings'));
  Future<PageContent> page(String key) async => PageContent.fromJson(await _getData('pages/$key'));
  Future<Project> project(String slug) async => Project.fromJson(await _getData('entries/$slug'));
  Future<List<Project>> projects() => _all('entries', Project.fromJson, query: {'kind': 'project'});
  Future<List<TeamMember>> teamMembers() => _all('team-members', TeamMember.fromJson);
  Future<List<ServiceItem>> services() => _all('services', ServiceItem.fromJson);

  Future<void> inquiry({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    await _request(
      'POST',
      'inquiries',
      body: {
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
        'source_page': '/contact',
        'website': '',
      },
    );
  }

  Future<void> analytics({required String eventName, required String path, int? entryId, String? referrer}) async {
    if (!AppConstants.analyticsEnabled) {
      return;
    }
    final body = <String, Object>{'event_name': eventName, 'path': path};
    if (entryId != null) {
      body['entry_id'] = entryId;
    }
    final referrerUri = referrer == null ? null : Uri.tryParse(referrer);
    if (referrerUri != null && (referrerUri.scheme == 'http' || referrerUri.scheme == 'https')) {
      body['referrer'] = referrerUri.replace(query: null, fragment: null).toString();
    }
    await _request('POST', 'analytics/events', body: body);
  }

  Future<List<T>> _all<T>(String path, T Function(JsonMap) decode, {Map<String, String>? query}) async {
    final result = <T>[];
    var page = 1;
    while (true) {
      final response = await _request('GET', path, query: {...?query, 'page': '$page', 'per_page': '100'});
      final data = response['data'];
      if (data is! List) {
        throw const ApiFailure(ApiFailureKind.malformed, 'The API returned an invalid collection.');
      }
      result.addAll(data.map((item) => decode(jsonObject(item, 'collection item'))));
      final meta = response['meta'];
      if (meta is! Map || page >= (meta['last_page'] as int? ?? page)) {
        break;
      }
      page++;
    }
    return result;
  }

  Future<JsonMap> _getData(String path) async {
    final response = await _request('GET', path);
    return jsonObject(response['data'], 'data');
  }

  Future<JsonMap> _request(String method, String path, {Map<String, String>? query, Map<String, Object>? body}) async {
    try {
      final uri = AppConstants.apiUri(path, query);
      final headers = {'Accept': 'application/json', if (body != null) 'Content-Type': 'application/json'};
      final response = method == 'POST'
          ? await _client.post(uri, headers: headers, body: jsonEncode(body)).timeout(timeout)
          : await _client.get(uri, headers: headers).timeout(timeout);
      final decoded = _decode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }
      final message = decoded['message'] as String? ?? 'The request could not be completed.';
      if (response.statusCode == 404) {
        throw ApiFailure(ApiFailureKind.notFound, message);
      }
      if (response.statusCode == 422) {
        throw ApiFailure(ApiFailureKind.validation, message, errors: _errors(decoded['errors']));
      }
      if (response.statusCode == 429) {
        throw ApiFailure(ApiFailureKind.rateLimited, message, retryAfter: _retryAfter(response.headers['retry-after']));
      }
      throw ApiFailure(ApiFailureKind.server, message);
    } on ApiFailure {
      rethrow;
    } on FormatException catch (_) {
      throw const ApiFailure(ApiFailureKind.malformed, 'The API returned malformed JSON.');
    } on TimeoutException catch (_) {
      throw const ApiFailure(ApiFailureKind.network, 'The API request timed out.');
    } on http.ClientException catch (_) {
      throw const ApiFailure(ApiFailureKind.network, 'The API could not be reached.');
    }
  }

  JsonMap _decode(String body) {
    final value = jsonDecode(body);
    return jsonObject(value, 'response');
  }

  Map<String, List<String>> _errors(Object? value) {
    if (value is! Map) return const {};
    return value.map(
      (key, messages) => MapEntry('$key', messages is List ? messages.map((e) => '$e').toList() : ['$messages']),
    );
  }

  Duration? _retryAfter(String? value) {
    final seconds = int.tryParse(value ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }
}
