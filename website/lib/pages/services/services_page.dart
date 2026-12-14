import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/services_page_client.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/components/get_in_touch_view.dart';
import '../../core/models/site_settings.dart';
import 'views/how_we_build_view.dart';
import 'views/our_services_view.dart';
import 'views/features_view.dart';
import 'views/solutions_view.dart';

class ServicesPage extends AsyncStatelessComponent {
  final SiteSettings? settings;
  const ServicesPage({this.settings});
  @override
  Future<Component> build(BuildContext context) async {
    final client = ServicesPageClient();
    final pageFuture = client.fetchPage();
    final servicesFuture = client.fetchServices();
    final page = await pageFuture;
    final services = await servicesFuture;
    final seo = page?.seo;
    return .fragment([
      Document.html(attributes: const {'class': 'dark'}),
      Document.head(
        title: seo?.title ?? settings?.defaultSeoTitle ?? 'Services | Brothers-Tech',
        meta: {
          'description':
              seo?.description ??
              settings?.defaultSeoDescription ??
              'Explore Brothers-Tech mobile, web, desktop, cloud, and AI software development services.',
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
      Document.body(attributes: {'class': "bg-surface font-body-md text-on-surface antialiased"}),

      Component.fragment([
        AppHeader(
          settings: settings,
          currentPath: '/services',
          tabs: [
            (name: "Home", url: "/", isSelected: false),
            (name: "Services", url: "/services", isSelected: true),
            (name: "Projects", url: "/projects", isSelected: false),
            (name: "About", url: "/about", isSelected: false),
            (name: "Contact", url: "/contact", isSelected: false),
          ],
        ),
        main_(
          classes: "w-full pt-20 bg-surface min-h-[calc(100vh-20rem)]",
          [
            div(
              classes: "flex flex-col w-full",
              [
                OurServicesView(intro: page?.intro, highlights: page?.highlights),
                FeaturesView(services: services),
                HowWeBuildView(
                  steps: page?.deliverySteps,
                  heading: page?.sectionHeadings['delivery_steps'],
                ),
                SolutionsView(solutions: page?.solutions, heading: page?.sectionHeadings['solutions']),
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
