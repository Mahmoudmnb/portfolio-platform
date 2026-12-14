import 'dart:async';
import 'dart:convert';

import 'package:bro_tech_web/core/api/contact_page_client.dart';
import 'package:bro_tech_web/core/models/contact_page_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('ContactPageData', () {
    test('parses intro, form configuration, optional CTA, and SEO', () {
      final page = ContactPageData.fromJson(_pageJson());

      expect(page.intro.highlightedText, 'Something Together.');
      expect(page.form?.nameLabel, 'Your Name');
      expect(page.form?.subjectOptions, isEmpty);
      expect(page.form?.successMessage, contains('received'));
      expect(page.cta?.buttonUrl, '#project-inquiry-form');
      expect(page.seo.canonicalUrl, '/contact');
      expect(page.seo.ogImage?.url, 'https://cdn.example.test/contact.webp');
    });

    test('keeps missing form and CTA nullable', () {
      final json = _pageJson();
      final content = json['content'] as Map<String, dynamic>;
      content.remove('form');
      content.remove('cta');

      final page = ContactPageData.fromJson(json);
      expect(page.form, isNull);
      expect(page.cta, isNull);
    });

    test('rejects malformed required intro and SEO content', () {
      final malformedIntro = _pageJson();
      (malformedIntro['content'] as Map<String, dynamic>)['intro'] = <String, Object>{};
      expect(() => ContactPageData.fromJson(malformedIntro), throwsFormatException);

      final malformedSeo = _pageJson()..['seo'] = <String, Object>{};
      expect(() => ContactPageData.fromJson(malformedSeo), throwsFormatException);
    });
  });

  group('ContactPageClient', () {
    test('requests and decodes the published Contact page', () async {
      final client = ContactPageClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/pages/contact');
          expect(request.headers['Accept'], 'application/json');
          return http.Response(jsonEncode({'data': _pageJson()}), 200);
        }),
      );

      expect((await client.fetch())?.form?.submitLabel, 'Send Inquiry');
    });

    test('returns null for unavailable, unpublished, and malformed responses', () async {
      final unpublished = _pageJson()..['status'] = 'draft';
      for (final response in [
        http.Response(jsonEncode({'data': unpublished}), 200),
        http.Response('{}', 404),
        http.Response('{}', 500),
        http.Response('invalid', 200),
        http.Response('{"data": []}', 200),
      ]) {
        expect(
          await ContactPageClient(client: MockClient((_) async => response)).fetch(),
          isNull,
        );
      }
    });

    test('returns null for network errors and timeouts', () async {
      final failure = ContactPageClient(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      final timeout = ContactPageClient(
        timeout: Duration.zero,
        client: MockClient((_) => Completer<http.Response>().future),
      );

      expect(await failure.fetch(), isNull);
      expect(await timeout.fetch(), isNull);
    });
  });
}

Map<String, dynamic> _pageJson() => <String, dynamic>{
  'page_key': 'contact',
  'content': {
    'intro': {
      'eyebrow': 'CONTACT',
      'title': "Let's Build Something Together.",
      'highlighted_text': 'Something Together.',
      'description': 'Tell us about your idea.',
    },
    'form': {
      'name_label': 'Your Name',
      'email_label': 'Work Email',
      'subject_label': 'Subject',
      'message_label': 'Tell us about your project',
      'submit_label': 'Send Inquiry',
      'sending_label': 'Sending...',
      'success_message': 'Your inquiry has been received.',
      'error_message': "We couldn't send your inquiry.",
      'confidentiality_note': 'Your project details remain confidential.',
      'subject_options': <Object>[],
    },
    'cta': {
      'title': 'Tell Us What You Want to Build.',
      'button_label': 'Send Your Inquiry',
      'button_url': '#project-inquiry-form',
    },
  },
  'seo': {
    'title': 'Contact Brothers-Tech',
    'meta_description': 'Contact description',
    'canonical_url': '/contact',
    'og_title': 'OG Contact',
    'og_description': 'OG description',
    'twitter_title': 'Twitter Contact',
    'twitter_description': 'Twitter description',
    'robots_index': true,
    'robots_follow': true,
    'og_image': {'url': 'https://cdn.example.test/contact.webp', 'alt': 'Contact'},
  },
};
