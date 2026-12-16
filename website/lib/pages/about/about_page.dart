import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/about_page_client.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/components/get_in_touch_view.dart';
import '../../core/models/site_settings.dart';
import 'views/core_principles_view.dart';
import 'views/intro_about_us_view.dart';
import 'views/our_journey_view.dart';
import 'views/philosophies_view.dart';
import 'views/specialization_bar_view.dart';
import 'views/team_members_view.dart';

class AboutPage extends AsyncStatelessComponent {
  final SiteSettings? settings;
  final AboutPageClient? client;

  const AboutPage({this.settings, this.client});

  @override
  Future<Component> build(BuildContext context) async {
    final api = client ?? AboutPageClient();
    final pageFuture = api.fetchPage();
    final membersFuture = api.fetchTeamMembers();
    final page = await pageFuture;
    final members = await membersFuture;
    final seo = page?.seo;
    final staticTitle = 'About | Brothers-Tech';
    final staticDescription =
        'Meet the Brothers-Tech team and learn how we build practical, reliable digital products.';
    final title = _nonEmpty(seo?.title) ?? settings?.defaultSeoTitle ?? staticTitle;
    final description = _nonEmpty(seo?.description) ?? settings?.defaultSeoDescription ?? staticDescription;
    final canonical = _nonEmpty(seo?.canonicalUrl) ?? '/about';
    final ogTitle = _nonEmpty(seo?.ogTitle) ?? title;
    final ogDescription = _nonEmpty(seo?.ogDescription) ?? description;
    final twitterTitle = _nonEmpty(seo?.twitterTitle) ?? ogTitle;
    final twitterDescription = _nonEmpty(seo?.twitterDescription) ?? ogDescription;

    return .fragment([
      Document.html(attributes: const {'class': 'dark'}),
      Document.head(
        title: title,
        meta: {
          'description': description,
          'robots':
              '${seo?.robotsIndex == false ? 'noindex' : 'index'},${seo?.robotsFollow == false ? 'nofollow' : 'follow'}',
          'twitter:title': twitterTitle,
          'twitter:description': twitterDescription,
        },
        children: [
          link(href: settings?.favicon?.url ?? 'favicon.svg', rel: 'icon'),
          link(href: canonical, rel: 'canonical'),
          meta(attributes: {'property': 'og:title', 'content': ogTitle}),
          meta(attributes: {'property': 'og:description', 'content': ogDescription}),
          if (_nonEmpty(seo?.ogImage?.url) != null)
            meta(attributes: {'property': 'og:image', 'content': seo!.ogImage!.url!}),
        ],
      ),
      Document.body(
        attributes: {'class': "bg-background font-body-md text-on-surface antialiased min-h-screen flex flex-col"},
      ),
      Component.fragment([
        AppHeader(
          settings: settings,
          currentPath: '/about',
          tabs: [
            (name: "Home", url: "/", isSelected: false),
            (name: "Services", url: "/services", isSelected: false),
            (name: "Projects", url: "/projects", isSelected: false),
            (name: "About", url: "/about", isSelected: true),
            (name: "Contact", url: "/contact", isSelected: false),
          ],
        ),
        main_(
          classes: "w-full pt-20 bg-background flex-1",
          [
            div(
              classes: "flex flex-col w-full",
              [
                div(
                  classes: "relative w-full overflow-hidden",
                  [
                    div(
                      classes:
                          "pointer-events-none absolute -top-40 left-1/2 -translate-x-1/2 w-[720px] h-[360px] bg-primary/10 rounded-full blur-[140px] opacity-70",
                      [],
                    ),
                    div(
                      classes:
                          "pointer-events-none absolute top-[30%] -right-40 w-[480px] h-[300px] bg-secondary/10 rounded-full blur-[120px] opacity-60",
                      [],
                    ),
                    div(
                      classes:
                          "pointer-events-none absolute top-[70%] -left-32 w-[500px] h-[300px] bg-primary-container/10 rounded-full blur-[130px] opacity-50",
                      [],
                    ),
                    IntroAboutUsView(
                      intro: page?.intro,
                      highlights: page?.visible(page.highlights),
                    ),
                    CorePrinciplesView(
                      principles: page?.visible(page.principles),
                      heading: page?.sectionHeadings['principles'],
                    ),
                    OurJourneyView(
                      phases: page?.visible(page.journeyPhases),
                      heading: page?.sectionHeadings['journey_phases'],
                    ),
                    PhilosophiesView(
                      philosophies: page?.visible(page.philosophyItems),
                      heading: page?.sectionHeadings['philosophy_items'],
                    ),
                    TeamMembersView(
                      members: members,
                      heading: page?.sectionHeadings['team_members'],
                    ),
                    SpecializationBarView(
                      specializations: page?.visible(page.specializations),
                    ),
                    GetInTouchView(cta: page?.cta),
                  ],
                ),
              ],
            ),
          ],
        ),
        AppFooter(settings: settings),
      ]),
    ]);
  }
}

String? _nonEmpty(String? value) => value != null && value.trim().isNotEmpty ? value : null;
