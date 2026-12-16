import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/about_page_client.dart';
import 'package:bro_tech_web/core/models/about_page_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('AboutPageData', () {
    test('parses all sections, headings, CTA, and SEO', () {
      final page = AboutPageData.fromJson(_pageJson());

      expect(page.intro.highlightedText, 'Serious Software.');
      expect(page.visible(page.highlights)!.map((item) => item.title), ['Direct', 'Craft']);
      expect(page.visible(page.principles)!.single.title, 'Product First');
      expect(page.visible(page.journeyPhases)!.single.value, 'Discovery');
      expect(page.visible(page.philosophyItems)!.single.label, '01');
      expect(page.visible(page.specializations)!.single.title, 'Mobile');
      expect(page.sectionHeadings['team_members']?.title, 'Small by design');
      expect(page.cta?.buttonUrl, '/contact');
      expect(page.seo.ogImage?.url, 'https://cdn.example.test/about.webp');
    });

    test('distinguishes missing sections from explicit empty sections', () {
      final missing = _pageJson();
      (missing['content'] as Map<String, dynamic>).remove('principles');
      final empty = _pageJson();
      (empty['content'] as Map<String, dynamic>)['principles'] = <Object>[];

      expect(AboutPageData.fromJson(missing).principles, isNull);
      expect(AboutPageData.fromJson(empty).principles, isEmpty);
    });

    test('filters hidden cards and skips malformed collection records', () {
      final json = _pageJson();
      (json['content'] as Map<String, dynamic>)['principles'] = <Object>[
        {'description': 'Missing title'},
        {'title': 'Hidden', 'is_visible': false},
        {'title': 'Visible', 'sort_order': 2},
      ];

      expect(
        AboutPageData.fromJson(json)
            .visible(
              AboutPageData.fromJson(json).principles,
            )!
            .map((item) => item.title),
        ['Visible'],
      );
    });
  });

  group('AboutPageClient', () {
    test('requests and decodes the page and ordered team members', () async {
      final client = AboutPageClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          expect(request.headers['Accept'], 'application/json');
          if (request.url.path.endsWith('/pages/about')) {
            return http.Response(jsonEncode({'data': _pageJson()}), 200);
          }
          expect(request.url.path, '/api/v1/team-members');
          expect(request.url.queryParameters['per_page'], '100');
          return http.Response(
            jsonEncode({
              'data': [
                _memberJson(name: 'Second', order: 2),
                {'name': 'Malformed'},
                _memberJson(name: 'First', order: 0),
              ],
            }),
            200,
          );
        }),
      );

      expect((await client.fetchPage())?.intro.title, 'Small Team. Serious Software.');
      expect((await client.fetchTeamMembers())?.map((member) => member.name), ['First', 'Second']);
    });

    test('returns null for unavailable, unpublished, and malformed pages', () async {
      final unpublished = _pageJson()..['status'] = 'draft';
      for (final response in [
        http.Response(jsonEncode({'data': unpublished}), 200),
        http.Response('{}', 404),
        http.Response('{}', 500),
        http.Response('invalid', 200),
        http.Response('{"data": []}', 200),
      ]) {
        final client = AboutPageClient(client: MockClient((_) async => response));
        expect(await client.fetchPage(), isNull);
      }
    });

    test('handles page and team failures independently', () async {
      final client = AboutPageClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/pages/about')) {
            return http.Response(jsonEncode({'data': _pageJson()}), 200);
          }
          throw http.ClientException('team offline');
        }),
      );

      expect(await client.fetchPage(), isNotNull);
      expect(await client.fetchTeamMembers(), isNull);
    });

    test('returns null for network errors and timeouts', () async {
      final failure = AboutPageClient(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      final timeout = AboutPageClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failure.fetchPage(), isNull);
      expect(await failure.fetchTeamMembers(), isNull);
      expect(await timeout.fetchPage(), isNull);
      expect(await timeout.fetchTeamMembers(), isNull);
    });

    test('preserves a successful empty team collection', () async {
      final client = AboutPageClient(
        client: MockClient((_) async => http.Response('{"data": []}', 200)),
      );

      expect(await client.fetchTeamMembers(), isEmpty);
    });
  });
}

Map<String, dynamic> _pageJson() => {
  'page_key': 'about',
  'content': {
    'intro': {
      'eyebrow': 'ABOUT BROTHERS-TECH',
      'title': 'Small Team. Serious Software.',
      'highlighted_text': 'Serious Software.',
      'description': 'Practical software.',
    },
    'highlights': [
      {'title': 'Craft', 'sort_order': 2},
      {'title': 'Hidden', 'sort_order': 1, 'is_visible': false},
      {'title': 'Direct', 'sort_order': 0},
    ],
    'principles': [
      {'title': 'Product First', 'description': 'Outcomes', 'label': 'FOCUS'},
    ],
    'journey_phases': [
      {'title': 'Learn', 'description': 'Understand', 'label': 'PHASE 01', 'value': 'Discovery'},
    ],
    'philosophy_items': [
      {'title': 'Solve', 'description': 'Value', 'label': '01'},
    ],
    'specializations': [
      {'title': 'Mobile'},
    ],
    'section_headings': {
      'principles': {'title': 'Principles'},
      'team_members': {'title': 'Small by design'},
    },
    'cta': {
      'title': 'Build together',
      'button_label': 'Contact',
      'button_url': '/contact',
    },
  },
  'seo': {
    'title': 'About',
    'meta_description': 'About description',
    'canonical_url': '/about',
    'og_title': 'OG About',
    'og_description': 'OG description',
    'twitter_title': 'Twitter About',
    'twitter_description': 'Twitter description',
    'robots_index': true,
    'robots_follow': true,
    'og_image': {'url': 'https://cdn.example.test/about.webp', 'alt': 'About'},
  },
};

Map<String, dynamic> _memberJson({required String name, required int order}) => {
  'id': order + 1,
  'slug': name.toLowerCase(),
  'name': name,
  'role_title': 'Engineer',
  'bio': '$name bio',
  'sort_order': order,
  'photo': {
    'id': order + 10,
    'width': 800,
    'height': 800,
    'url': 'https://cdn.example.test/$name.webp',
    'thumbnail_url': 'https://cdn.example.test/$name-thumb.webp',
  },
  'links': [
    {'label': 'GitHub', 'url': 'https://github.com/example', 'sort_order': 0},
  ],
  'created_at': '2026-12-14T00:00:00Z',
  'updated_at': '2026-12-14T00:00:00Z',
};
