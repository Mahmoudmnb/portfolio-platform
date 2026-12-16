import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/delivery_card.dart';

class DeliveryView extends StatelessComponent {
  final List<HomeCard>? cards;
  final HomeHeading? heading;

  const DeliveryView({this.cards, this.heading});

  @override
  Component build(BuildContext context) {
    final visible =
        cards == null
              ? const <HomeCard>[]
              : cards!.where((card) => card.isVisible && card.title.trim().isNotEmpty).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final items = visible.isEmpty ? _fallbackCards : visible;

    return section(
      classes: 'w-full bg-surface-container-lowest border-y border-outline-variant/20 py-16 mb-20',
      [
        div(
          classes: 'max-w-7xl mx-auto px-6 sm:px-8',
          [
            div(
              classes: 'mb-10 flex flex-col sm:flex-row sm:items-end justify-between gap-4',
              [
                div([
                  span(
                    classes:
                        'font-label-mono text-label-mono-xs text-secondary uppercase tracking-widest font-semibold',
                    [.text(heading?.eyebrow?.trim().isNotEmpty == true ? heading!.eyebrow! : 'Engineered Precision')],
                  ),
                  h3(
                    classes: 'font-headline-md text-headline-md text-on-surface font-semibold mt-1',
                    [
                      .text(
                        heading?.title.trim().isNotEmpty == true ? heading!.title : ' Multi-Disciplinary Delivery ',
                      ),
                    ],
                  ),
                ]),
                p(
                  classes: 'font-body-sm text-body-sm text-on-surface-variant max-w-md',
                  [
                    .text(
                      heading?.description?.trim().isNotEmpty == true
                          ? heading!.description!
                          : ' Every platform engineered by Brothers-Tech is built with production-grade telemetry, strict code audits, and uncompromising uptime standards. ',
                    ),
                  ],
                ),
              ],
            ),
            div(
              classes: 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6',
              [
                for (var index = 0; index < items.length; index++)
                  DeliveryCard(
                    icon: _icon(items[index].iconKey),
                    title: items[index].title,
                    description: items[index].description?.trim().isNotEmpty == true
                        ? items[index].description!
                        : _fallbackCards[index < _fallbackCards.length ? index : 0].description ?? '',
                    colorTheme: index.isEven ? .secondary : .primary,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String _icon(String? value) {
    if (value == null) return 'verified';
    return _icons.contains(value) ? value : 'verified';
  }
}

const _icons = {
  'phone_android',
  'phone_iphone',
  'web',
  'desktop_windows',
  'dns',
  'architecture',
  'verified',
  'devices',
  'laptop_chromebook',
};

const _fallbackCards = [
  HomeCard(
    title: 'Mobile Apps',
    description: 'Native and cross-platform mobile apps for iOS and Android with 60fps gesture fidelity.',
    iconKey: 'phone_android',
  ),
  HomeCard(
    title: 'Web Platforms',
    description: 'Complex web applications, responsive SaaS portals, and high-performance digital platforms.',
    iconKey: 'web',
  ),
  HomeCard(
    title: 'Desktop Systems',
    description: 'Native macOS and Windows administrative tools, terminals, and offline-capable software.',
    iconKey: 'desktop_windows',
  ),
  HomeCard(
    title: 'Secure Data & Integrations',
    description:
        'Reliable data management, secure connections with business tools, and systems designed to grow with your product.',
    iconKey: 'dns',
  ),
];
