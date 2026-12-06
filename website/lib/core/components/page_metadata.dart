import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../api/public_api.dart';
import '../models/content.dart';

class PageMetadata extends AsyncStatelessComponent {
  const PageMetadata({
    required this.pageKey,
    required this.fallbackTitle,
    required this.fallbackDescription,
    super.key,
  });
  final String pageKey;
  final String fallbackTitle;
  final String fallbackDescription;

  @override
  Future<Component> build(BuildContext context) async {
    try {
      final results = await Future.wait<Object>([PublicApi().page(pageKey), PublicApi().siteSettings()]);
      final page = results[0] as PageContent;
      final settings = results[1] as SiteSettings;
      final seo = page.seo;
      final path = pageKey == 'home' ? '/' : '/$pageKey';
      unawaited(PublicApi().analytics(eventName: 'page_view', path: path));
      return Document.head(
        title: seo.title,
        meta: {
          'description': seo.description,
          'robots': '${seo.robotsIndex ? 'index' : 'noindex'},${seo.robotsFollow ? 'follow' : 'nofollow'}',
          'og:title': seo.ogTitle ?? seo.title,
          'og:description': seo.ogDescription ?? seo.description,
          'twitter:title': seo.twitterTitle ?? seo.ogTitle ?? seo.title,
          'twitter:description': seo.twitterDescription ?? seo.ogDescription ?? seo.description,
        },
        children: [
          if (seo.canonicalUrl != null) link(rel: 'canonical', href: seo.canonicalUrl!),
          if (seo.image != null) meta(attributes: {'property': 'og:image', 'content': seo.image!.url}),
          if (settings.favicon != null) link(rel: 'icon', href: settings.favicon!.url),
        ],
      );
    } catch (_) {
      return Document.head(title: fallbackTitle, meta: {'description': fallbackDescription});
    }
  }
}
