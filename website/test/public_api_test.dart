import 'dart:convert';

import 'package:bro_tech_web/core/api/public_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('follows collection pagination and keeps project fields null-safe', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      final page = request.url.queryParameters['page'];
      return http.Response(
        jsonEncode({
          'data': page == '1' ? [_project(1, 'one')] : [_project(2, 'two')],
          'meta': {'last_page': 2},
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final projects = await PublicApi(client: client).projects();

    expect(projects.map((project) => project.slug), ['one', 'two']);
    expect(projects.first.category, isNull);
    expect(projects.first.cover, isNull);
    expect(requests, hasLength(2));
    expect(requests.first.queryParameters['kind'], 'project');
  });

  test('maps validation errors without exposing request content', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'message': 'Invalid data.',
          'errors': {
            'email': ['Invalid email.'],
          },
        }),
        422,
        headers: {'content-type': 'application/json'},
      ),
    );

    expect(
      () => PublicApi(client: client).inquiry(name: 'A', email: 'bad', subject: 'Hi', message: 'Private'),
      throwsA(isA<ApiFailure>().having((failure) => failure.errors['email'], 'email error', ['Invalid email.'])),
    );
  });

  test('parses Retry-After for rate limits', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'message': 'Slow down.'}),
        429,
        headers: {'retry-after': '45'},
      ),
    );

    expect(
      () => PublicApi(client: client).projects(),
      throwsA(isA<ApiFailure>().having((failure) => failure.retryAfter, 'retry delay', const Duration(seconds: 45))),
    );
  });
}

Map<String, Object?> _project(int id, String slug) => {
  'id': id,
  'kind': 'project',
  'slug': slug,
  'title': 'Project $id',
  'summary': null,
  'featured': false,
  'sort_order': 0,
  'cover': null,
  'category': null,
  'technologies': [],
  'platforms': [],
  'store_links': [],
};
