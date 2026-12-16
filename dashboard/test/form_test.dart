import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_admin/app/theme.dart';
import 'package:portfolio_admin/core/session.dart';
import 'package:portfolio_admin/core/ui.dart';
import 'package:portfolio_admin/features/editor.dart';
import 'package:portfolio_api/portfolio_api.dart';

import 'support.dart';

class SavingApi extends FakeApi {
  final writes = <Json>[];
  Object? failure;
  Json settingsValue = {
    'site_title': 'Brothers-Tech',
    'tagline': 'Software that moves businesses forward',
    'introduction': 'Studio introduction',
    'contact_email': 'hello@example.test',
    'availability': 'available',
    'default_seo_title': 'Brothers-Tech',
    'default_seo_description': 'Software studio',
    'social_links': <Json>[],
    'logo_media_id': null,
    'phone': null,
    'location': null,
    'availability_text': null,
    'navigation': <Json>[],
    'footer': null,
    'shared_cta': null,
    'legal_links': null,
    'logo_light_media_id': null,
    'logo_dark_media_id': null,
    'favicon_media_id': null,
  };

  @override
  Future<Json> save(Resource r, WritePayload payload, {int? id}) async {
    if (failure != null) throw failure!;
    writes.add(payload.toJson());
    return {'id': 7, ...payload.toJson()};
  }

  @override
  Future<Json> settings() async => Map<String, dynamic>.from(settingsValue);

  @override
  Future<Json> putSettings(WritePayload payload) async {
    if (failure != null) throw failure!;
    final write = payload.toJson();
    writes.add(write);
    settingsValue = Map<String, dynamic>.from(write);
    return settingsValue;
  }
}

void main() {
  Future<SavingApi> open(WidgetTester tester, {String path = 'entries'}) async {
    final api = SavingApi();
    final session = OwnerSession(
      'https://example.test/api/v1',
      store: MemoryStore(),
      client: api,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWithValue(session)],
        child: MaterialApp(
          theme: brandTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => EditorScreen(path)),
                ),
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
    return api;
  }

  Future<void> fillNested(WidgetTester tester, String key, String value) async {
    final finder = find.byKey(ValueKey(key));
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(finder, value);
    await tester.pump();
  }

  Future<void> fill(WidgetTester tester, String key, String value) async {
    await tester.scrollUntilVisible(
      find.byKey(ValueKey('field-$key')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(ValueKey('field-$key')), value);
    await tester.pump();
  }

  testWidgets('entry create saves typed draft once and pops after success', (
    tester,
  ) async {
    final api = await open(tester);
    await fill(tester, 'title', 'Fictional project');
    await fill(tester, 'summary', 'Test summary');
    await fill(tester, 'description', 'Test description');
    await tester.scrollUntilVisible(
      find.text('Save changes'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(api.writes.length, 1);
    expect(api.writes.single['status'], 'draft');
    expect(api.writes.single.containsKey('seo_title'), isFalse);
    expect(find.text('Open editor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('store link editor includes required platform field', (
    tester,
  ) async {
    final api = await open(tester);
    await fill(tester, 'title', 'Prime');
    await fill(tester, 'summary', 'Medical education platform');
    await fill(tester, 'description', 'Learning resources');
    await tester.scrollUntilVisible(
      find.text('Add Store Links'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add Store Links'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('store_links.0.platform')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('store_links.0.label')),
      'Download on the App Store',
    );
    await tester.enterText(
      find.byKey(const ValueKey('store_links.0.url')),
      'https://apps.apple.com/app/example',
    );
    await tester.tap(find.byKey(const ValueKey('store_links.0.platform')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ios').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save changes'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(api.writes, hasLength(1));
    expect(api.writes.single['store_links'], [
      {
        'platform': 'ios',
        'label': 'Download on the App Store',
        'url': 'https://apps.apple.com/app/example',
      },
    ]);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'site settings expose and save typed footer CTA and legal fields',
    (tester) async {
      final api = await open(tester, path: 'site-settings');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('configure-footer')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('configure-footer')));
      await tester.pump();
      await fillNested(
        tester,
        'footer.description',
        'Reliable software studio.',
      );
      await fillNested(
        tester,
        'footer.copyright_text',
        '© 2026 Brothers-Tech. All rights reserved.',
      );
      await fillNested(tester, 'footer.established_year', '2024');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('add-footer.footer_links')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('add-footer.footer_links')));
      await tester.pump();
      await fillNested(tester, 'footer.footer_links.0.label', 'Contact');
      await fillNested(tester, 'footer.footer_links.0.url', '/contact');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('configure-shared_cta')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('configure-shared_cta')));
      await tester.pump();
      await fillNested(tester, 'shared_cta.eyebrow', 'Start a Project');
      await fillNested(
        tester,
        'shared_cta.title',
        'Let’s build something useful together.',
      );
      await fillNested(
        tester,
        'shared_cta.description',
        'Tell us about your product or business challenge.',
      );
      await fillNested(tester, 'shared_cta.button_label', 'Contact Us');
      await fillNested(tester, 'shared_cta.button_url', '/contact');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('configure-legal_links')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('configure-legal_links')));
      await tester.pump();
      await fillNested(tester, 'legal_links.privacy_policy_url', '/privacy');
      await fillNested(tester, 'legal_links.terms_url', '/terms');
      await fillNested(tester, 'legal_links.security_policy_url', '/security');

      await tester.scrollUntilVisible(
        find.text('Save changes'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save settings'));
      await tester.pumpAndSettle();

      expect(api.writes, hasLength(1));
      expect(api.writes.single['footer'], {
        'description': 'Reliable software studio.',
        'copyright_text': '© 2026 Brothers-Tech. All rights reserved.',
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
        'practice_links': <dynamic>[],
      });
      expect(api.writes.single['shared_cta'], {
        'eyebrow': 'Start a Project',
        'title': 'Let’s build something useful together.',
        'description': 'Tell us about your product or business challenge.',
        'button_label': 'Contact Us',
        'button_url': '/contact',
      });
      expect(api.writes.single['legal_links'], {
        'privacy_policy_url': '/privacy',
        'terms_url': '/terms',
        'security_policy_url': '/security',
      });
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'dirty system back requires confirmation and discard clears draft',
    (tester) async {
      await open(tester);
      await fill(tester, 'title', 'Unsent');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard unsaved changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Open editor'), findsOneWidget);
    },
  );
  testWidgets(
    'validation preserves input and announces missing required fields',
    (tester) async {
      final api = await open(tester);
      await fill(tester, 'title', 'Keep me');
      await tester.scrollUntilVisible(
        find.text('Save changes'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(api.writes, isEmpty);
      expect(find.textContaining('Summary: Required'), findsOneWidget);
      expect(find.textContaining('Description: Required'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('429 retry is disabled until advertised interval', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorPanel(
            const ApiFailure(
              'Wait',
              status: 429,
              retryAfter: Duration(seconds: 2),
            ),
            retry: () => retries++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Retry in 2 seconds'));
    expect(retries, 0);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });
}
