import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../models/site_settings.dart';

class AppFooter extends StatelessComponent {
  final SiteSettings? settings;

  const AppFooter({this.settings});

  @override
  Component build(BuildContext context) {
    final footerSettings = settings?.footer;
    final navigation = settings?.navigation == null
        ? _fallbackNavigation
        : settings!.visibleLinks(settings!.navigation);
    final practices = footerSettings?.practiceLinks == null
        ? _fallbackPractices
        : settings!.visibleLinks(footerSettings!.practiceLinks);
    final footerLinks = footerSettings?.footerLinks == null
        ? const <SiteLink>[]
        : settings!.visibleLinks(footerSettings!.footerLinks);
    final socials = (settings?.socialLinks == null ? const <SiteLink>[] : settings!.visibleLinks(settings!.socialLinks))
        .where((link) => link.label.trim().toLowerCase() != 'ai & machine learning')
        .toList();
    final legalLinks = _legalLinks(settings?.legalLinks);
    final description =
        footerSettings?.description ?? settings?.introduction ?? settings?.tagline ?? _fallbackDescription;
    final copyright = footerSettings?.copyrightText ?? '© 2025 Brothers-Tech Studio. All rights reserved.';
    final establishedYear = footerSettings?.establishedYear ?? 2024;
    final siteTitle = settings?.siteTitle.trim().isNotEmpty == true ? settings!.siteTitle : 'Brothers-Tech';

    return footer(
      classes: 'w-full bg-surface-container-lowest border-t border-[rgba(255,255,255,0.08)] py-16',
      [
        div(
          classes: 'max-w-7xl mx-auto px-6 sm:px-8',
          [
            div(
              classes: 'grid grid-cols-1 md:grid-cols-4 gap-10 mb-12',
              [
                div(classes: 'space-y-4', [
                  div(classes: 'flex items-center gap-2', [
                    span(
                      classes: 'font-headline-sm text-headline-sm text-on-surface font-semibold',
                      [.text(siteTitle)],
                    ),
                    span(classes: 'h-2 w-2 rounded-full bg-secondary shadow-[0_0_8px_#4cd7f6]', []),
                  ]),
                  p(classes: 'font-body-sm text-body-sm text-on-surface-variant leading-relaxed', [.text(description)]),
                  if (socials.isNotEmpty) _linkList(socials, inline: true),
                ]),
                _linkColumn('Navigation', navigation),
                _linkColumn('Practices', practices),
                div([
                  h4(
                    classes: 'font-label-mono text-label-mono text-on-surface uppercase tracking-wider mb-4',
                    [.text('Studio')],
                  ),
                  p(
                    classes: 'font-body-sm text-body-sm text-on-surface-variant mb-4',
                    [
                      .text(
                        settings?.tagline ?? 'Engineering disciplined technical solutions with surgical execution.',
                      ),
                    ],
                  ),
                  if (settings?.contactEmail.isNotEmpty == true)
                    _studioLink(settings!.contactEmail, 'mailto:${settings!.contactEmail}'),
                  if (settings?.phone != null) _studioLink(settings!.phone!, 'tel:${settings!.phone}'),
                  if (settings?.location != null) _studioText(settings!.location!),
                  if (settings?.availabilityText != null)
                    _studioText(settings!.availabilityText!)
                  else if (settings != null)
                    _studioText(_availabilityLabel(settings!.availability)),
                  div(classes: 'flex items-center gap-3 text-secondary font-label-mono text-label-mono', [
                    span([.text('EST. $establishedYear')]),
                    span(classes: 'inline-block w-1.5 h-1.5 rounded-full bg-secondary', []),
                    span([.text('GLOBAL CORE')]),
                  ]),
                ]),
              ],
            ),
            // if (footerLinks.isNotEmpty) div(classes: 'mb-8', [_linkList(footerLinks, inline: true)]),
            div(
              classes:
                  'pt-8 border-t border-[rgba(255,255,255,0.06)] flex flex-col sm:flex-row items-center justify-between gap-4 font-label-mono text-label-mono-xs text-on-surface-variant',
              [
                p([.text(copyright)]),
                if (legalLinks.isNotEmpty) _linkList(legalLinks, inline: true),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Component _linkColumn(String title, List<SiteLink> links) => div([
    h4(
      classes: 'font-label-mono text-label-mono text-on-surface uppercase tracking-wider mb-4',
      [.text(title)],
    ),
    _linkList(links),
  ]);

  Component _linkList(List<SiteLink> links, {bool inline = false}) => ul(
    classes: inline
        ? 'flex flex-wrap items-center gap-x-6 gap-y-2 font-body-sm text-body-sm text-on-surface-variant'
        : 'space-y-2.5 font-body-sm text-body-sm text-on-surface-variant',
    [
      for (final link in links) li([_anchor(link)]),
    ],
  );

  Component _anchor(SiteLink link) => a(
    classes: 'hover:text-primary transition-colors',
    href: link.url,
    target: link.openInNewTab ? Target.blank : null,
    attributes: {
      'data-path': _dataPath(link.url),
      if (link.openInNewTab) 'rel': 'noopener noreferrer',
    },
    [.text(link.label)],
  );

  Component _studioLink(String label, String href) => p(
    classes: 'font-body-sm text-body-sm text-on-surface-variant mb-2',
    [
      a(classes: 'hover:text-primary transition-colors', href: href, [.text(label)]),
    ],
  );

  Component _studioText(String text) => p(
    classes: 'font-body-sm text-body-sm text-on-surface-variant mb-2',
    [.text(text)],
  );

  List<SiteLink> _legalLinks(SiteLegalLinks? legal) => [
    if (legal?.securityPolicyUrl != null)
      SiteLink(
        label: 'Security Policy',
        url: legal!.securityPolicyUrl!,
        sortOrder: 0,
        isVisible: true,
        openInNewTab: false,
      ),
    if (legal?.termsUrl != null)
      SiteLink(label: 'Terms of Service', url: legal!.termsUrl!, sortOrder: 1, isVisible: true, openInNewTab: false),
    if (legal?.privacyPolicyUrl != null)
      SiteLink(
        label: 'Privacy Policy',
        url: legal!.privacyPolicyUrl!,
        sortOrder: 2,
        isVisible: true,
        openInNewTab: false,
      ),
  ];

  String _availabilityLabel(String value) => switch (value) {
    'available' => 'Available for projects',
    'limited' => 'Limited availability',
    'unavailable' => 'Currently unavailable',
    _ => value,
  };

  String _dataPath(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    if (path == '/' || path.isEmpty) return 'home';
    return path.split('/').where((part) => part.isNotEmpty).firstOrNull ?? 'home';
  }
}

const _fallbackDescription =
    ' Architecting elite software systems, AI infrastructure, and mission-critical cloud platforms for modern enterprises. ';

const _fallbackNavigation = [
  SiteLink(label: 'Home', url: '/', sortOrder: 0, isVisible: true, openInNewTab: false),
  SiteLink(label: 'Services', url: '/services', sortOrder: 1, isVisible: true, openInNewTab: false),
  SiteLink(label: 'Projects', url: '/projects', sortOrder: 2, isVisible: true, openInNewTab: false),
  SiteLink(label: 'About', url: '/about', sortOrder: 3, isVisible: true, openInNewTab: false),
  SiteLink(label: 'Contact', url: '/contact', sortOrder: 4, isVisible: true, openInNewTab: false),
];

const _fallbackPractices = [
  SiteLink(label: 'Full-Stack Platforms', url: '/services', sortOrder: 0, isVisible: true, openInNewTab: false),
  SiteLink(label: 'AI & Machine Learning', url: '/services', sortOrder: 1, isVisible: true, openInNewTab: false),
];
