import 'home_page_data.dart';
import 'site_settings.dart';

class ServicesPageData {
  final HomeHero intro;
  final List<HomeCard>? highlights;
  final List<HomeCard>? solutions;
  final List<HomeCard>? deliverySteps;
  final Map<String, HomeHeading> sectionHeadings;
  final HomeCta? cta;
  final HomeSeo seo;

  const ServicesPageData({
    required this.intro,
    required this.highlights,
    required this.solutions,
    required this.deliverySteps,
    required this.sectionHeadings,
    required this.cta,
    required this.seo,
  });

  factory ServicesPageData.fromJson(Map<String, dynamic> json) {
    final content = _requiredMap(json, 'content');
    return ServicesPageData(
      intro: HomeHero.fromJson(_requiredMap(content, 'intro')),
      highlights: _optionalCards(content, 'highlights'),
      solutions: _optionalCards(content, 'solutions'),
      deliverySteps: _optionalCards(content, 'delivery_steps'),
      sectionHeadings: _headings(content['section_headings']),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo: HomeSeo.fromJson(_requiredMap(json, 'seo')),
    );
  }
}

class PublicService {
  final String slug;
  final String title;
  final String description;
  final int sortOrder;
  final SiteMedia? cover;

  const PublicService({
    required this.slug,
    required this.title,
    required this.description,
    required this.sortOrder,
    required this.cover,
  });

  factory PublicService.fromJson(Map<String, dynamic> json) => PublicService(
    slug: _requiredString(json, 'slug'),
    title: _requiredString(json, 'title'),
    description: _requiredString(json, 'description'),
    sortOrder: json['sort_order'] is int ? json['sort_order'] as int : 0,
    cover: _optionalObject(json['cover'], SiteMedia.fromJson),
  );

  bool get isUsable => title.trim().isNotEmpty;
}

List<HomeCard> visibleCards(List<HomeCard>? cards) {
  if (cards == null) return const [];
  final result = cards.where((card) => card.isVisible).toList();
  result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return result;
}

List<HomeCard>? _optionalCards(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  final value = json[key];
  if (value is! List) throw FormatException('Invalid $key');
  return value.map((item) {
    if (item is! Map) throw FormatException('Invalid $key item');
    return HomeCard.fromJson(Map<String, dynamic>.from(item));
  }).toList();
}

Map<String, HomeHeading> _headings(Object? value) {
  if (value == null) return const {};
  if (value is! Map) throw const FormatException('Invalid section headings');
  return {
    for (final entry in value.entries)
      if (entry.key is String && entry.value is Map)
        entry.key as String: HomeHeading.fromJson(Map<String, dynamic>.from(entry.value as Map)),
  };
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map) throw FormatException('Invalid $key');
  return Map<String, dynamic>.from(value);
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Invalid $key');
  return value;
}

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid object');
  return parse(Map<String, dynamic>.from(value));
}
