import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/components/backend_page_body.dart';
import '../../core/components/page_metadata.dart';
import '../../core/components/get_in_touch_view.dart';
import 'components/primary_project_card.dart';
import 'views/delivery_view.dart';
import 'views/intro_projects_view.dart';
import 'views/projects_view.dart';

class ProjectsPage extends StatelessComponent {
  const ProjectsPage();
  @override
  Component build(BuildContext context) {
    return .fragment([
      Document.html(attributes: const {'class': 'dark'}),
      const PageMetadata(
        pageKey: 'projects',
        fallbackTitle: 'Projects | Brothers-Tech',
        fallbackDescription: 'Explore mobile, web, and desktop products designed and deployed by Brothers-Tech.',
      ),
      Document.body(
        attributes: {'class': "bg-background font-body-md text-on-surface antialiased min-h-screen flex flex-col"},
      ),
      Component.fragment([
        AppHeader(
          tabs: [
            (name: "Home", url: "/", isSelected: false),
            (name: "Services", url: "/services", isSelected: false),
            (name: "Projects", url: "/projects", isSelected: true),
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
                BackendPageBody(
                  pageKey: 'projects',
                  fallback: [
                    IntroProjectsView(),
                    PrimaryProjectCard(),
                    ProjectsView(),
                    DeliveryView(),
                    GetInTouchView(),
                  ],
                ),
              ],
            ),
          ],
        ),
        AppFooter(),
      ]),
    ]);
  }
}
