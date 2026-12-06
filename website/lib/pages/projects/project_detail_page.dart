import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/public_api.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/models/project.dart';

class ProjectDetailPage extends AsyncStatelessComponent {
  const ProjectDetailPage({required this.slug, super.key});
  final String slug;

  @override
  Future<Component> build(BuildContext context) async {
    try {
      final project = await PublicApi().project(slug);
      unawaited(PublicApi().analytics(eventName: 'entry_view', path: '/entries/${project.slug}', entryId: project.id));
      return _content(project);
    } on ApiFailure catch (failure) {
      return _notFound(failure.kind == ApiFailureKind.notFound);
    } catch (_) {
      return _notFound(false);
    }
  }

  Component _content(Project project) {
    final title = project.seoTitle ?? project.title;
    final description = project.seoDescription ?? project.summary ?? '';
    return .fragment([
      Document.html(attributes: const {'class': 'dark'}),
      Document.head(
        title: title,
        meta: {'description': description, 'og:title': title, 'og:description': description},
        children: [
          if (project.cover != null) meta(attributes: {'property': 'og:image', 'content': project.cover!.url}),
        ],
      ),
      Document.body(attributes: {'class': 'bg-background font-body-md text-on-surface antialiased min-h-screen'}),
      AppHeader(tabs: _tabs()),
      main_(classes: 'pt-28 pb-24 max-w-6xl mx-auto px-6 sm:px-8', [
        a(href: '/projects', classes: 'text-primary font-medium', [.text('← All projects')]),
        div(classes: 'mt-8 grid lg:grid-cols-2 gap-12 items-center', [
          div([
            p(classes: 'text-secondary uppercase tracking-widest font-label-md', [
              .text(project.category?.name ?? project.projectType ?? 'Project'),
            ]),
            h1(classes: 'mt-4 text-4xl md:text-6xl font-bold tracking-tight', [.text(project.title)]),
            if (project.summary != null)
              p(classes: 'mt-6 text-xl text-on-surface-variant leading-relaxed', [.text(project.summary!)]),
            div(
              classes: 'mt-7 flex flex-wrap gap-2',
              project.technologies
                  .map(
                    (item) =>
                        span(classes: 'px-3 py-1 rounded-full bg-surface-container-high text-sm', [.text(item.name)]),
                  )
                  .toList(),
            ),
          ]),
          if (project.cover != null)
            img(
              src: project.cover!.url,
              alt: project.cover!.alt ?? project.title,
              width: project.cover!.width,
              height: project.cover!.height,
              classes: 'w-full rounded-2xl border border-outline-variant/30',
            ),
        ]),
        if (project.description != null) _textSection('Overview', project.description!),
        if (project.challenge != null) _textSection('Challenge', project.challenge!),
        if (project.solution != null) _textSection('Solution', project.solution!),
        if (project.outcomes.isNotEmpty)
          section(classes: 'mt-16', [
            h2(classes: 'text-3xl font-bold mb-6', [.text('Outcomes')]),
            ul(
              classes: 'space-y-3',
              project.outcomes.map((item) => li(classes: 'text-on-surface-variant', [.text('• $item')])).toList(),
            ),
          ]),
        if (project.gallery.isNotEmpty)
          section(
            classes: 'mt-16 grid md:grid-cols-2 gap-6',
            project.gallery
                .map(
                  (item) => img(
                    src: item.media.url,
                    alt: item.altText ?? item.media.alt ?? project.title,
                    width: item.media.width,
                    height: item.media.height,
                    classes: 'w-full rounded-xl',
                  ),
                )
                .toList(),
          ),
        if (project.storeLinks.isNotEmpty || project.repositoryUrl != null || project.demoUrl != null)
          div(classes: 'mt-16 flex flex-wrap gap-4', [
            ...project.storeLinks.map((item) => _external(item.url, item.label)),
            if (project.repositoryUrl != null) _external(project.repositoryUrl!, 'Repository'),
            if (project.demoUrl != null) _external(project.demoUrl!, 'Live demo'),
          ]),
      ]),
      AppFooter(),
    ]);
  }

  Component _textSection(String title, String value) => section(classes: 'mt-16 max-w-3xl', [
    h2(classes: 'text-3xl font-bold mb-5', [.text(title)]),
    p(classes: 'text-on-surface-variant leading-8 whitespace-pre-wrap', [.text(value)]),
  ]);
  Component _external(String url, String label) => a(
    href: url,
    target: Target.blank,
    classes: 'px-5 py-3 rounded-lg bg-primary text-on-primary font-semibold',
    [.text(label)],
  );
  Component _notFound(bool missing) => .fragment([
    Document.head(title: missing ? 'Project not found | Brothers-Tech' : 'Project unavailable | Brothers-Tech'),
    Document.body(attributes: {'class': 'bg-background font-body-md text-on-surface antialiased min-h-screen'}),
    main_(classes: 'min-h-screen flex flex-col items-center justify-center px-6 text-center', [
      h1(classes: 'text-4xl font-bold', [.text(missing ? 'Project not found' : 'Project temporarily unavailable')]),
      p(classes: 'mt-4 text-on-surface-variant', [
        .text(missing ? 'This project may have moved or is no longer published.' : 'Please try again shortly.'),
      ]),
      a(href: '/projects', classes: 'mt-8 text-primary font-semibold', [.text('Return to projects')]),
    ]),
  ]);
  List<({String name, String url, bool isSelected})> _tabs() => const [
    (name: 'Home', url: '/', isSelected: false),
    (name: 'Services', url: '/services', isSelected: false),
    (name: 'Projects', url: '/projects', isSelected: true),
    (name: 'About', url: '/about', isSelected: false),
    (name: 'Contact', url: '/contact', isSelected: false),
  ];
}
