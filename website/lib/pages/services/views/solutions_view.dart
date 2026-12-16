import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../../../core/models/services_page_data.dart';
import '../components/solution_card.dart';

class SolutionsView extends StatelessComponent {
  final List<HomeCard>? solutions;
  final HomeHeading? heading;

  const SolutionsView({this.solutions, this.heading});

  @override
  Component build(BuildContext context) {
    final items = solutions == null || solutions!.isEmpty ? _fallbackSolutions : visibleCards(solutions);
    return section(
      classes: 'w-full px-6 lg:px-12 py-20 bg-surface-container-lowest',
      [
        div(classes: 'max-w-7xl mx-auto flex flex-col items-center', [
          div(classes: 'text-center max-w-3xl mb-16', [
            div(
              classes:
                  'inline-flex items-center px-3.5 py-1 rounded-full bg-surface-container text-secondary font-label-mono-xs text-label-mono-xs uppercase tracking-widest font-semibold mb-space-sm',
              [.text(' ${heading?.eyebrow ?? 'Product Taxonomy'} ')],
            ),
            h2(
              classes: 'font-headline-lg text-headline-lg text-on-surface tracking-tight leading-tight mb-space-sm',
              [.text(' ${heading?.title ?? 'Software Solutions Tailored to Your Industry.'} ')],
            ),
            p(classes: 'font-body-lg text-body-lg text-on-surface-variant leading-relaxed', [
              .text(
                ' ${heading?.description ?? 'From complex enterprise workflow tools to customer-facing platforms, we engineer purpose-built systems.'} ',
              ),
            ]),
          ]),
          div(
            classes: 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6 w-full',
            [
              for (var index = 0; index < items.length; index++)
                SolutionCard(
                  iconName: _icon(items[index].iconKey ?? _fallback(index)?.iconKey),
                  title: items[index].title,
                  description: items[index].description ?? _fallback(index)?.description ?? '',
                  footerText: items[index].label ?? _fallback(index)?.label ?? '',
                  customClasses: index == 6 ? 'md:col-span-2 xl:col-span-2' : null,
                  iconBgClass: index == 6 ? 'bg-secondary/10' : null,
                ),
            ],
          ),
        ]),
      ],
    );
  }

  String _icon(String? value) => _icons.contains(value) ? value! : 'extension';

  HomeCard? _fallback(int index) => index < _fallbackSolutions.length ? _fallbackSolutions[index] : null;
}

const _icons = {
  'corporate_fare',
  'school',
  'inventory_2',
  'shopping_cart',
  'monitoring',
  'admin_panel_settings',
  'extension',
  'business_center',
  'dashboard',
  'storefront',
};

const _fallbackSolutions = [
  HomeCard(
    title: 'Business Applications',
    description:
        'Internal operations tools, automated resource planning, and custom ERP systems engineered for high-concurrency business data.',
    iconKey: 'corporate_fare',
    label: 'Enterprise Ops • ERP',
  ),
  HomeCard(
    title: 'Educational Platforms',
    description:
        'Interactive Learning Management Systems (LMS), real-time virtual classroom software, student portals, and grading pipelines.',
    iconKey: 'school',
    label: 'LMS • Interactive Portals',
    sortOrder: 1,
  ),
  HomeCard(
    title: 'Management Systems',
    description:
        'High-accuracy inventory tracking, fleet dispatch management, supply-chain dashboards, and real-time asset control centers.',
    iconKey: 'inventory_2',
    label: 'Fleet • Logistics • Supply',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'E-commerce Solutions',
    description:
        'High-conversion checkout flows, custom multi-vendor marketplaces, dynamic catalog indexing, and low-latency inventory syncing.',
    iconKey: 'shopping_cart',
    label: 'Marketplaces • Checkout',
    sortOrder: 3,
  ),
  HomeCard(
    title: 'Dashboards & Analytics',
    description:
        'High-density telemetry dashboards, real-time streaming data visualizers, executive KPI portals, and custom report builders.',
    iconKey: 'monitoring',
    label: 'Telemetry • Real-Time KPIs',
    sortOrder: 4,
  ),
  HomeCard(
    title: 'Admin Panels',
    description:
        'Granular role-based access control portals, immutable audit logging, team administration consoles, and support tooling.',
    iconKey: 'admin_panel_settings',
    label: 'RBAC • Audit Logs • Tools',
    sortOrder: 5,
  ),
  HomeCard(
    title: 'Custom Software & Bespoke Engines',
    description:
        'Specialized proprietary algorithms, offline native automation workstations, local hardware-interfacing software, and mission-critical enterprise utilities built strictly to your specifications.',
    iconKey: 'extension',
    label: 'Hardware Interfacing • Bespoke Engineering • Custom Protocols',
    sortOrder: 6,
  ),
];
