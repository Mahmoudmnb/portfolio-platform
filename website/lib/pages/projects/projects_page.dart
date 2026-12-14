import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/projects_page_client.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/components/get_in_touch_view.dart';
import '../../core/models/projects_page_data.dart';
import '../../core/models/site_settings.dart';
import 'components/primary_project_card.dart';
import 'views/delivery_view.dart';
import 'views/intro_projects_view.dart';
import 'views/projects_view.dart';

class ProjectsPage extends AsyncStatelessComponent {
  final SiteSettings? settings;
  final ProjectsPageClient? client;

  const ProjectsPage({this.settings, this.client});

  @override
  Future<Component> build(BuildContext context) async {
    final api = client ?? ProjectsPageClient();
    final pageFuture = api.fetchPage();
    final projectsFuture = api.fetchProjects();
    final page = await pageFuture;
    final projects = await projectsFuture;

    final seo = page?.seo;
    final staticTitle = 'Projects | Brothers-Tech';
    final staticDescription = 'Explore mobile, web, and desktop products designed and deployed by Brothers-Tech.';
    final title = _nonEmpty(seo?.title) ?? settings?.defaultSeoTitle ?? staticTitle;
    final description = _nonEmpty(seo?.description) ?? settings?.defaultSeoDescription ?? staticDescription;
    final canonical = _nonEmpty(seo?.canonicalUrl) ?? '/projects';
    final ogTitle = _nonEmpty(seo?.ogTitle) ?? title;
    final ogDescription = _nonEmpty(seo?.ogDescription) ?? description;
    final twitterTitle = _nonEmpty(seo?.twitterTitle) ?? ogTitle;
    final twitterDescription = _nonEmpty(seo?.twitterDescription) ?? ogDescription;

    final usableProjects = projects?.where((project) => project.isUsable).toList() ?? const <ProjectSummary>[];
    usableProjects.sort((a, b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });

    ProjectSummary? flagship;
    for (final project in page?.featuredProjects ?? const <ProjectSummary>[]) {
      if (project.isUsable) {
        flagship = project;
        break;
      }
    }
    flagship ??= usableProjects.cast<ProjectSummary?>().firstWhere(
      (project) => project?.featured == true,
      orElse: () => null,
    );

    final gridProjects = <ProjectSummary>[];
    for (final project in usableProjects) {
      if (flagship == null || !_sameProject(flagship, project)) gridProjects.add(project);
    }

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
        attributes: {'class': 'bg-background font-body-md text-on-surface antialiased min-h-screen flex flex-col'},
      ),
      Component.fragment([
        AppHeader(
          settings: settings,
          currentPath: '/projects',
          tabs: const [
            (name: 'Home', url: '/', isSelected: false),
            (name: 'Services', url: '/services', isSelected: false),
            (name: 'Projects', url: '/projects', isSelected: true),
            (name: 'About', url: '/about', isSelected: false),
            (name: 'Contact', url: '/contact', isSelected: false),
          ],
        ),
        main_(
          classes: 'w-full pt-20 bg-background flex-1',
          [
            div(
              classes: 'flex flex-col w-full',
              [
                IntroProjectsView(intro: page?.intro, highlights: page?.highlights),
                PrimaryProjectCard(project: flagship),
                ProjectsView(projects: gridProjects),
                DeliveryView(
                  cards: page?.deliverySteps,
                  heading: page?.sectionHeadings['delivery_steps'],
                ),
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

String? _nonEmpty(String? value) => value != null && value.trim().isNotEmpty ? value : null;

bool _sameProject(ProjectSummary left, ProjectSummary right) {
  if (left.id != null && right.id != null && left.id == right.id) return true;
  if (left.slug.trim().isNotEmpty && right.slug.trim().isNotEmpty) {
    return left.slug == right.slug;
  }
  return false;
}
