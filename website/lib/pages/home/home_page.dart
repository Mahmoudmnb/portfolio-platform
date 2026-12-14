import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/home_page_client.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import 'views/feature_metrics_bar.dart';
import '../../core/components/get_in_touch_view.dart';
import '../../core/models/site_settings.dart';
import 'views/how_we_work_view.dart';
import 'views/intro_view.dart';
import 'views/selected_work_view.dart';
import 'views/services_view.dart';
import 'views/why_us_view.dart';

class HomePage extends AsyncStatelessComponent {
  final SiteSettings? settings;
  const HomePage({this.settings});
  @override
  Future<Component> build(BuildContext context) async {
    final page = await HomePageClient().fetch();
    final seo = page?.seo;
    return .fragment([
      Document.html(attributes: const {'class': 'dark'}),
      Document.head(
        title: seo?.title ?? settings?.defaultSeoTitle ?? 'Brothers-Tech | Software That Moves Businesses Forward',
        meta: {
          'description':
              seo?.description ??
              settings?.defaultSeoDescription ??
              'Brothers-Tech designs and develops reliable mobile, web, and desktop software for real business needs.',
          'robots':
              '${seo?.robotsIndex == false ? 'noindex' : 'index'},${seo?.robotsFollow == false ? 'nofollow' : 'follow'}',
          if (seo?.twitterTitle != null) 'twitter:title': seo!.twitterTitle!,
          if (seo?.twitterDescription != null) 'twitter:description': seo!.twitterDescription!,
        },
        children: [
          link(href: settings?.favicon?.url ?? 'favicon.svg', rel: 'icon'),
          if (seo?.canonicalUrl != null) link(href: seo!.canonicalUrl!, rel: 'canonical'),
          if (seo?.ogTitle != null)
            Component.element(tag: 'meta', attributes: {'property': 'og:title', 'content': seo!.ogTitle!}),
          if (seo?.ogDescription != null)
            Component.element(tag: 'meta', attributes: {'property': 'og:description', 'content': seo!.ogDescription!}),
          if (seo?.ogImage?.url != null)
            Component.element(tag: 'meta', attributes: {'property': 'og:image', 'content': seo!.ogImage!.url!}),
        ],
      ),
      Document.body(
        attributes: {'class': "bg-background font-body-md text-on-surface antialiased min-h-screen flex flex-col"},
      ),
      .fragment([
        AppHeader(
          settings: settings,
          currentPath: '/',
          tabs: [
            (name: "Home", url: "/", isSelected: true),
            (name: "Services", url: "/services", isSelected: false),
            (name: "Projects", url: "/projects", isSelected: false),
            (name: "About", url: "/about", isSelected: false),
            (name: "Contact", url: "/contact", isSelected: false),
          ],
        ),
        main_(
          classes: "w-full pt-20 bg-background flex-1",
          [
            div(
              classes: "flex flex-col w-full",
              [
                IntroView(hero: page?.hero, highlights: page?.highlights),
                FeatureMetricsBar(metrics: page?.metrics),
                ServicesView(cards: page?.serviceCards, heading: page?.sectionHeadings['service_cards']),
                SelectedWorkView(
                  projects: page?.featuredProjects,
                  heading: page?.sectionHeadings['featured_projects'],
                ),
                WhyUsView(
                  cards: page?.valuePropositions,
                  heading: page?.sectionHeadings['value_propositions'],
                ),
                HowWeWorkView(cards: page?.processSteps, heading: page?.sectionHeadings['process_steps']),
                GetInTouchView(cta: page?.cta),
              ],
            ),
          ],
        ),
        AppFooter(settings: settings),
      ]),
    ]);
  }
}
