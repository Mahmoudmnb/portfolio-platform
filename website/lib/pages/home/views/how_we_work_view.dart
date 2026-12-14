import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/process_card.dart';

class HowWeWorkView extends StatelessComponent {
  final List<HomeCard>? cards;
  final HomeHeading? heading;

  const HowWeWorkView({this.cards, this.heading});

  @override
  Component build(BuildContext context) {
    final items = _visibleOrFallback(cards, _fallbackCards);
    return section(
      classes: "w-full bg-surface-container-low py-20 lg:py-28 relative border-y border-outline-variant/20",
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
                        .text(heading?.eyebrow ?? 'HOW WE WORK'),
                      ],
                    ),
                  ],
                ),
                h2(
                  classes:
                      "font-headline-lg text-headline-lg lg:text-[44px] lg:leading-[52px] text-on-surface font-semibold tracking-tight",
                  [
                    .text(' ${heading?.title ?? 'From Idea to Launch.'} '),
                  ],
                ),
                p(
                  classes: "font-body-lg text-body-lg text-on-surface-variant",
                  [
                    .text(
                      ' ${heading?.description ?? 'A disciplined five-stage development pipeline designed to eliminate rework, ensure transparent execution, and protect delivery milestones.'} ',
                    ),
                  ],
                ),
              ],
            ),
            div(
              classes: "relative grid grid-cols-1 md:grid-cols-5 gap-6",
              [
                div(
                  classes:
                      "hidden md:block absolute top-10 left-12 right-12 h-0.5 bg-gradient-to-r from-primary via-secondary to-primary-container z-0 opacity-40",
                  [],
                ),
                for (var index = 0; index < items.length; index++)
                  ProcessCard(
                    stepNumber: (index + 1).toString().padLeft(2, '0'),
                    category: items[index].label ?? 'STEP',
                    title: items[index].title,
                    description: items[index].description ?? '',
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
    title: 'Define & Align',
    label: 'DISCOVER',
    description: 'Understand the business, users, technical requirements, edge cases, and core conversion goals.',
  ),
  HomeCard(
    title: 'Plan & Prototype',
    label: 'DESIGN',
    description: 'Wireframe user flows, design interactive UI systems, and validate high-fidelity prototypes.',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Engineered Code',
    label: 'DEVELOP',
    description: 'Transform approved specifications into reliable software with clean architectures and CI/CD.',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'Rigorous QA',
    label: 'TEST',
    description: 'Verify automated test suites, end-to-end integration, performance under load, and system stability.',
    sortOrder: 3,
  ),
  HomeCard(
    title: 'Deploy & Scale',
    label: 'LAUNCH',
    description: 'Zero-downtime production deployment, store approval submission, telemetry setup, and iteration.',
    sortOrder: 4,
  ),
];
