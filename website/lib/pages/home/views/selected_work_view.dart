import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/primary_selected_work_card.dart';
import '../components/selected_work_card.dart';

class SelectedWorkView extends StatelessComponent {
  final List<HomeProject>? projects;
  final HomeHeading? heading;

  const SelectedWorkView({this.projects, this.heading});

  @override
  Component build(BuildContext context) {
    final usableProjects = projects?.where((project) => project.cover?.url != null).toList() ?? const [];
    final hasProjects = usableProjects.isNotEmpty;
    return section(
      id: "selected-work",
      classes: "w-full bg-surface-container-low py-20 lg:py-28 relative",
      [
        div(
          classes: "max-w-7xl mx-auto px-6 sm:px-8",
          [
            div(
              classes: "flex flex-col md:flex-row md:items-end justify-between mb-16 gap-6",
              [
                div(
                  classes: "max-w-2xl space-y-4",
                  [
                    div(
                      classes:
                          "inline-flex items-center gap-2 font-label-mono text-label-mono uppercase tracking-wider text-secondary",
                      [
                        span(classes: "h-1.5 w-1.5 rounded-full bg-secondary", []),
                        span([
                          .text(heading?.eyebrow ?? 'SELECTED WORK'),
                        ]),
                      ],
                    ),
                    h2(
                      classes:
                          "font-headline-lg text-headline-lg lg:text-[44px] lg:leading-[52px] text-on-surface font-semibold tracking-tight",
                      [
                        .text(' ${heading?.title ?? 'Software Built for the Real World.'} '),
                      ],
                    ),
                    p(
                      classes: "font-body-lg text-body-lg text-on-surface-variant",
                      [
                        .text(
                          ' ${heading?.description ?? 'Showcase of selected applications and digital platforms engineered by Brothers-Tech.'} ',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            PrimarySelectedWorkCard(project: hasProjects ? usableProjects.first : null),
            div(
              classes: "grid grid-cols-1 md:grid-cols-2 gap-8",
              [
                if (!hasProjects) ...[
                  SelectedWorkCard(
                    subtitle: "Quran Institute Management System • Android • Desktop",
                    title: "Alsaad Institute",
                    description:
                        "A multi-platform institute management system with separate applications for administrators, teachers, and students.",
                    primaryImageUrl: 'assets/images/alsaad/admin-desktop.png',
                    secondaryImages: [
                      (
                        url: 'assets/images/alsaad/user-mobile.png',
                        top: null,
                        bottom: 0,
                        left: 3,
                        right: null,
                      ),
                    ],
                    tags: ["Admin Portal", "Teacher App", "Student App", "Academic Tracking"],
                    links: [
                      (
                        name: "Android",
                        url: "https://play.google.com/store/apps/details?id=com.brothers.alsaad_mosque_institute",
                        iconName: "android",
                      ),
                    ],
                  ),
                  SelectedWorkCard(
                    subtitle: "Driving School Booking Platform • Canadian Market",
                    title: "Drisavo - Driving School Booking Platform",
                    description: "Driving lesson booking platform for the Canadian market.",
                    primaryImageUrl: 'assets/images/drisavo/cover.png',
                    tags: ["Android/iOS", "Chat", "Payment", "Map Tracking"],
                    links: [
                      (
                        name: "Android",
                        url: "https://play.google.com/store/apps/details?id=com.mkhalid.drisavo",
                        iconName: "android",
                      ),
                      (
                        name: "IOS",
                        url: "https://play.google.com/store/apps/details?id=com.mkhalid.drisavo",
                        iconName: "android",
                      ),
                    ],
                  ),
                ] else
                  for (final project in usableProjects.skip(1)) _projectCard(project),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Component _projectCard(HomeProject project) => SelectedWorkCard(
    subtitle: [if (project.category != null) project.category!, ...project.platforms].join(' • '),
    title: project.title,
    description: project.summary,
    primaryImageUrl: project.cover!.url!,
    tags: {...project.platforms, ...project.technologies}.toList(),
    links: _links(project).map((link) => (name: link.label, url: link.url, iconName: _icon(link.platform))).toList(),
  );

  List<HomeProjectLink> _links(HomeProject project) {
    if (project.links.isNotEmpty) return project.links;
    final url = project.demoUrl ?? project.externalUrl;
    return url == null ? const [] : [HomeProjectLink(label: 'View Project', url: url)];
  }

  String _icon(String? platform) => switch (platform) {
    'android' => 'android',
    'web' => 'language',
    _ => 'open_in_new',
  };
}
