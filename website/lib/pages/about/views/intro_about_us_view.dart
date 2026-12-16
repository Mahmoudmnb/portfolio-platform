import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';

class IntroAboutUsView extends StatelessComponent {
  final HomeHero? intro;
  final List<HomeCard>? highlights;

  const IntroAboutUsView({this.intro, this.highlights});

  @override
  Component build(BuildContext context) {
    final title = intro?.title ?? 'Small Team. Serious Software.';
    final highlighted = intro?.highlightedText ?? 'Serious Software.';
    final titleParts = _splitTitle(title, highlighted);
    final items = highlights ?? _fallbackHighlights;
    return section(
      classes: "relative w-full max-w-7xl mx-auto px-6 sm:px-8 pt-16 sm:pt-24 pb-20 sm:pb-28",
      [
        div(
          classes: "max-w-4xl flex flex-col items-start space-y-6 sm:space-y-8",
          [
            div(
              classes: "inline-flex items-center gap-2.5 px-3 py-1 rounded-full bg-surface-container-low shadow-sm",
              [
                span(
                  classes: "inline-block w-2 h-2 rounded-full bg-secondary shadow-[0_0_8px_#4cd7f6] animate-pulse",
                  [],
                ),
                span(
                  classes: "font-label-mono text-label-mono text-secondary tracking-widest uppercase",
                  [
                    .text(intro?.eyebrow ?? 'ABOUT BROTHERS-TECH'),
                  ],
                ),
              ],
            ),
            h1(
              classes: "font-display-hero text-display-hero text-on-surface tracking-tight",
              [
                .text(' ${titleParts.before}'),
                span(
                  classes: "block bg-gradient-to-r from-primary via-secondary to-primary bg-clip-text text-transparent",
                  [
                    .text('${titleParts.highlighted} '),
                  ],
                ),
              ],
            ),
            p(
              classes: "font-body-lg text-body-lg text-on-surface-variant max-w-2xl leading-relaxed",
              [
                .text(
                  ' ${intro?.description ?? 'Brothers-Tech is a software development team focused on building practical, reliable digital products across mobile, web and desktop.'} ',
                ),
              ],
            ),
            div(
              classes: "pt-4 flex flex-wrap items-center gap-3 sm:gap-4 font-label-mono text-label-mono text-tertiary",
              [
                for (var index = 0; index < items.length; index++) ...[
                  if (index > 0) span(classes: 'text-outline-variant', [.text('•')]),
                  span(classes: 'flex items-center gap-2', [
                    span(
                      classes: 'material-symbols-outlined text-secondary text-[16px]',
                      [.text(items[index].iconKey ?? 'verified')],
                    ),
                    .text(' ${items[index].title} '),
                  ]),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }

  ({String before, String highlighted}) _splitTitle(String title, String highlighted) {
    final index = title.indexOf(highlighted);
    if (highlighted.isEmpty || index < 0) return (before: title, highlighted: '');
    return (before: title.substring(0, index), highlighted: title.substring(index));
  }
}

const _fallbackHighlights = [
  HomeCard(title: 'Practitioner-Led', iconKey: 'verified'),
  HomeCard(title: 'Direct Communication', iconKey: 'forum', sortOrder: 1),
  HomeCard(title: 'Multi-Platform Craft', iconKey: 'devices', sortOrder: 2),
];
