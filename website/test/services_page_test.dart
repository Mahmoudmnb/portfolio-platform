import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/services_page_client.dart';
import 'package:bro_tech_web/core/models/services_page_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('ServicesPageData', () {
    test('parses intro, ordered sections, CTA, headings, and SEO', () {
      final page = ServicesPageData.fromJson(_pageJson());

      expect(page.intro.highlightedText, 'Software');
      expect(visibleCards(page.highlights).map((item) => item.title), ['First', 'Second']);
      expect(visibleCards(page.solutions).map((item) => item.title), ['Solution']);
      expect(page.deliverySteps?.single.value, 'Specification');
      expect(page.sectionHeadings['solutions']?.title, 'Solutions');
      expect(page.cta?.buttonLabel, 'Contact');
      expect(page.seo.ogImage?.url, 'https://cdn.example.test/services-og.webp');
    });

    test('distinguishes missing arrays from explicit empty arrays', () {
      final missing = _pageJson();
      (missing['content'] as Map<String, dynamic>).remove('solutions');
      final empty = _pageJson();
      (empty['content'] as Map<String, dynamic>)['solutions'] = <Object>[];

      expect(ServicesPageData.fromJson(missing).solutions, isNull);
      expect(ServicesPageData.fromJson(empty).solutions, isEmpty);
    });

    test('filters hidden cards and rejects malformed required content', () {
      final page = ServicesPageData.fromJson(_pageJson());
      expect(visibleCards(page.highlights).map((item) => item.title), isNot(contains('Hidden')));

      final malformed = _pageJson();
      (malformed['content'] as Map<String, dynamic>)['intro'] = <String, dynamic>{};
      expect(() => ServicesPageData.fromJson(malformed), throwsFormatException);
    });
  });

  group('ServicesPageClient', () {
    test('decodes the page and ordered public services', () async {
      final client = ServicesPageClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          if (request.url.path.endsWith('/pages/services')) {
            return http.Response(jsonEncode({'data': _pageJson()}), 200);
          }
          expect(request.url.path, '/api/v1/services');
          expect(request.url.queryParameters['per_page'], '100');
          return http.Response(
            jsonEncode({
              'data': [
                _serviceJson(title: 'Second', order: 2),
                _serviceJson(title: 'First', order: 0),
              ],
            }),
            200,
          );
        }),
      );

      expect((await client.fetchPage())?.intro.title, 'From Idea to Software');
      expect((await client.fetchServices())?.map((item) => item.title), ['First', 'Second']);
    });

    test('skips malformed service records without losing valid records', () async {
      final client = ServicesPageClient(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': [
                {'title': 'Malformed'},
                _serviceJson(title: 'Valid', order: 0),
              ],
            }),
            200,
          ),
        ),
      );

      expect((await client.fetchServices())?.single.title, 'Valid');
    });

    test('returns null for unavailable and malformed responses', () async {
      for (final response in [
        http.Response('{}', 404),
        http.Response('{}', 500),
        http.Response('invalid', 200),
        http.Response('{"data": {}}', 200),
      ]) {
        final client = ServicesPageClient(client: MockClient((_) async => response));
        expect(await client.fetchPage(), isNull);
        expect(await client.fetchServices(), isNull);
      }
    });

    test('returns null for network errors and timeouts', () async {
      final failure = ServicesPageClient(client: MockClient((_) async => throw http.ClientException('offline')));
      final timeout = ServicesPageClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failure.fetchPage(), isNull);
      expect(await failure.fetchServices(), isNull);
      expect(await timeout.fetchPage(), isNull);
      expect(await timeout.fetchServices(), isNull);
    });
  });
}

Map<String, dynamic> _pageJson() => {
  'page_key': 'services',
  'content': {
    'intro': {
      'eyebrow': 'Services',
      'title': 'From Idea to Software',
      'highlighted_text': 'Software',
      'description': 'What we build.',
    },
    'highlights': [
      {'title': 'Second', 'sort_order': 2, 'is_visible': true},
      {'title': 'Hidden', 'sort_order': 1, 'is_visible': false},
      {'title': 'First', 'sort_order': 0, 'is_visible': true},
    ],
    'solutions': [
      {
        'title': 'Solution',
        'description': 'Solution description',
        'icon_key': 'school',
        'label': 'Footer',
      },
    ],
    'delivery_steps': [
      {
        'title': 'Plan',
        'description': 'Plan description',
        'icon_key': 'architecture',
        'label': '01 // DISCOVERY',
        'value': 'Specification',
      },
    ],
    'section_headings': {
      'solutions': {'eyebrow': 'Types', 'title': 'Solutions', 'description': 'Purpose-built.'},
    },
    'cta': {
      'eyebrow': 'Contact',
      'title': 'Build Together',
      'description': 'Tell us about it.',
      'button_label': 'Contact',
      'button_url': '/contact',
    },
  },
  'seo': {
    'title': 'Services',
    'meta_description': 'Services description',
    'canonical_url': '/services',
    'og_title': 'OG Services',
    'og_description': 'OG description',
    'twitter_title': 'Twitter Services',
    'twitter_description': 'Twitter description',
    'robots_index': true,
    'robots_follow': true,
    'og_image': {'url': 'https://cdn.example.test/services-og.webp', 'alt': 'Services'},
  },
};

Map<String, dynamic> _serviceJson({required String title, required int order}) => {
  'slug': title.toLowerCase(),
  'title': title,
  'description': '$title description',
  'sort_order': order,
  'cover': {'url': 'https://cdn.example.test/$title.webp', 'alt': '$title cover'},
};
