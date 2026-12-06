import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../pages/about/views/team_members_view.dart';
import '../../pages/contact/views/contact_form_view.dart';
import '../../pages/projects/views/projects_view.dart';
import '../../pages/services/views/features_view.dart';
import '../api/public_api.dart';
import '../models/content.dart';
import '../models/project.dart';

class BackendPageBody extends AsyncStatelessComponent {
  const BackendPageBody({required this.pageKey, required this.fallback, super.key});
  final String pageKey;
  final List<Component> fallback;

  @override
  Future<Component> build(BuildContext context) async {
    try {
      final page = await PublicApi().page(pageKey);
      return .fragment(_sections(page));
    } catch (_) {
      return .fragment(fallback);
    }
  }

  List<Component> _sections(PageContent page) {
    final content = page.content;
    final components = <Component>[];
    final lead = content['hero'] ?? content['intro'];
    if (lead is Map<String, dynamic>) {
      components.add(_lead(lead));
    }

    for (final entry in content.entries) {
      if (const {'hero', 'intro', 'section_headings', 'cta', 'form'}.contains(entry.key)) continue;
      if (entry.value is List) {
        components.add(
          _listSection(entry.key, (entry.value as List).whereType<Map<String, dynamic>>().toList(), content),
        );
      }
    }

    if (pageKey == 'home' && page.featuredProjects.isNotEmpty) {
      components.add(_projects('Featured projects', page.featuredProjects.map(Project.fromJson).toList()));
    }
    if (pageKey == 'about') components.add(TeamMembersView());
    if (pageKey == 'services') components.add(const FeaturesView());
    if (pageKey == 'projects') components.add(ProjectsView());
    if (pageKey == 'contact') {
      final form = content['form'] is JsonMap ? content['form'] as JsonMap : const <String, dynamic>{};
      components.add(
        ContactFormView(
          nameLabel: form['name_label'] as String? ?? 'Your Name',
          emailLabel: form['email_label'] as String? ?? 'Work Email',
          subjectLabel: form['subject_label'] as String? ?? 'Subject',
          messageLabel: form['message_label'] as String? ?? 'Tell us about your project',
          submitLabel: form['submit_label'] as String? ?? 'Send Inquiry',
          sendingLabel: form['sending_label'] as String? ?? 'Sending...',
          successMessage: form['success_message'] as String? ?? 'Your inquiry has been received.',
          errorMessage: form['error_message'] as String? ?? "We couldn't send your inquiry. Please try again shortly.",
          confidentialityNote: form['confidentiality_note'] as String? ?? 'Your project details remain confidential',
        ),
      );
    }
    if (content['cta'] is Map<String, dynamic>) components.add(_cta(content['cta'] as Map<String, dynamic>));
    return components;
  }

  Component _lead(JsonMap data) => section(
    classes: 'relative w-full overflow-hidden pt-20 pb-16 lg:pt-28 lg:pb-24',
    [
      div(classes: 'max-w-7xl mx-auto px-6 sm:px-8', [
        if (data['eyebrow'] is String)
          p(classes: 'text-secondary font-label-mono uppercase tracking-widest mb-5', [
            .text(data['eyebrow'] as String),
          ]),
        h1(classes: 'max-w-5xl text-4xl sm:text-6xl lg:text-7xl font-bold tracking-tight text-on-surface', [
          .text(requiredString(data, 'title')),
        ]),
        if (data['description'] is String)
          p(classes: 'mt-7 max-w-3xl text-lg text-on-surface-variant leading-8', [
            .text(data['description'] as String),
          ]),
        div(classes: 'mt-9 flex flex-wrap gap-4', [
          if (data['primary_cta'] is Map<String, dynamic>) _leadCta(data['primary_cta'] as JsonMap, true),
          if (data['secondary_cta'] is Map<String, dynamic>) _leadCta(data['secondary_cta'] as JsonMap, false),
        ]),
      ]),
    ],
  );

  Component _leadCta(JsonMap data, bool primary) => a(
    href: requiredString(data, 'url'),
    classes: primary
        ? 'px-6 py-3 rounded-lg bg-primary text-on-primary font-semibold'
        : 'px-6 py-3 rounded-lg border border-outline-variant text-on-surface font-semibold',
    [.text(requiredString(data, 'label'))],
  );

