import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../models/site_settings.dart';

class AppHeader extends StatelessComponent {
  final List<({String name, String url, bool isSelected})> tabs;
  final SiteSettings? settings;
  final String currentPath;

  const AppHeader({required this.tabs, required this.currentPath, this.settings});

  @override
  Component build(BuildContext context) {
    final configuredLinks = settings?.navigation;
    final links = configuredLinks == null
        ? tabs
              .map(
                (tab) => SiteLink(
                  label: tab.name,
                  url: tab.url,
                  sortOrder: 0,
                  isVisible: true,
                  openInNewTab: false,
                ),
              )
              .toList()
        : settings!.visibleLinks(configuredLinks);
    final siteTitle = settings?.siteTitle.trim().isNotEmpty == true ? settings!.siteTitle : 'Brothers-Tech';

    return header(
      classes:
          'fixed top-0 left-0 right-0 w-full z-50 bg-surface/80 backdrop-blur-xl border-b border-[rgba(255,255,255,0.08)] transition-all duration-300',
      [
        div(
          classes: 'h-20 max-w-7xl mx-auto px-6 sm:px-8 flex items-center justify-between',
          [
            a(
              classes: 'flex items-center gap-2 group',
              href: '/',
              attributes: const {'data-path': 'home'},
              [
                span(
                  classes:
                      'font-headline-sm text-headline-sm text-on-surface tracking-tight font-semibold group-hover:text-primary transition-colors',
                  [.text(siteTitle)],
                ),
                span(classes: 'h-2 w-2 rounded-full bg-secondary shadow-[0_0_8px_#4cd7f6]', []),
              ],
            ),
            nav(
              classes:
                  'hidden md:flex items-center gap-1 bg-surface-container-lowest/60 px-2 py-1.5 rounded-xl border border-[rgba(255,255,255,0.05)]',
              attributes: const {
                'data-active-classes': 'bg-surface-container-high text-primary font-medium rounded-lg',
              },
              [for (final link in links) _navigationLink(link)],
            ),
            div(
              classes: 'flex items-center gap-4',
              [
                a(
                  classes:
                      'hidden sm:inline-flex items-center justify-center h-10 px-5 rounded-lg bg-primary-container text-on-primary-container font-body-md text-body-md font-medium hover:bg-primary transition-all duration-200 shadow-[inset_0_1px_0_rgba(255,255,255,0.2)] hover:shadow-[0_0_16px_rgba(77,142,255,0.4)]',
                  href: '/contact',
                  attributes: const {'data-path': 'contact'},
                  [.text('Start a Project →')],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Component _navigationLink(SiteLink link) {
    final selected = _normalizePath(link.url) == _normalizePath(currentPath);
    return a(
      classes: selected
          ? 'px-4 py-2 transition-colors bg-surface-container-high text-primary font-medium rounded-lg'
          : 'px-4 py-2 text-on-surface-variant font-body-md text-body-md hover:text-on-surface hover:bg-surface-container-high transition-colors rounded-lg',
      href: link.url,
      target: link.openInNewTab ? Target.blank : null,
      attributes: {
        'data-path': _dataPath(link.url),
        if (selected) 'aria-current': 'page',
        if (link.openInNewTab) 'rel': 'noopener noreferrer',
      },
      [.text(link.label)],
    );
  }

  String _normalizePath(String value) {
    final uri = Uri.tryParse(value);
    var path = uri?.path ?? value;
    if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
    return path.isEmpty ? '/' : path;
  }

  String _dataPath(String value) {
    final path = _normalizePath(value);
    return path == '/' ? 'home' : path.split('/').where((part) => part.isNotEmpty).firstOrNull ?? 'home';
  }
}
