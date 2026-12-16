import 'package:portfolio_api/portfolio_api.dart';
import 'package:test/test.dart';

void main() {
  test('page write preserves complete objects, null, and empty selections', () {
    final payload = WritePayload('PageWrite', {
      'status': 'draft',
      'content': {
        'intro': {'title': 'Contact'},
        'form': {'confidentiality_note': null, 'subject_options': <String>[]},
      },
      'seo': {'title': 'Contact', 'meta_description': 'Contact the studio.'},
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
    });

    expect(payload.validate(), isEmpty);
    expect(payload.toJson()['og_image_media_id'], isNull);
    expect(payload.toJson()['featured_entry_ids'], isEmpty);
    expect(
      ((payload.toJson()['content'] as Map)['form'] as Map)['subject_options'],
      isEmpty,
    );
  });

  test('old admin page response defaults new featured list to empty', () {
    final page = AdminPage.fromJson({
      'page_key': 'home',
      'locale': 'en',
      'content': {
        'hero': {'title': 'Home'},
      },
      'seo': {'title': 'Home', 'meta_description': 'Home page'},
      'featured_projects': <Object>[],
      'created_at': '2026-12-11T00:00:00Z',
      'updated_at': '2026-12-11T00:00:00Z',
      'status': 'draft',
    });

    expect(page.og_image_media_id, isNull);
    expect(page.featured_entry_ids, isEmpty);
  });

  test('entry arrays distinguish clearing from omission', () {
    final omitted = WritePayload('EntryPatch', {'title': 'Updated'});
    final cleared = WritePayload('EntryPatch', {
      'outcomes': <String>[],
      'platforms': <String>[],
      'seo_title': null,
    });

    expect(omitted.toJson().containsKey('outcomes'), isFalse);
    expect(cleared.validate(), isEmpty);
    expect(cleared.toJson()['outcomes'], isEmpty);
    expect(cleared.toJson()['seo_title'], isNull);
  });

  test('settings validate typed footer CTA legal links and website paths', () {
    final payload = WritePayload('SettingsCreate', {
      'site_title': 'Brothers-Tech',
      'tagline': 'Software studio',
      'introduction': 'Studio introduction',
      'contact_email': 'hello@example.test',
      'availability': 'available',
      'default_seo_title': 'Brothers-Tech',
      'default_seo_description': 'Reliable software.',
      'social_links': <Map<String, dynamic>>[],
      'footer': {
        'description': 'Reliable software studio.',
        'copyright_text': '© 2026 Brothers-Tech.',
        'established_year': 2024,
        'footer_links': [
          {
            'label': 'Contact',
            'url': '/contact',
            'sort_order': 0,
            'is_visible': true,
            'open_in_new_tab': false,
          },
        ],
        'practice_links': <Map<String, dynamic>>[],
      },
      'shared_cta': {
        'eyebrow': 'Start a Project',
        'title': 'Let’s build something useful together.',
        'description': 'Tell us about your product.',
        'button_label': 'Contact Us',
        'button_url': '/contact',
      },
      'legal_links': {
        'privacy_policy_url': '/privacy',
        'terms_url': '/terms',
        'security_policy_url': 'https://example.test/security',
      },
    });

    expect(payload.validate(), isEmpty);
  });

  test('settings nested objects reject wrong shapes and unsafe links', () {
    final errors = WritePayload('SettingsCreate', {
      'site_title': 'Brothers-Tech',
      'tagline': 'Software studio',
      'introduction': 'Studio introduction',
      'contact_email': 'hello@example.test',
      'availability': 'available',
      'default_seo_title': 'Brothers-Tech',
      'default_seo_description': 'Reliable software.',
      'social_links': <Map<String, dynamic>>[],
      'shared_cta': {
        'title': 'Contact us',
        'button_label': 'Contact',
        'button_url': 'javascript:alert(1)',
      },
      'legal_links': {'privacy_policy_url': 'javascript:alert(1)'},
    }).validate();

    expect(errors, contains('shared_cta.button_url'));
    expect(errors, contains('legal_links.privacy_policy_url'));
  });
}
