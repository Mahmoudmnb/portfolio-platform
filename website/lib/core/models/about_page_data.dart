import 'home_page_data.dart';

class AboutPageData {
  final HomeHero intro;
  final List<HomeCard>? highlights;
  final List<HomeCard>? principles;
  final List<HomeCard>? journeyPhases;
  final List<HomeCard>? philosophyItems;
  final List<HomeCard>? specializations;
  final Map<String, HomeHeading> sectionHeadings;
  final HomeCta? cta;
  final HomeSeo seo;

  const AboutPageData({
    required this.intro,
    required this.highlights,
    required this.principles,
    required this.journeyPhases,
    required this.philosophyItems,
    required this.specializations,
    required this.sectionHeadings,
    required this.cta,
    required this.seo,
  });

  factory AboutPageData.fromJson(Map<String, dynamic> json) {
    final content = _requiredMap(json, 'content');
    return AboutPageData(
      intro: HomeHero.fromJson(_requiredMap(content, 'intro')),
      highlights: _optionalCards(content, 'highlights'),
      principles: _optionalCards(content, 'principles'),
      journeyPhases: _optionalCards(content, 'journey_phases'),
      philosophyItems: _optionalCards(content, 'philosophy_items'),
      specializations: _optionalCards(content, 'specializations'),
      sectionHeadings: _headings(content['section_headings']),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo: HomeSeo.fromJson(_requiredMap(json, 'seo')),
    );
  }

  List<HomeCard>? visible(List<HomeCard>? cards) {
    if (cards == null) return null;
    final result = cards.where((card) => card.isVisible).toList();
    result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return result;
  }
}

List<HomeCard>? _optionalCards(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  final value = json[key];
  if (value is! List) throw FormatException('Invalid $key');
  final cards = <HomeCard>[];
  for (final item in value) {
    if (item is! Map) continue;
    try {
      cards.add(HomeCard.fromJson(Map<String, dynamic>.from(item)));
    } on Object {
      continue;
    }
  }
  return cards;
}

Map<String, HomeHeading> _headings(Object? value) {
  if (value == null) return const {};
  if (value is! Map) throw const FormatException('Invalid section headings');
  final headings = <String, HomeHeading>{};
  for (final entry in value.entries) {
    if (entry.key is! String || entry.value is! Map) continue;
    try {
      headings[entry.key as String] = HomeHeading.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    } on Object {
      continue;
    }
  }
  return headings;
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map) throw FormatException('Invalid $key');
  return Map<String, dynamic>.from(value);
}

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid object');
  return parse(Map<String, dynamic>.from(value));
}
