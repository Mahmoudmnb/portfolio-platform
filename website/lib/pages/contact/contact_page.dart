import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../core/api/contact_page_client.dart';
import '../../core/components/app_footer.dart';
import '../../core/components/app_header.dart';
import '../../core/models/site_settings.dart';
import 'views/contact_form_view.dart';
import 'views/what_next_view.dart';

class ContactPage extends AsyncStatelessComponent {
  final SiteSettings? settings;
  final ContactPageClient? client;

  const ContactPage({this.settings, this.client});

  @override
  Future<Component> build(BuildContext context) async {
    final page = await (client ?? ContactPageClient()).fetch();
    final intro = page?.intro;
    final form = page?.form;
    final seo = page?.seo;
    final staticTitle = 'Contact | Brothers-Tech';
    final staticDescription =
        'Tell Brothers-Tech about your software idea, product improvement, or business challenge.';
    final title = _nonEmpty(seo?.title) ?? settings?.defaultSeoTitle ?? staticTitle;
    final description = _nonEmpty(seo?.description) ?? settings?.defaultSeoDescription ?? staticDescription;
    final canonical = _nonEmpty(seo?.canonicalUrl) ?? '/contact';
    final ogTitle = _nonEmpty(seo?.ogTitle) ?? title;
    final ogDescription = _nonEmpty(seo?.ogDescription) ?? description;
    final twitterTitle = _nonEmpty(seo?.twitterTitle) ?? ogTitle;
    final twitterDescription = _nonEmpty(seo?.twitterDescription) ?? ogDescription;
    final introTitle = intro?.title ?? "Let's Build Something Together.";
    final highlighted = intro?.highlightedText ?? 'Something Together.';
    final titleParts = _splitTitle(introTitle, highlighted);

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
      Document.body(attributes: {'class': "bg-background font-body-md text-on-surface antialiased min-h-screen"}),
      Component.fragment([
        AppHeader(
          settings: settings,
          currentPath: '/contact',
          tabs: [
            (name: "Home", url: "/", isSelected: false),
            (name: "Services", url: "/services", isSelected: false),
            (name: "Projects", url: "/projects", isSelected: false),
            (name: "About", url: "/about", isSelected: false),
            (name: "Contact", url: "/contact", isSelected: true),
          ],
        ),
        main_(
          classes: "w-full pt-20 bg-background min-h-screen",
          [
            div(
              classes: "flex flex-col w-full",
              [
                div(
                  classes: "relative w-full overflow-hidden",
                  [
                    div(
                      classes:
                          "absolute top-0 left-1/2 -translate-x-1/2 w-[720px] h-[340px] bg-gradient-to-b from-primary/15 via-secondary/5 to-transparent blur-3xl pointer-events-none -z-10",
                      [],
                    ),
                    section(
                      classes: "max-w-7xl mx-auto px-6 sm:px-8 pt-12 pb-16 w-full",
                      [
                        div(
                          classes: "flex flex-col items-start gap-4 max-w-3xl",
                          [
                            div(
                              classes:
                                  "inline-flex items-center gap-2 px-3 py-1 rounded-full bg-surface-container-high border border-outline-variant/40 shadow-sm",
                              [
                                span(
                                  classes:
                                      "w-1.5 h-1.5 rounded-full bg-secondary shadow-[0_0_8px_#4cd7f6] animate-pulse",
                                  [],
                                ),
                                span(
                                  classes: "font-label-mono text-label-mono text-secondary tracking-widest uppercase",
                                  [
                                    .text(intro?.eyebrow ?? 'Contact'),
                                  ],
                                ),
                              ],
                            ),
                            h1(
                              classes:
                                  "font-headline-lg text-headline-lg md:text-[54px] md:leading-[62px] text-on-surface tracking-tight font-semibold mt-1",
                              [
                                .text(' ${titleParts.before}'),
                                span(
                                  classes:
                                      "bg-clip-text text-transparent bg-gradient-to-r from-primary via-secondary to-primary-container",
                                  [
                                    .text(titleParts.highlighted),
                                  ],
                                ),
                                .text(titleParts.after),
                              ],
                            ),
                            p(
                              classes:
                                  "font-body-lg text-body-lg text-on-surface-variant max-w-2xl leading-relaxed mt-1",
                              [
                                .text(
                                  ' ${intro?.description ?? 'Have a software idea, an existing product that needs improvement, or a business problem that technology could solve? Tell us about it.'} ',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    ContactFormView(
                      nameLabel: form?.nameLabel,
                      emailLabel: form?.emailLabel,
                      subjectLabel: form?.subjectLabel,
                      messageLabel: form?.messageLabel,
                      submitLabel: form?.submitLabel,
                      sendingLabel: form?.sendingLabel,
                      successMessage: form?.successMessage,
                      errorMessage: form?.errorMessage,
                      confidentialityNote: form?.confidentialityNote,
                    ),
                    WhatNextView(),
                  ],
                ),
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

({String before, String highlighted, String after}) _splitTitle(String title, String highlighted) {
  final index = title.indexOf(highlighted);
  if (highlighted.isEmpty || index < 0) return (before: title, highlighted: '', after: '');
  return (
    before: title.substring(0, index),
    highlighted: highlighted,
    after: title.substring(index + highlighted.length),
  );
}
