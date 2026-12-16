import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/home_page_data.dart';

class SpecializationBarView extends StatelessComponent {
  final List<HomeCard>? specializations;

  const SpecializationBarView({this.specializations});

  @override
  Component build(BuildContext context) {
    final items = specializations ?? _fallbackSpecializations;
    return section(
      classes: "relative w-full max-w-7xl mx-auto px-6 sm:px-8 py-10",
      [
        div(
          classes:
              "py-5 px-6 sm:px-10 rounded-xl bg-surface-container-lowest/80 backdrop-blur-md flex flex-wrap items-center justify-around gap-4 shadow-sm",
          [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) span(classes: 'text-outline-variant/60', [.text('•')]),
              span(
                classes: 'font-label-mono text-label-mono text-on-surface flex items-center gap-2 tracking-wider',
                [
                  span(
                    classes:
                        'w-1.5 h-1.5 rounded-full bg-${index == 1 ? 'primary' : 'secondary'} shadow-[0_0_6px_${index == 1 ? '#adc6ff' : '#4cd7f6'}]',
                    [],
                  ),
                  .text(' ${items[index].title} '),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

const _fallbackSpecializations = [
  HomeCard(title: 'Mobile'),
  HomeCard(title: 'Web', sortOrder: 1),
  HomeCard(title: 'Desktop', sortOrder: 2),
  HomeCard(title: 'UI/UX', sortOrder: 3),
];
