import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../../../core/models/services_page_data.dart';
import '../components/step_card.dart';

class HowWeBuildView extends StatelessComponent {
  final List<HomeCard>? steps;
  final HomeHeading? heading;

  const HowWeBuildView({this.steps, this.heading});

  @override
  Component build(BuildContext context) {
    final items = steps == null || steps!.isEmpty ? _fallbackSteps : visibleCards(steps);
    return section(
      classes: "w-full px-6 lg:px-12 py-20 max-w-7xl mx-auto",
      [
        div(
          classes: "flex flex-col md:flex-row md:items-end justify-between mb-16 gap-6",
          [
            div(
              [
                div(
                  classes:
                      "inline-flex items-center px-3 py-1 rounded-md bg-surface-container-high text-secondary font-label-mono-xs text-label-mono-xs uppercase tracking-wider mb-space-sm",
                  [
                    .text(' ${heading?.eyebrow ?? 'Engineering Delivery Framework'} '),
                  ],
                ),
                h2(
                  classes: "font-headline-lg text-headline-lg text-on-surface tracking-tight",
                  [
                    .text(' ${heading?.title ?? 'How We Build.'} '),
                  ],
                ),
              ],
            ),
            p(
              classes: "font-body-lg text-body-lg text-on-surface-variant max-w-md",
              [
                .text(
                  ' ${heading?.description ?? 'A disciplined, transparent delivery framework from initial whiteboard to continuous production support.'} ',
                ),
              ],
            ),
          ],
        ),
        div(
          classes: "grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6",
          [
            for (var index = 0; index < items.length; index++)
              StepCard(
                stepTag:
                    items[index].label ??
                    _fallback(index)?.label ??
                    '${(index + 1).toString().padLeft(2, '0')} // STEP',
                iconName: _icon(items[index].iconKey ?? _fallback(index)?.iconKey),
                title: items[index].title,
                description: items[index].description ?? _fallback(index)?.description ?? '',
                deliverable: items[index].value ?? _fallback(index)?.value ?? '',
              ),
          ],
        ),
      ],
    );
  }

  String _icon(String? value) => _icons.contains(value) ? value! : 'architecture';

  HomeCard? _fallback(int index) => index < _fallbackSteps.length ? _fallbackSteps[index] : null;
}

const _icons = {
  'architecture',
  'palette',
  'terminal',
  'checklist',
  'rocket_launch',
  'health_and_safety',
  'code',
  'design_services',
  'deployed_code',
  'support_agent',
};

const _fallbackSteps = [
  HomeCard(
    title: 'Plan',
    description:
        'Requirements discovery, technical architecture blueprint, database schema planning, API specs, and a milestone-driven roadmap.',
    iconKey: 'architecture',
    label: '01 // DISCOVERY',
    value: 'Technical RFC & Spec',
  ),
  HomeCard(
    title: 'Design',
    description:
        'User journey mapping, wireframing, high-fidelity UI design, tokenized design systems, and interactive clickable prototypes in Figma.',
    iconKey: 'palette',
    label: '02 // PROTOTYPING',
    value: 'Design Tokens & Prototypes',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Develop',
    description:
        'Full-stack engineering, strict static typing, clean modular architectural patterns, local unit tests, and continuous pull-request reviews.',
    iconKey: 'terminal',
    label: '03 // EXECUTION',
    value: 'Staging Deployment Builds',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'Test',
    description:
        'Automated regression suites, cross-browser/device testing, penetration audits, load testing, and edge case resilience verification.',
    iconKey: 'checklist',
    label: '04 // VERIFICATION',
    value: 'QA & Security Audit Report',
    sortOrder: 3,
  ),
  HomeCard(
    title: 'Deploy',
    description:
        'Automated CI/CD orchestration, zero-downtime containerized infrastructure, DNS provisioning, and App Store / Google Play submissions.',
    iconKey: 'rocket_launch',
    label: '05 // ROLLOUT',
    value: 'Production Release Verified',
    sortOrder: 4,
  ),
  HomeCard(
    title: 'Support',
    description:
        'Continuous real-time telemetry monitoring, error tracking, infrastructure maintenance, security patching, and ongoing feature iteration.',
    iconKey: 'health_and_safety',
    label: '06 // MAINTENANCE',
    value: '24/7 SLA & Telemetry Logs',
    sortOrder: 5,
  ),
];
