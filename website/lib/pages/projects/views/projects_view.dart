import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/projects_page_data.dart';
import '../../../core/utils/app_constants.dart';
import '../components/project_card.dart';

class ProjectsView extends StatelessComponent {
  final List<ProjectSummary>? projects;

  const ProjectsView({this.projects});

  @override
  Component build(BuildContext context) {
    final dynamicProjects = projects?.where((project) => project.isUsable).toList() ?? const <ProjectSummary>[];
    final cards = dynamicProjects.isEmpty
        ? AppConstants.projects
        : dynamicProjects
              .map(
                (project) => ProjectCard(
                  dataCategories: project.dataCategories,
                  imageSrc: project.cover!.url!,
                  imageAlt: project.cover?.alt?.trim().isNotEmpty == true ? project.cover!.alt! : project.title,
                  platformLabel: project.platformLabel,
                  categoryLabel: (project.categoryName ?? project.projectType ?? 'PROJECT').toUpperCase(),
                  title: project.title,
                  description: project.summary,
                  bulletPoints: const [],
                  tags: project.technologies,
                  androidUrl: project.storeUrl('android'),
                  iosUrl: project.storeUrl('ios'),
                ),
              )
              .toList();

    return section(
      classes: 'w-full max-w-7xl mx-auto px-6 sm:px-8 mb-24',
      [
        div(id: 'projects-grid', classes: 'grid grid-cols-1 md:grid-cols-2 gap-8', cards),
      ],
    );
  }
}
