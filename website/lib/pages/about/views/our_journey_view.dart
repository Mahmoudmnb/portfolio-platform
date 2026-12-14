import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/phase_card.dart';

class OurJourneyView extends StatelessComponent {
  final List<HomeCard>? phases;
  final HomeHeading? heading;

  const OurJourneyView({this.phases, this.heading});

  @override
  Component build(BuildContext context) {
    final items = phases ?? _fallbackPhases;
    return section(
      classes: "relative w-full max-w-7xl mx-auto px-6 sm:px-8 py-16 sm:py-24",
      [
        div(
          classes: "max-w-3xl mb-14 sm:mb-16",
          [
            div(
              classes:
                  "flex items-center gap-2 font-label-mono text-label-mono text-secondary uppercase tracking-widest mb-3",
              [
                span(
                  [
                    .text("02"),
                  ],
                ),
                span(classes: "w-8 h-[1px] bg-secondary/40", []),
                span(
                  [
                    .text(_headingLabel(heading?.eyebrow, 'Our Journey')),
                  ],
                ),
              ],
            ),
            h2(
              classes: "font-headline-lg text-headline-lg text-on-surface tracking-tight",
              [
                .text(' ${heading?.title ?? 'Built through real projects.'} '),
              ],
            ),
            p(
              classes: "font-body-lg text-body-lg text-on-surface-variant mt-3",
              [
                .text(
                  ' ${heading?.description ?? 'Capability is forged through shipping real software under tight constraints, not memorizing abstract buzzwords.'} ',
                ),
              ],
            ),
          ],
        ),
        div(
          classes: "relative grid grid-cols-1 md:grid-cols-4 gap-6",
          [
            for (var index = 0; index < items.length; index++)
              PhaseCard(
                phaseNumber: items[index].label ?? 'PHASE ${(index + 1).toString().padLeft(2, '0')}',
                title: items[index].title,
                description: items[index].description ?? '',
                footerIcon: items[index].iconKey ?? 'code',
                footerText: items[index].value ?? '',
                colorTheme: index.isEven ? .secondary : .primary,
                glowShadowClass: index.isEven ? 'shadow-[0_0_8px_#4cd7f6]' : 'shadow-[0_0_8px_#adc6ff]',
              ),
          ],
        ),
      ],
    );
  }
}

const _fallbackPhases = [
  HomeCard(
    title: 'Learn',
    description:
        'Deeply immersing in domain constraints, user behavior, and technology primitives before proposing any architectural pattern.',
    iconKey: 'search',
    label: 'PHASE 01',
    value: 'Discovery & Scoping',
  ),
  HomeCard(
    title: 'Build',
    description:
        'Translating architecture into clean, testable software across mobile, web, and desktop with zero intermediate handoffs.',
    iconKey: 'code',
    label: 'PHASE 02',
    value: 'Disciplined Coding',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Ship',
    description:
        'Deploying production releases with disciplined QA, smooth automated CI/CD, and stringent App Store or cloud compliance.',
    iconKey: 'rocket_launch',
    label: 'PHASE 03',
    value: 'Automated Releases',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'Improve',
    description:
        'Listening to real user feedback, monitoring edge cases, profiling bottlenecks, and refining performance continuously.',
    iconKey: 'refresh',
    label: 'PHASE 04',
    value: 'Telemetry & Polish',
    sortOrder: 3,
  ),
];

String _headingLabel(String? value, String fallback) {
  if (value == null || value.trim().isEmpty) return fallback;
  final parts = value.split('·');
  return (parts.length > 1 ? parts.last : value).trim();
}
