import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';
import '../components/feature_matric_card.dart';

class FeatureMetricsBar extends StatelessComponent {
  final List<HomeCard>? metrics;

  const FeatureMetricsBar({this.metrics});

  @override
  Component build(BuildContext context) {
    final cards = _visibleOrFallback(metrics, _fallbackMetrics);
    return section(
      classes: "w-full bg-surface-container-lowest border-y border-outline-variant/20 py-8",
      [
        div(
          classes: "max-w-7xl mx-auto px-6 sm:px-8",
          [
            div(
              classes:
                  "grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-8 divide-y sm:divide-y-0 sm:divide-x divide-outline-variant/20",
              [
                for (var index = 0; index < cards.length; index++)
                  FeatureMetricCard(
                    iconName: cards[index].iconKey ?? 'deployed_code',
                    title: cards[index].title,
                    description: cards[index].value ?? cards[index].description ?? '',
                    colorTheme: index.isOdd ? .secondary : .primary,
                    descriptionClasses: cards[index].value == null
                        ? null
                        : 'font-body-sm text-body-sm text-on-surface-variant font-label-mono text-secondary',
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

const _fallbackMetrics = [
  HomeCard(
    title: 'Real-World Products',
    description: 'Software built for actual users, stress-tested workflows, and commercial viability.',
    iconKey: 'deployed_code',
  ),
  HomeCard(title: 'Multi-Platform', value: 'Android • iOS • Web • Desktop', iconKey: 'devices', sortOrder: 1),
  HomeCard(
    title: 'End-to-End Dev',
    description: 'From architectural whiteboard to production deployment and lifecycle support.',
    iconKey: 'account_tree',
    sortOrder: 2,
  ),
  HomeCard(
    title: 'Modern Tech Stack',
    description: 'Scalable, maintainable, cloud-native architecture without vendor bloat.',
    iconKey: 'bolt',
    sortOrder: 3,
  ),
];
