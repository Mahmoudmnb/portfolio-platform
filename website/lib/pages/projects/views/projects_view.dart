import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../../core/api/public_api.dart';
import '../../../core/models/project.dart';
import '../../../core/utils/app_constants.dart';
import '../components/project_card.dart';

class ProjectsView extends AsyncStatelessComponent {
  @override
  Future<Component> build(BuildContext context) async {
    try {
      final projects = await PublicApi().projects();
      if (projects.isEmpty) {
        return EmptyCard(
          title: "No Projects Available",
          description: "There are no projects to display right now. Check back soon for new updates and additions!",
        );
      }
      return section(
        classes: "w-full max-w-7xl mx-auto px-6 sm:px-8 mb-24",
        [
          div(
            id: "projects-grid",
            classes: "grid grid-cols-1 md:grid-cols-2 gap-8",
            projects.map(_projectCard).toList(),
          ),
        ],
      );
    } catch (_) {
      return section(
        classes: "w-full max-w-7xl mx-auto px-6 sm:px-8 mb-24",
        [div(id: "projects-grid", classes: "grid grid-cols-1 md:grid-cols-2 gap-8", AppConstants.projects)],
      );
    }
  }

  ProjectCard _projectCard(Project project) {
    String? storeUrl(String platform) => project.storeLinks
        .where((storeLink) => storeLink.platform == platform)
        .map((storeLink) => storeLink.url)
        .firstOrNull;
    return ProjectCard(
      dataCategories: project.category?.slug ?? project.projectType ?? 'project',
      imageSrc: project.cover?.thumbnailUrl ?? '',
      imageAlt: project.cover?.alt ?? project.title,
      platformLabel: project.platforms.isEmpty
          ? (project.projectType ?? 'Project')
          : project.platforms.map((value) => value.toUpperCase()).join(' • '),
      categoryLabel: project.category?.name.toUpperCase() ?? 'PROJECT',
      title: project.title,
      description: project.summary ?? '',
      bulletPoints: project.outcomes,
      tags: project.technologies.map((technology) => technology.name).toList(),
      androidUrl: storeUrl('android'),
      iosUrl: storeUrl('ios'),
    );
  }
}

class EmptyCard extends StatelessComponent {
  final String title, description;

  EmptyCard({super.key, required this.title, required this.description});
  @override
  Component build(BuildContext context) {
    return section(
      classes: "w-full max-w-7xl mx-auto px-6 sm:px-8 mb-24",
      [
        div(
          id: "empty-projects-container",
          classes:
              "flex flex-col items-center justify-center p-16 bg-zinc-900/50 border border-zinc-800 rounded-2xl text-center shadow-sm",
          [
            div(
              classes:
                  "w-16 h-16 bg-zinc-800 text-zinc-400 rounded-full flex items-center justify-center mb-6 shadow-inner",
              [
                span(classes: "text-2xl", [.text("📂")]),
              ],
            ),
            h3(
              classes: "text-xl font-bold text-zinc-100 mb-2",
              [.text(title)],
            ),
            p(
              classes: "text-zinc-400 max-w-md mb-6",
              [.text(description)],
            ),
          ],
        ),
      ],
    );
  }
}

class ErrorCard extends StatelessComponent {
  final String error;

  ErrorCard({super.key, required this.error});
  @override
  Component build(BuildContext context) {
    return section(
      classes: "w-full max-w-7xl mx-auto px-6 sm:px-8 mb-24",
      [
        div(
          id: "error-container",
          classes:
              "flex flex-col items-center justify-center p-12 bg-red-950/30 border border-red-900/50 rounded-2xl text-center shadow-sm",
          [
            div(
              classes:
                  "w-16 h-16 bg-red-900/40 text-red-400 rounded-full flex items-center justify-center mb-6 shadow-inner",
              [
                span(classes: "text-3xl font-bold", [.text("!")]),
              ],
            ),
            h3(
              classes: "text-xl font-bold text-red-200 mb-2",
              [.text("Failed to Load Content")],
            ),
            p(
              classes: "text-red-300 max-w-md mb-6",
              [.text("Something went wrong while fetching the data. $error")],
            ),
          ],
        ),
      ],
    );
  }
}
