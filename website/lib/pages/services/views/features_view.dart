import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../core/models/services_page_data.dart';
import '../../../core/models/site_settings.dart';
import '../components/feature_card.dart';

class FeaturesView extends StatelessComponent {
  final List<PublicService>? services;

  const FeaturesView({this.services, super.key});

  @override
  Component build(BuildContext context) {
    final items = services == null || services!.isEmpty ? _fallbackServices : services!;
    return section(classes: 'w-full px-6 lg:px-12 py-12 flex flex-col gap-24 lg:gap-32 max-w-7xl mx-auto', [
      for (var index = 0; index < items.length; index++) _card(items[index], index),
    ]);
  }

  Component _card(PublicService service, int index) {
    final fallback = _fallbackServices[index < _fallbackServices.length ? index : 0];
    final title = service.title.trim().isEmpty ? fallback.title : service.title;
    final description = service.description.trim().isEmpty ? fallback.description : service.description;
    final coverUrl = service.cover?.url;
    return FeatureCard(
      tag: '${(index + 1).toString().padLeft(2, '0')} • $title',
      title: title,
      description: description,
      imageSrc: coverUrl == null || coverUrl.trim().isEmpty ? fallback.cover!.url! : coverUrl,
      imageAlt: service.cover?.alt ?? title,
      reversed: index.isOdd,
    );
  }
}

const _fallbackServices = [
  PublicService(
    slug: 'mobile-applications',
    title: 'Mobile Applications',
    description:
        'Reliable Android and iOS applications designed around your users and business goals. We handle the full journey from planning and design to store release and ongoing improvements.',
    sortOrder: 0,
    cover: SiteMedia(url: 'assets/images/all_products.png', alt: 'Brothers-Tech mobile application portfolio'),
  ),
  PublicService(
    slug: 'web-platforms',
    title: 'Web Platforms, Applications & High-Density Dashboards',
    description:
        'Professional websites, customer portals, booking systems, dashboards, and business tools designed to be fast, accessible, easy to use, and ready to grow with your business.',
    sortOrder: 1,
    cover: SiteMedia(url: 'assets/images/drisavo/drisavo-website.png', alt: 'Drisavo web booking platform'),
  ),
  PublicService(
    slug: 'desktop-applications',
    title: 'Desktop Software & Operations Workstations',
    description:
        'Reliable desktop software designed to simplify daily operations, organize complex workflows, manage important data, and help teams work efficiently—even when an internet connection is unavailable.',
    sortOrder: 2,
    cover: SiteMedia(url: 'assets/images/desktop-apps.png', alt: 'Brothers-Tech desktop software portfolio'),
  ),
];
