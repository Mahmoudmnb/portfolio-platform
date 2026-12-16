import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/home_page_client.dart';
import 'package:bro_tech_web/core/models/home_page_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('HomePageData', () {
    test('parses complete content, SEO, and featured projects', () {
      final page = HomePageData.fromJson(_pageJson());

      expect(page.hero.highlightedText, 'Forward');
      expect(page.visible(page.metrics).map((card) => card.title), ['First', 'Second']);
      expect(page.featuredProjects.single.title, 'Project');
      expect(page.featuredProjects.single.technologies, ['Dart']);
      expect(page.seo.ogImage?.url, 'https://cdn.example.test/og.webp');
    });

    test('keeps missing sections nullable and explicit empty sections empty', () {
      final missingJson = _pageJson();
      (missingJson['content'] as Map<String, dynamic>).remove('metrics');
      final emptyJson = _pageJson();
      (emptyJson['content'] as Map<String, dynamic>)['metrics'] = <Object>[];

      expect(HomePageData.fromJson(missingJson).metrics, isNull);
      expect(HomePageData.fromJson(emptyJson).metrics, isEmpty);
    });

    test('filters hidden items and rejects malformed required content', () {
      final page = HomePageData.fromJson(_pageJson());
      expect(page.visible(page.metrics).map((card) => card.title), isNot(contains('Hidden')));

      final malformed = _pageJson();
      (malformed['content'] as Map<String, dynamic>)['hero'] = <String, dynamic>{};
      expect(() => HomePageData.fromJson(malformed), throwsFormatException);
    });
  });

  group('HomePageClient', () {
    test('decodes the public response envelope', () async {
      final client = HomePageClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/pages/home');
          return http.Response(jsonEncode({'data': _pageJson()}), 200);
        }),
      );

      expect((await client.fetch())?.hero.title, 'Build Forward');
    });

    test('returns null for unavailable and malformed responses', () async {
      for (final response in [
        http.Response('{}', 404),
        http.Response('{}', 500),
        http.Response('invalid', 200),
        http.Response('{"data": []}', 200),
      ]) {
        expect(await HomePageClient(client: MockClient((_) async => response)).fetch(), isNull);
      }
    });

    test('returns null for network errors and timeouts', () async {
      final failure = HomePageClient(client: MockClient((_) async => throw http.ClientException('offline')));
      final timeout = HomePageClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failure.fetch(), isNull);
      expect(await timeout.fetch(), isNull);
    });
  });
}

Map<String, dynamic> _pageJson() => {
  'page_key': 'home',
  'locale': 'en',
  'content': {
    'hero': {
      'eyebrow': 'Studio',
      'title': 'Build Forward',
      'highlighted_text': 'Forward',
      'description': 'Description',
      'primary_cta': {'label': 'Start', 'url': '/contact'},
      'secondary_cta': {'label': 'Work', 'url': '/projects'},
    },
    'metrics': [
      {'title': 'Second', 'sort_order': 2, 'is_visible': true},
      {'title': 'Hidden', 'sort_order': 1, 'is_visible': false},
      {'title': 'First', 'sort_order': 0, 'is_visible': true},
    ],
    'service_cards': <Object>[],
    'value_propositions': <Object>[],
    'process_steps': <Object>[],
    'highlights': <Object>[],
    'section_headings': {
      'service_cards': {'title': 'Services'},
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
    'title': 'Home',
    'meta_description': 'Home description',
    'canonical_url': '/',
    'og_title': 'OG Home',
    'og_description': 'OG description',
    'twitter_title': null,
    'twitter_description': null,
    'robots_index': true,
    'robots_follow': true,
    'og_image': {'url': 'https://cdn.example.test/og.webp', 'alt': 'OG'},
  },
  'featured_projects': [
    {
      'slug': 'project',
      'title': 'Project',
      'summary': 'Project summary',
      'cover': {'url': 'https://cdn.example.test/project.webp', 'alt': 'Project'},
      'category': {'name': 'Mobile'},
      'technologies': [
        {'name': 'Dart'},
      ],
      'platforms': ['android'],
      'store_links': [
        {'label': 'Android', 'url': 'https://example.test/store', 'platform': 'android'},
      ],
      'external_url': null,
      'demo_url': null,
    },
  ],
};
