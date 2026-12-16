import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/site_settings_client.dart';
import 'package:bro_tech_web/core/models/site_settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('SiteSettings', () {
    test('parses and orders the complete dashboard payload', () {
      final settings = SiteSettings.fromJson(_settingsJson());

      expect(settings.siteTitle, 'Brothers-Tech');
      expect(settings.logoDark?.url, 'https://cdn.example.test/dark.webp');
      expect(settings.footer?.establishedYear, 2024);
      expect(settings.sharedCta?.title, 'Ignored CTA');
      expect(settings.visibleLinks(settings.navigation).map((link) => link.label), ['Home', 'Projects']);
    });

    test('distinguishes missing and explicitly empty link arrays', () {
      final missing = SiteSettings.fromJson(_settingsJson()..remove('navigation'));
      final empty = SiteSettings.fromJson(_settingsJson()..['navigation'] = <Object>[]);

      expect(missing.navigation, isNull);
      expect(empty.navigation, isEmpty);
    });

    test('accepts nullable optional sections from older records', () {
      final json = _settingsJson()
        ..remove('footer')
        ..remove('legal_links')
        ..remove('shared_cta')
        ..remove('logo_dark');

      final settings = SiteSettings.fromJson(json);

      expect(settings.footer, isNull);
      expect(settings.legalLinks, isNull);
      expect(settings.sharedCta, isNull);
      expect(settings.logoDark, isNull);
    });

    test('rejects malformed required fields and link collections', () {
      expect(() => SiteSettings.fromJson(_settingsJson()..['site_title'] = 42), throwsFormatException);
      expect(() => SiteSettings.fromJson(_settingsJson()..['navigation'] = 'wrong'), throwsFormatException);
    });
  });

  group('SiteSettingsClient', () {
    test('decodes a successful response envelope', () async {
      final client = SiteSettingsClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((_) async => http.Response(jsonEncode({'data': _settingsJson()}), 200)),
      );

      expect((await client.fetch())?.siteTitle, 'Brothers-Tech');
    });

    test('returns null for missing, failed, and malformed responses', () async {
      for (final response in [
        http.Response('{}', 404),
        http.Response('{}', 500),
        http.Response('not json', 200),
        http.Response('{"data": []}', 200),
      ]) {
        final client = SiteSettingsClient(client: MockClient((_) async => response));
        expect(await client.fetch(), isNull);
      }
    });

    test('returns null for network errors and timeouts', () async {
      final failing = SiteSettingsClient(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      final timingOut = SiteSettingsClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failing.fetch(), isNull);
      expect(await timingOut.fetch(), isNull);
    });
  });
}

Map<String, dynamic> _settingsJson() => {
  'site_title': 'Brothers-Tech',
  'tagline': 'Software studio',
  'introduction': 'We build software.',
  'contact_email': 'hello@example.test',
  'availability': 'available',
  'default_seo_title': 'Brothers-Tech',
  'default_seo_description': 'Reliable software.',
  'phone': '+123456789',
  'location': 'Global',
  'availability_text': 'Available for projects',
  'logo': null,
  'logo_light': null,
  'logo_dark': {'url': 'https://cdn.example.test/dark.webp', 'alt': 'Dark logo'},
  'favicon': {'url': 'https://cdn.example.test/favicon.webp', 'alt': null},
  'navigation': [
    {'label': 'Projects', 'url': '/projects', 'sort_order': 2, 'is_visible': true},
    {'label': 'Hidden', 'url': '/hidden', 'sort_order': 1, 'is_visible': false},
    {'label': 'Home', 'url': '/', 'sort_order': 0, 'is_visible': true},
  ],
  'social_links': <Object>[],
  'footer': {
    'description': 'Footer description',
    'copyright_text': '© Brothers-Tech',
    'established_year': 2024,
    'footer_links': <Object>[],
    'practice_links': <Object>[],
  },
  'legal_links': {'privacy_policy_url': null, 'terms_url': null, 'security_policy_url': null},
  'shared_cta': {
    'eyebrow': 'Start',
    'title': 'Ignored CTA',
    'description': 'Parsed but not rendered.',
    'button_label': 'Contact',
    'button_url': '/contact',
  },
};
