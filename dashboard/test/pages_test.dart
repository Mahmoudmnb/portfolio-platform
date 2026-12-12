import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_admin/app/theme.dart';
import 'package:portfolio_admin/core/session.dart';
import 'package:portfolio_admin/features/pages.dart';
import 'package:portfolio_api/portfolio_api.dart';

class PageApi extends PortfolioApi {
  final AdminPage response;
  final writes = <Map<String, dynamic>>[];
  int reads = 0;

  PageApi(this.response)
    : super('https://example.test/api/v1', credentials: () => null);

  @override
  Future<AdminPage> page(String pageKey) async {
    expect(pageKey, 'home');
    reads++;
    return response;
  }

  @override
  Future<AdminPage> putPage(String pageKey, WritePayload payload) async {
    expect(pageKey, 'home');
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
}
