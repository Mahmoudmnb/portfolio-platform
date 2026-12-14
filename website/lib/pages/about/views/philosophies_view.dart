import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';

class PhilosophiesView extends StatelessComponent {
  final List<HomeCard>? philosophies;
  final HomeHeading? heading;

  const PhilosophiesView({this.philosophies, this.heading});

  @override
  Component build(BuildContext context) {
    final items = philosophies ?? _fallbackPhilosophies;
    return section(
      classes: "relative w-full max-w-7xl mx-auto px-6 sm:px-8 py-16 sm:py-24",
      [
        div(
          classes: "rounded-xl bg-surface-container-lowest p-8 sm:p-14 shadow-2xl relative overflow-hidden",
          [
            div(
              classes:
                  "absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-transparent via-secondary to-transparent opacity-80",
              [],
            ),
            div(
              classes: "max-w-2xl mb-12 sm:mb-16",
              [
                div(
                  classes:
                      "flex items-center gap-2 font-label-mono text-label-mono text-secondary uppercase tracking-widest mb-3",
                  [
                    span(
                      [
                        .text("03"),
                      ],
                    ),
                    span(classes: "w-8 h-[1px] bg-secondary/40", []),
                    span(
                      [
                        .text(_headingLabel(heading?.eyebrow, 'Engineering Philosophy')),
                      ],
                    ),
                  ],
                ),
                h2(
                  classes: "font-headline-lg text-headline-lg text-on-surface tracking-tight",
                  [
                    .text(" ${heading?.title ?? "Good software isn't just code."} "),
                  ],
                ),
                p(
                  classes: "font-body-lg text-body-lg text-on-surface-variant mt-2",
                  [
                    .text(
                      ' ${heading?.description ?? 'Lines of code are a liability, not an asset. Value is measured by human simplicity and operational endurance.'} ',
                    ),
                  ],
                ),
              ],
            ),
            div(
              classes: "grid grid-cols-1 md:grid-cols-3 gap-8 sm:gap-10",
              [
                for (var index = 0; index < items.length; index++)
                  div(classes: 'space-y-4', [
                    span(
                      classes:
                          'font-label-mono text-headline-sm text-${index.isEven ? 'secondary' : 'primary'} font-semibold',
                      [.text(items[index].label ?? (index + 1).toString().padLeft(2, '0'))],
                    ),
                    h3(classes: 'font-headline-md text-headline-md text-on-surface', [
                      .text(' ${items[index].title} '),
                    ]),
                    p(
                      classes: 'font-body-md text-body-md text-on-surface-variant leading-relaxed',
                      [.text(' ${items[index].description ?? ''} ')],
                    ),
                  ]),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

const _fallbackPhilosophies = [
  HomeCard(
    title: 'It solves a real problem',
    description:
        "If it doesn't eliminate friction or unlock a genuine capability, no amount of engineering polish will save it. We question assumptions early so time isn't wasted building what nobody uses.",
    label: '01',
  ),
  HomeCard(
    title: 'It feels simple to use',
    description:
        'True sophistication is making complex distributed logic feel effortless, intuitive, and responsive to the user. Fast micro-interactions and sensible defaults beat confusing menus every time.',
    label: '02',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'It can grow',
    description:
        "Architected from day one so adding a mobile client, a new API endpoint, or doubling user volume doesn't require a complete rewrite. Modularity allows gradual evolution without friction.",
    label: '03',
    sortOrder: 2,
  ),
];

String _headingLabel(String? value, String fallback) {
  if (value == null || value.trim().isEmpty) return fallback;
  final parts = value.split('·');
  return (parts.length > 1 ? parts.last : value).trim();
}
