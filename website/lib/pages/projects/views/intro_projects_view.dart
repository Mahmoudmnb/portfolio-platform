import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';

class IntroProjectsView extends StatelessComponent {
  final HomeHero? intro;
  final List<HomeCard>? highlights;

  const IntroProjectsView({this.intro, this.highlights});

  @override
  Component build(BuildContext context) {
    final title = intro?.title.trim().isNotEmpty == true ? intro!.title : "Products We've Brought to Life.";
    final highlighted = intro?.highlightedText?.trim().isNotEmpty == true
        ? intro!.highlightedText!
        : 'Brought to Life.';
    final titleParts = _splitTitle(title, highlighted);
    final eyebrow = _splitEyebrow(intro?.eyebrow);
    final configuredItems =
        highlights == null
              ? const <HomeCard>[]
              : highlights!.where((item) => item.isVisible && item.title.trim().isNotEmpty).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final items = configuredItems.isEmpty ? _fallbackHighlights : configuredItems;
    return section(
      classes: "relative w-full max-w-7xl mx-auto px-6 sm:px-8 pt-10 pb-16 overflow-hidden",
      [
        div(
          classes:
              "absolute -top-24 left-1/4 w-96 h-96 bg-primary/10 rounded-full blur-[128px] pointer-events-none -z-10",
          [],
        ),
        div(
          classes:
              "absolute top-1/2 right-10 w-80 h-80 bg-secondary/10 rounded-full blur-[110px] pointer-events-none -z-10",
          [],
        ),
        div(
          classes: "flex flex-col items-start gap-6 max-w-4xl",
          [
            div(
              classes:
                  "inline-flex items-center gap-2 px-3 py-1 rounded-full bg-surface-container-high border border-outline-variant/30 backdrop-blur-md",
              [
                span(
                  classes: "w-2 h-2 rounded-full bg-secondary shadow-[0_0_10px_#4cd7f6] animate-pulse",
                  [],
                ),
                span(
                  classes: "font-label-mono text-label-mono-xs uppercase tracking-widest text-secondary font-medium",
                  [
                    .text(eyebrow.primary),
                  ],
                ),
                span(
                  classes: "text-outline-variant",
                  [
                    .text("|"),
                  ],
                ),
                span(
                  classes: "font-label-mono text-label-mono-xs text-on-surface-variant",
                  [
                    .text(eyebrow.secondary),
                  ],
                ),
              ],
            ),
            h1(
              classes: "font-display-hero text-display-hero text-on-surface tracking-tight",
              [
                .text(' ${titleParts.before}'),
                span(
                  classes:
                      "text-transparent bg-clip-text bg-gradient-to-r from-primary via-secondary to-secondary-fixed",
                  [
                    .text(titleParts.highlighted),
                  ],
                ),
                .text(titleParts.after),
              ],
            ),
            p(
              classes: "font-body-lg text-body-lg text-on-surface-variant max-w-2xl leading-relaxed",
              [
                .text(
                  ' ${intro?.description?.trim().isNotEmpty == true ? intro!.description! : 'From consumer mobile apps to high-throughput web dashboards and mission-critical desktop systems, explore the digital products engineered and deployed by Brothers-Tech.'} ',
                ),
              ],
            ),
            div(
              classes:
                  "flex flex-wrap items-center gap-x-6 gap-y-3 pt-2 font-label-mono text-label-mono text-on-surface-variant",
              [
                for (var index = 0; index < items.length; index++) ...[
                  if (index > 0) span(classes: "text-outline-variant hidden sm:inline", [.text("•")]),
                  div(classes: "flex items-center gap-2", [
                    span(
                      classes:
                          "material-symbols-outlined ${index == 0 ? 'text-secondary' : 'text-primary'} text-[18px]",
                      [.text(_icon(items[index].iconKey))],
                    ),
                    span(
                      classes: index == 0 ? "text-on-surface font-medium" : null,
                      [.text(items[index].title)],
                    ),
                  ]),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }

  ({String before, String highlighted, String after}) _splitTitle(String title, String highlighted) {
    final index = title.indexOf(highlighted);
    if (highlighted.isEmpty || index < 0) return (before: title, highlighted: '', after: '');
    return (
      before: title.substring(0, index),
      highlighted: highlighted,
      after: title.substring(index + highlighted.length),
    );
  }

  ({String primary, String secondary}) _splitEyebrow(String? value) {
    if (value == null || value.trim().isEmpty) {
      return (primary: 'Selected Work', secondary: 'Production Case Studies');
    }
    final parts = value.split(RegExp(r'\s*[·|]\s*'));
    return (
      primary: parts.first.trim(),
      secondary: parts.length > 1 ? parts.skip(1).join(' · ').trim() : 'Production Case Studies',
    );
  }

  String _icon(String? value) => _icons.contains(value) ? value! : 'verified';
}

const _icons = {'verified', 'phone_iphone', 'laptop_chromebook', 'desktop_windows', 'web', 'devices'};

const _fallbackHighlights = [
  HomeCard(title: '14+ Platforms Shipped', iconKey: 'verified'),
  HomeCard(title: 'Android & iOS', iconKey: 'phone_iphone', sortOrder: 1),
  HomeCard(title: 'Modern Web', iconKey: 'laptop_chromebook', sortOrder: 2),
  HomeCard(title: 'Native Desktop', iconKey: 'desktop_windows', sortOrder: 3),
];
