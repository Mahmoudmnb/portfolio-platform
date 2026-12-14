import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/projects_page_client.dart';
import 'package:bro_tech_web/core/models/projects_page_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('ProjectsPageData', () {
    test('parses intro, delivery, featured projects, CTA, and SEO', () {
      final page = ProjectsPageData.fromJson(_pageJson());

      expect(page.intro.highlightedText, 'Life');
      expect(page.visibleHighlights().single.title, 'First');
      expect(page.visibleDeliverySteps().single.title, 'Plan');
      expect(page.featuredProjects.single.title, 'Flagship');

      expect(page.intro.highlightedText, 'Life');
      expect(page.visibleHighlights().map((item) => item.title), ['First', 'Second']);
      expect(page.visibleDeliverySteps().single.title, 'Plan');
      expect(page.featuredProjects.single.title, 'Flagship');
    });

    test('filters malformed and hidden records safely', () {
      final json = _pageJson();
      (json['content'] as Map<String, dynamic>)['highlights'] = <Object>[
        <String, dynamic>{'title': 'Second', 'sort_order': 2, 'is_visible': true},
        <String, dynamic>{'title': 'Hidden', 'sort_order': 0, 'is_visible': false},
      ];
      json['featured_projects'] = <Object>[
        ...(json['featured_projects'] as List),
        <String, Object>{'title': 'Missing cover'},
      ];

      final page = ProjectsPageData.fromJson(json);
      expect(page.visibleHighlights().map((item) => item.title), ['Second']);
      expect(page.featuredProjects.length, 1);
    });
  });

  group('ProjectsPageClient', () {
    test('decodes page and orders collection projects featured first', () async {
      final client = ProjectsPageClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          if (request.url.path.endsWith('/pages/projects')) {
            return http.Response(jsonEncode({'data': _pageJson()}), 200);
          }
          expect(request.url.path, '/api/v1/entries');
          expect(request.url.queryParameters['kind'], 'project');
          expect(request.url.queryParameters['per_page'], '100');
          return http.Response(
            jsonEncode({
              'data': [
                _projectJson(title: 'Normal', order: 1, featured: false),
                _projectJson(title: 'Featured', order: 5, featured: true),
                {'slug': 'malformed', 'title': 'Malformed'},
              ],
            }),
            200,
          );
        }),
      );

      final page = await client.fetchPage();
      final projects = await client.fetchProjects();
      expect(page?.intro.title, 'Projects Brought to Life');
      expect(projects?.map((item) => item.title), ['Featured', 'Normal']);
    });

    test('returns null for unpublished and unavailable responses', () async {
      final unpublished = _pageJson();
      unpublished['is_published'] = false;
      final responses = <http.Response>[
        http.Response(jsonEncode({'data': unpublished}), 200),
        http.Response('{}', 404),
        http.Response('invalid', 200),
        http.Response('{"data": []}', 200),
      ];

      for (final response in responses) {
        expect(await ProjectsPageClient(client: MockClient((_) async => response)).fetchPage(), isNull);
      }
    });

    test('returns null for network errors and timeouts independently', () async {
      final failure = ProjectsPageClient(client: MockClient((_) async => throw http.ClientException('offline')));
      final timeout = ProjectsPageClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failure.fetchPage(), isNull);
      expect(await failure.fetchProjects(), isNull);
      expect(await timeout.fetchPage(), isNull);
      expect(await timeout.fetchProjects(), isNull);
    });
  });
}

Map<String, dynamic> _pageJson() => {
  'page_key': 'projects',
  'is_published': true,
  'content': {
    'intro': {
      'eyebrow': 'Selected Work · Case Studies',
      'title': 'Projects Brought to Life',
      'highlighted_text': 'Life',
      'description': 'What we shipped.',
    },
    'highlights': [
      {'title': 'Second', 'sort_order': 2, 'is_visible': true},
      {'title': 'Hidden', 'sort_order': 1, 'is_visible': false},
      {'title': 'First', 'sort_order': 0, 'is_visible': true},
    ],
    'delivery_steps': [
      {'title': 'Plan', 'description': 'Plan description', 'icon_key': 'architecture'},
    ],
    'section_headings': {
      'delivery_steps': {'title': 'Delivery', 'eyebrow': 'How', 'description': 'Our process'},
    },
    'cta': {
      'eyebrow': 'Contact',
      'title': 'Build Together',
      'description': 'Tell us.',
      'button_label': 'Contact',
      'button_url': '/contact',
    },
  },
  'seo': {
    'title': 'Projects',
    'meta_description': 'Projects description',
    'canonical_url': '/projects',
    'og_title': 'OG Projects',
    'og_description': 'OG description',
    'twitter_title': 'Twitter Projects',
    'twitter_description': 'Twitter description',
    'robots_index': true,
    'robots_follow': true,
    'og_image': {'url': 'https://cdn.example.test/projects-og.webp', 'alt': 'Projects'},
  },
  'featured_projects': [
    {
      'id': 7,
      'slug': 'flagship',
      'title': 'Flagship',
      'summary': 'Flagship summary',
      'cover': {'url': 'https://cdn.example.test/flagship.webp', 'alt': 'Flagship'},
      'category': {'name': 'Education', 'slug': 'education'},
      'project_type': 'mobile_app',
      'platforms': ['android', 'ios'],
      'technologies': [
        {'name': 'Flutter'},
      ],
      'store_links': [
        {'platform': 'android', 'label': 'Android', 'url': 'https://example.test/android'},
      ],
    },
  ],
};

Map<String, dynamic> _projectJson({
  required String title,
  int order = 0,
  bool featured = false,
}) => {
  'slug': title.toLowerCase(),
  'title': title,
  'summary': '$title summary',
  'featured': featured,
  'sort_order': order,
  'cover': {'url': 'https://cdn.example.test/$title.webp', 'alt': '$title cover'},
  'category': {'name': 'Mobile', 'slug': 'mobile'},
  'project_type': 'mobile_app',
  'platforms': ['android', 'ios'],
  'technologies': [
    {'name': 'Flutter'},
  ],
  'store_links': [
    {'platform': 'android', 'label': 'Android', 'url': 'https://example.test/android'},
    {'platform': 'ios', 'label': 'iOS', 'url': 'https://example.test/ios'},
  ],
};
