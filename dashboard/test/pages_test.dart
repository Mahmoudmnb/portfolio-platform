import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_admin/app/theme.dart';
import 'package:portfolio_admin/core/session.dart';
import 'package:portfolio_admin/features/pages.dart';
import 'package:portfolio_api/portfolio_api.dart';

class PageApi extends PortfolioApi {
  final AdminPage response;
  final String expectedPageKey;
  final writes = <Map<String, dynamic>>[];
  int reads = 0;

  PageApi(this.response, {this.expectedPageKey = 'home'})
    : super('https://example.test/api/v1', credentials: () => null);

  @override
  Future<AdminPage> page(String pageKey) async {
    expect(pageKey, expectedPageKey);
    reads++;
    return response;
  }

  @override
  Future<AdminPage> putPage(String pageKey, WritePayload payload) async {
    expect(pageKey, expectedPageKey);
    writes.add(payload.toJson());
    if ((writes.last['seo'] as Map).containsKey('og_image')) {
      throw const ApiFailure('Invalid SEO fields', status: 422);
    }
    return response;
  }
}

void main() {
  for (final withImage in [true, false]) {
    testWidgets(
      'loaded page saves writable SEO and refetches with og_image ${withImage ? 'resolved' : 'null'}',
      (tester) async {
        final image = withImage
            ? <String, dynamic>{
                'id': 42,
                'status': 'ready',
                'display_url': 'https://example.test/media/display.webp',
                'thumb_url': 'https://example.test/media/thumb.webp',
              }
            : null;
        final seo = <String, dynamic>{
          'title': 'Fictional home',
          'meta_description': 'Fictional page description',
          if (withImage) ...{
            'canonical_url': null,
            'og_title': null,
            'og_description': '',
            'twitter_title': 'Sharing title',
            'twitter_description': null,
            'robots_index': false,
            'robots_follow': true,
          },
        };
        final content = <String, dynamic>{
          'hero': {'title': 'Welcome', 'description': 'Fictional introduction'},
          'highlights': [],
        };
        final page = AdminPage.fromJson({
          'page_key': 'home',
          'locale': 'en',
          'status': 'published',
          'content': content,
          'seo': {...seo, 'og_image': image},
          'og_image_media_id': withImage ? 42 : null,
          'featured_entry_ids': [9, 3],
          'created_at': '2026-12-12T12:00:00Z',
          'updated_at': '2026-12-12T12:00:00Z',
        });
        final api = PageApi(page);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [apiProvider.overrideWithValue(api)],
            child: MaterialApp(
              theme: brandTheme(),
              home: const PageEditorScreen('home'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Og Image'), findsNothing);
        if (withImage) {
          await tester.scrollUntilVisible(
            find.widgetWithText(TextFormField, 'Twitter Title'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Twitter Title'),
            'Updated sharing title',
          );
        }
        await tester.scrollUntilVisible(
          find.text('Save complete page'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Save complete page'));
        await tester.pumpAndSettle();

        expect(api.writes, hasLength(1));
        expect(api.writes.single, {
          'status': 'published',
          'content': content,
          'seo': {
            ...seo,
            if (withImage) 'twitter_title': 'Updated sharing title',
          },
          'og_image_media_id': withImage ? 42 : null,
          'featured_entry_ids': [9, 3],
        });
        expect(api.reads, 2);
        expect(find.text('Saved. Latest server data loaded.'), findsOneWidget);
        expect(page.seo, {...seo, 'og_image': image});
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('home editor can add every missing backend section shape', (
    tester,
  ) async {
    final originalContent = <String, dynamic>{
      'hero': {'title': 'Welcome', 'description': 'Studio introduction'},
      'section_headings': <String, dynamic>{},
    };
    final page = AdminPage.fromJson({
      'page_key': 'home',
      'locale': 'en',
      'status': 'published',
      'content': originalContent,
      'seo': {
        'title': 'Home',
        'meta_description': 'Home description',
        'og_image': null,
      },
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
      'created_at': '2026-12-13T12:00:00Z',
      'updated_at': '2026-12-13T12:00:00Z',
    });
    final api = PageApi(page);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: brandTheme(),
          home: const PageEditorScreen('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapControl(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        finder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(finder);
      await tester.pump();
    }

    await tapControl('home-add-hero-eyebrow');
    await tapControl('home-add-hero-primary_cta');
    await tapControl('home-add-highlights');
    await tapControl('home-add-metrics');
    await tapControl('home-add-service_cards');
    await tapControl('home-add-value_propositions');
    await tapControl('home-add-process_steps');
    await tapControl('home-add-cta');
    await tapControl('home-add-heading-metrics');

    final addMetric = find.widgetWithText(OutlinedButton, 'Add Metrics item');
    tester.widget<OutlinedButton>(addMetric).onPressed!();
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save complete page'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save complete page'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    final content = api.writes.single['content'] as Map;
    expect(content['highlights'], isEmpty);
    expect(content['service_cards'], isEmpty);
    expect(content['value_propositions'], isEmpty);
    expect(content['process_steps'], isEmpty);
    expect(content['cta'], {
      'eyebrow': '',
      'title': '',
      'description': '',
      'button_label': '',
      'button_url': '',
    });
    expect((content['hero'] as Map)['primary_cta'], {'label': '', 'url': ''});
    expect(((content['section_headings'] as Map)['metrics'] as Map).keys, {
      'eyebrow',
      'title',
      'description',
    });
    final metric = (content['metrics'] as List).single as Map;
    expect(metric.keys, {
      'title',
      'description',
      'icon_key',
      'label',
      'value',
      'period',
      'url',
      'sort_order',
      'is_visible',
    });
    expect(metric['sort_order'], isA<int>());
    expect(metric['is_visible'], isTrue);
    expect(originalContent, {
      'hero': {'title': 'Welcome', 'description': 'Studio introduction'},
      'section_headings': <String, dynamic>{},
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('about editor can add every missing backend section shape', (
    tester,
  ) async {
    final originalContent = <String, dynamic>{
      'intro': {'title': 'About us', 'description': 'Studio introduction'},
      'section_headings': <String, dynamic>{},
    };
    final page = AdminPage.fromJson({
      'page_key': 'about',
      'locale': 'en',
      'status': 'published',
      'content': originalContent,
      'seo': {
        'title': 'About',
        'meta_description': 'About description',
        'og_image': null,
      },
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
      'created_at': '2026-12-14T12:00:00Z',
      'updated_at': '2026-12-14T12:00:00Z',
    });
    final api = PageApi(page, expectedPageKey: 'about');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: brandTheme(),
          home: const PageEditorScreen('about'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapControl(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        finder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(finder);
      await tester.pump();
    }

    await tapControl('about-add-intro-eyebrow');
    await tapControl('about-add-intro-secondary_cta');
    await tapControl('about-add-highlights');
    await tapControl('about-add-principles');
    await tapControl('about-add-journey_phases');
    await tapControl('about-add-philosophy_items');
    await tapControl('about-add-specializations');
    await tapControl('about-add-cta');
    await tapControl('about-add-heading-team_members');

    final addPrinciple = find.widgetWithText(
      OutlinedButton,
      'Add Principles item',
    );
    tester.widget<OutlinedButton>(addPrinciple).onPressed!();
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save complete page'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save complete page'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    final content = api.writes.single['content'] as Map;
    expect(content['highlights'], isEmpty);
    expect(content['journey_phases'], isEmpty);
    expect(content['philosophy_items'], isEmpty);
    expect(content['specializations'], isEmpty);
    expect(content['cta'], {
      'eyebrow': '',
      'title': '',
      'description': '',
      'button_label': '',
      'button_url': '',
    });
    expect((content['intro'] as Map)['secondary_cta'], {
      'label': '',
      'url': '',
    });
    expect(((content['section_headings'] as Map)['team_members'] as Map).keys, {
      'eyebrow',
      'title',
      'description',
    });
    final principle = (content['principles'] as List).single as Map;
    expect(principle.keys, {
      'title',
      'description',
      'icon_key',
      'label',
      'value',
      'period',
      'url',
      'sort_order',
      'is_visible',
    });
    expect(principle['sort_order'], isA<int>());
    expect(principle['is_visible'], isTrue);
    expect(originalContent, {
      'intro': {'title': 'About us', 'description': 'Studio introduction'},
      'section_headings': <String, dynamic>{},
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('services editor can add every missing backend section shape', (
    tester,
  ) async {
    final originalContent = <String, dynamic>{
      'intro': {'title': 'Our services', 'description': 'What we build'},
      'section_headings': <String, dynamic>{},
    };
    final page = AdminPage.fromJson({
      'page_key': 'services',
      'locale': 'en',
      'status': 'published',
      'content': originalContent,
      'seo': {
        'title': 'Services',
        'meta_description': 'Services description',
        'og_image': null,
      },
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
      'created_at': '2026-12-14T12:00:00Z',
      'updated_at': '2026-12-14T12:00:00Z',
    });
    final api = PageApi(page, expectedPageKey: 'services');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: brandTheme(),
          home: const PageEditorScreen('services'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapControl(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        finder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(finder);
      await tester.pump();
    }

    await tapControl('services-add-intro-highlighted_text');
    await tapControl('services-add-intro-primary_cta');
    await tapControl('services-add-highlights');
    await tapControl('services-add-capabilities');
    await tapControl('services-add-solutions');
    await tapControl('services-add-delivery_steps');
    await tapControl('services-add-cta');
    await tapControl('services-add-heading-capabilities');

    final addCapability = find.widgetWithText(
      OutlinedButton,
      'Add Capabilities item',
    );
    tester.widget<OutlinedButton>(addCapability).onPressed!();
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save complete page'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save complete page'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    final content = api.writes.single['content'] as Map;
    expect(content['highlights'], isEmpty);
    expect(content['solutions'], isEmpty);
    expect(content['delivery_steps'], isEmpty);
    expect(content['cta'], {
      'eyebrow': '',
      'title': '',
      'description': '',
      'button_label': '',
      'button_url': '',
    });
    expect((content['intro'] as Map)['primary_cta'], {'label': '', 'url': ''});
    expect(((content['section_headings'] as Map)['capabilities'] as Map).keys, {
      'eyebrow',
      'title',
      'description',
    });
    final capability = (content['capabilities'] as List).single as Map;
    expect(capability.keys, {
      'title',
      'description',
      'icon_key',
      'label',
      'value',
      'period',
      'url',
      'sort_order',
      'is_visible',
    });
    expect(capability['sort_order'], isA<int>());
    expect(capability['is_visible'], isTrue);
    expect(originalContent, {
      'intro': {'title': 'Our services', 'description': 'What we build'},
      'section_headings': <String, dynamic>{},
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('projects editor can add every missing backend section shape', (
    tester,
  ) async {
    final originalContent = <String, dynamic>{
      'intro': {'title': 'Our projects', 'description': 'Selected work'},
      'section_headings': <String, dynamic>{},
    };
    final page = AdminPage.fromJson({
      'page_key': 'projects',
      'locale': 'en',
      'status': 'published',
      'content': originalContent,
      'seo': {
        'title': 'Projects',
        'meta_description': 'Projects description',
        'og_image': null,
      },
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
      'created_at': '2026-12-14T12:00:00Z',
      'updated_at': '2026-12-14T12:00:00Z',
    });
    final api = PageApi(page, expectedPageKey: 'projects');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: brandTheme(),
          home: const PageEditorScreen('projects'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapControl(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        finder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(finder);
      await tester.pump();
    }

    await tapControl('projects-add-intro-eyebrow');
    await tapControl('projects-add-intro-secondary_cta');
    await tapControl('projects-add-highlights');
    await tapControl('projects-add-delivery_steps');
    await tapControl('projects-add-cta');
    await tapControl('projects-add-heading-delivery_steps');

    final addDeliveryStep = find.widgetWithText(
      OutlinedButton,
      'Add Delivery Steps item',
    );
    tester.widget<OutlinedButton>(addDeliveryStep).onPressed!();
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save complete page'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save complete page'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    final content = api.writes.single['content'] as Map;
    expect(content['highlights'], isEmpty);
    expect(content['cta'], {
      'eyebrow': '',
      'title': '',
      'description': '',
      'button_label': '',
      'button_url': '',
    });
    expect((content['intro'] as Map)['secondary_cta'], {
      'label': '',
      'url': '',
    });
    expect(
      ((content['section_headings'] as Map)['delivery_steps'] as Map).keys,
      {'eyebrow', 'title', 'description'},
    );
    final deliveryStep = (content['delivery_steps'] as List).single as Map;
    expect(deliveryStep.keys, {
      'title',
      'description',
      'icon_key',
      'label',
      'value',
      'period',
      'url',
      'sort_order',
      'is_visible',
    });
    expect(deliveryStep['sort_order'], isA<int>());
    expect(deliveryStep['is_visible'], isTrue);
    expect(originalContent, {
      'intro': {'title': 'Our projects', 'description': 'Selected work'},
      'section_headings': <String, dynamic>{},
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('contact editor can add every missing backend section shape', (
    tester,
  ) async {
    final originalContent = <String, dynamic>{
      'intro': {'title': 'Contact us', 'description': 'Tell us your idea'},
      'section_headings': <String, dynamic>{},
    };
    final page = AdminPage.fromJson({
      'page_key': 'contact',
      'locale': 'en',
      'status': 'published',
      'content': originalContent,
      'seo': {
        'title': 'Contact',
        'meta_description': 'Contact description',
        'og_image': null,
      },
      'og_image_media_id': null,
      'featured_entry_ids': <int>[],
      'created_at': '2026-12-14T12:00:00Z',
      'updated_at': '2026-12-14T12:00:00Z',
    });
    final api = PageApi(page, expectedPageKey: 'contact');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: brandTheme(),
          home: const PageEditorScreen('contact'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapControl(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        finder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(finder);
      await tester.pump();
    }

    await tapControl('contact-add-intro-highlighted_text');
    await tapControl('contact-add-intro-primary_cta');
    await tapControl('contact-add-form');
    await tapControl('contact-add-cta');
    await tapControl('contact-add-heading-services');

    final addSubject = find.widgetWithText(
      OutlinedButton,
      'Add Subject Options item',
    );
    tester.widget<OutlinedButton>(addSubject).onPressed!();
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Save complete page'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save complete page'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    final content = api.writes.single['content'] as Map;
    expect(content['form'], {
      'name_label': '',
      'email_label': '',
      'subject_label': '',
      'message_label': '',
      'submit_label': '',
      'sending_label': '',
      'success_message': '',
      'error_message': '',
      'confidentiality_note': '',
      'subject_options': [''],
    });
    expect(content['cta'], {
      'eyebrow': '',
      'title': '',
      'description': '',
      'button_label': '',
      'button_url': '',
    });
    expect((content['intro'] as Map)['primary_cta'], {'label': '', 'url': ''});
    expect(((content['section_headings'] as Map)['services'] as Map).keys, {
      'eyebrow',
      'title',
      'description',
    });
    expect(originalContent, {
      'intro': {'title': 'Contact us', 'description': 'Tell us your idea'},
      'section_headings': <String, dynamic>{},
    });
    expect(tester.takeException(), isNull);
  });
}