  Component _listSection(String key, List<JsonMap> items, JsonMap content) {
    final headings = content['section_headings'];
    final heading = headings is JsonMap && headings[key] is JsonMap ? headings[key] as JsonMap : null;
    final visible = items.where((item) => item['is_visible'] != false).toList()
      ..sort(
        (firstItem, secondItem) =>
            (firstItem['sort_order'] as int? ?? 0).compareTo(secondItem['sort_order'] as int? ?? 0),
      );
    return section(classes: 'w-full max-w-7xl mx-auto px-6 sm:px-8 py-16', [
      p(classes: 'text-secondary uppercase tracking-widest text-sm', [
        .text((heading?['eyebrow'] as String?) ?? _label(key)),
      ]),
      h2(classes: 'mt-3 text-3xl md:text-5xl font-bold', [.text((heading?['title'] as String?) ?? _label(key))]),
      if (heading?['description'] is String)
        p(classes: 'mt-4 max-w-3xl text-on-surface-variant', [.text(heading!['description'] as String)]),
      if (visible.isEmpty)
        div(classes: 'mt-10 rounded-xl border border-outline-variant/30 p-8 text-on-surface-variant', [
          .text('Nothing is published in this section yet.'),
        ])
      else
        div(classes: 'mt-10 grid md:grid-cols-2 lg:grid-cols-3 gap-6', visible.map(_contentCard).toList()),
    ]);
  }

  Component _contentCard(
    JsonMap item,
  ) => article(classes: 'rounded-xl border border-outline-variant/30 bg-surface-container-low p-6', [
    if (item['icon_key'] is String)
      span(classes: 'material-symbols-outlined text-primary text-3xl', [.text(_safeIcon(item['icon_key'] as String))]),
    h3(classes: 'mt-4 text-xl font-semibold', [.text(requiredString(item, 'title'))]),
    if (item['description'] is String)
      p(classes: 'mt-3 text-on-surface-variant leading-7', [.text(item['description'] as String)]),
    if (item['value'] is String) p(classes: 'mt-4 text-2xl font-bold text-secondary', [.text(item['value'] as String)]),
  ]);

  Component _projects(String title, List<Project> projects) => section(
    classes: 'max-w-7xl mx-auto px-6 sm:px-8 py-16',
    [
      h2(classes: 'text-3xl md:text-5xl font-bold', [.text(title)]),
      div(
        classes: 'mt-10 grid md:grid-cols-2 gap-6',
        projects
            .map(
              (project) => a(
                href: '/projects/${project.slug}',
                classes: 'block rounded-xl overflow-hidden border border-outline-variant/30 bg-surface-container-low',
                [
                  if (project.cover != null)
                    img(
                      src: project.cover!.thumbnailUrl,
                      alt: project.cover!.alt ?? project.title,
                      classes: 'w-full aspect-video object-cover',
                    ),
                  div(classes: 'p-6', [
                    h3(classes: 'text-2xl font-semibold', [.text(project.title)]),
                    if (project.summary != null) p(classes: 'mt-3 text-on-surface-variant', [.text(project.summary!)]),
                  ]),
                ],
              ),
            )
            .toList(),
      ),
    ],
  );

  Component _cta(JsonMap data) => section(classes: 'max-w-7xl mx-auto px-6 sm:px-8 py-20', [
    div(classes: 'rounded-2xl bg-surface-container-high p-8 md:p-12 text-center', [
      h2(classes: 'text-3xl md:text-5xl font-bold', [.text(requiredString(data, 'title'))]),
      if (data['description'] is String)
        p(classes: 'mt-4 text-on-surface-variant', [.text(data['description'] as String)]),
      a(
        href: requiredString(data, 'button_url'),
        classes: 'inline-block mt-8 px-6 py-3 rounded-lg bg-primary text-on-primary font-semibold',
        [.text(requiredString(data, 'button_label'))],
      ),
    ]),
  ]);

  String _label(String value) =>
      value.split('_').map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}').join(' ');
  String _safeIcon(String value) => RegExp(r'^[a-z][a-z0-9_\-]*$').hasMatch(value) ? value : 'code';
}
