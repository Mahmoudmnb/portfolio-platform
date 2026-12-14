import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/service_card.dart';

class ServicesView extends StatelessComponent {
  final List<HomeCard>? cards;
  final HomeHeading? heading;

  const ServicesView({this.cards, this.heading});

  @override
  Component build(BuildContext context) {
    final items = _visibleOrFallback(cards, _fallbackCards);
    return section(
      id: 'services',
      classes: 'w-full bg-surface py-20 lg:py-28 relative',
      [
        div(classes: 'max-w-7xl mx-auto px-6 sm:px-8', [
          div(classes: 'max-w-3xl mb-16 space-y-4', [
            div(
              classes:
                  'inline-flex items-center gap-2 font-label-mono text-label-mono uppercase tracking-wider text-secondary',
              [
                span(classes: 'h-1.5 w-1.5 rounded-full bg-secondary', []),
                span([.text(heading?.eyebrow ?? 'WHAT WE DO')]),
              ],
            ),
            h2(
              classes:
                  'font-headline-lg text-headline-lg lg:text-[44px] lg:leading-[52px] text-on-surface font-semibold tracking-tight',
              [.text(' ${heading?.title ?? 'Everything You Need to Build Your Product.'} ')],
            ),
            p(
              classes: 'font-body-lg text-body-lg text-on-surface-variant leading-relaxed',
              [
                .text(
                  ' ${heading?.description ?? 'Brothers-Tech takes digital products from initial architecture and concept through robust engineering and global cloud deployment.'} ',
                ),
              ],
            ),
          ]),
          div(
            classes: 'grid grid-cols-1 md:grid-cols-2 gap-6',
            [
              for (var index = 0; index < items.length; index++)
                ServiceCard(
                  count: index + 1,
                  title: items[index].title,
                  description: items[index].description ?? '',
                  iconName: items[index].iconKey ?? 'code',
                  chips: index < _fallbackChips.length ? _fallbackChips[index] : const [],
                ),
            ],
          ),
        ]),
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
    title: 'Mobile App Development',
    description:
        'High-quality Android and iOS applications designed for rapid performance, native gesture fidelity, and faultless offline resilience.',
    iconKey: 'smartphone',
  ),
  HomeCard(
    title: 'Web Development',
    description:
        'Modern websites, dynamic web applications, dashboards, and enterprise platforms architected for ultra-low latency and search discovery.',
    iconKey: 'web',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Desktop Applications',
    description:
        'Reliable desktop software, administrative terminals, and offline-capable management systems built seamlessly around complex operations.',
    iconKey: 'desktop_windows',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'UI/UX Design',
    description:
        'Clean and intuitive digital interfaces engineered around real user psychology, rigorous accessibility specs, and brand identity standards.',
    iconKey: 'design_services',
    sortOrder: 3,
  ),
];

const _fallbackChips = [
  ['Android', 'iOS', 'Cross-platform'],
  ['Web Apps', 'Dashboards', 'Business Platforms'],
  ['Desktop', 'Management Systems', 'Business Software'],
  ['UI', 'UX', 'Product Design'],
];
