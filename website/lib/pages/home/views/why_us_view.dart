import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/featured_card.dart';

class WhyUsView extends StatelessComponent {
  final List<HomeCard>? cards;
  final HomeHeading? heading;

  const WhyUsView({this.cards, this.heading});

  @override
  Component build(BuildContext context) {
    final items = _visibleOrFallback(cards, _fallbackCards);
    return section(
      classes: "w-full bg-surface py-20 lg:py-28 relative",
      [
        div(
          classes: "max-w-7xl mx-auto px-6 sm:px-8",
          [
            div(
              classes: "max-w-3xl mb-16 space-y-4",
              [
                div(
                  classes:
                      "inline-flex items-center gap-2 font-label-mono text-label-mono uppercase tracking-wider text-secondary",
                  [
                    span(classes: "h-1.5 w-1.5 rounded-full bg-secondary", []),
                    span(
                      [
                        .text(heading?.eyebrow ?? 'WHY BROTHERS-TECH'),
                      ],
                    ),
                  ],
                ),
                h2(
                  classes:
                      "font-headline-lg text-headline-lg lg:text-[44px] lg:leading-[52px] text-on-surface font-semibold tracking-tight",
                  [
                    .text(' ${heading?.title ?? 'More Than Code. We Build Products.'} '),
                  ],
                ),
                p(
                  classes: "font-body-lg text-body-lg text-on-surface-variant leading-relaxed",
                  [
                    .text(
                      ' ${heading?.description ?? 'We combine engineering rigour with genuine product strategy so your digital systems run flawlessly under pressure and drive bottom-line velocity.'} ',
                    ),
                  ],
                ),
              ],
            ),
            div(
              classes: "grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6",
              [
                for (var index = 0; index < items.length; index++)
                  FeaturedCard(
                    title: items[index].title,
                    description: items[index].description ?? '',
                    iconName: items[index].iconKey ?? 'verified_user',
                    colorTheme: index.isOdd ? .secondary : .primary,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  List<HomeCard> _visibleOrFallback(List<HomeCard>? value, List<HomeCard> fallback) {
    if (value == null || value.isEmpty) return fallback;
    final visible = value.where((item) => item.isVisible).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return visible;
  }
}

const _fallbackCards = [
  HomeCard(
    title: 'Built for Real-World Use',
    description:
        'Software designed around actual user behaviors, unforgiving real conditions, and measurable business requirements.',
    iconKey: 'verified_user',
  ),
  HomeCard(
    title: 'One Team, Multi-Platform',
    description: 'Mobile, web, and desktop products planned and delivered seamlessly by one coordinated team.',
    iconKey: 'hub',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Scalable Architecture',
    description:
        'Clean code modularity and database schemas engineered to scale from initial prototype to millions of monthly active users.',
    iconKey: 'layers',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'From Idea to Release',
    description:
        'Complete lifecycle ownership: product discovery, interface architecture, QA testing, deployment, and ongoing post-launch refinement.',
    iconKey: 'rocket_launch',
    sortOrder: 3,
  ),
];
