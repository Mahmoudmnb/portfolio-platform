import 'package:jaspr/server.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'core/api/site_settings_client.dart';
import 'pages/about/about_page.dart';
import 'pages/contact/contact_page.dart';
import 'pages/home/home_page.dart';
import 'pages/projects/projects_page.dart';
import 'pages/services/services_page.dart';

class App extends AsyncStatelessComponent {
  const App({super.key});

  @override
  Future<Component> build(BuildContext context) async {
    final settings = await SiteSettingsClient().fetch();
    return Router(
      routes: [
        Route(
          path: '/',
          title: 'Brothers-Tech | Software That Moves Businesses Forward',
          builder: (_, _) => HomePage(settings: settings),
        ),
        Route(
          path: '/services',
          title: 'Services | Brothers-Tech',
          builder: (_, _) => ServicesPage(settings: settings),
        ),
        Route(
          path: '/projects',
          title: 'Projects | Brothers-Tech',
          builder: (_, _) => ProjectsPage(settings: settings),
        ),
        Route(
          path: '/about',
          title: 'About | Brothers-Tech',
          builder: (_, _) => AboutPage(settings: settings),
        ),
        Route(
          path: '/contact',
          title: 'Contact | Brothers-Tech',
          builder: (_, _) => ContactPage(settings: settings),
        ),
      ],
    );
  }
}
