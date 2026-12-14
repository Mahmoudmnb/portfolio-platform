import 'site_settings.dart';

class HomeLink {
  final String label;
  final String url;

  const HomeLink({required this.label, required this.url});

  factory HomeLink.fromJson(Map<String, dynamic> json) => HomeLink(
    label: json['label'] is String ? json['label'] as String : '',
    url: json['url'] is String ? json['url'] as String : '',
  );
}

class HomeHero {
  final String title;
  final String? eyebrow;
  final String? highlightedText;
  final String? description;
  final HomeLink? primaryCta;
  final HomeLink? secondaryCta;

  const HomeHero({
    required this.title,
    this.eyebrow,
    this.highlightedText,
    this.description,
    this.primaryCta,
    this.secondaryCta,
  });

  factory HomeHero.fromJson(Map<String, dynamic> json) => HomeHero(
    title: _requiredString(json, 'title'),
    eyebrow: _stringOrNull(json['eyebrow']),
    highlightedText: _stringOrNull(json['highlighted_text']),
    description: _stringOrNull(json['description']),
    primaryCta: _optionalObject(json['primary_cta'], HomeLink.fromJson),
    secondaryCta: _optionalObject(json['secondary_cta'], HomeLink.fromJson),
  );
}

class HomeCard {
  final String title;
  final String? description;
  final String? iconKey;
  final String? label;
  final String? value;
  final String? period;
  final String? url;
  final int sortOrder;
  final bool isVisible;

  const HomeCard({
    required this.title,
    this.description,
    this.iconKey,
    this.label,
    this.value,
    this.period,
    this.url,
    this.sortOrder = 0,
    this.isVisible = true,
  });

  factory HomeCard.fromJson(Map<String, dynamic> json) => HomeCard(
    title: _requiredString(json, 'title'),
    description: _stringOrNull(json['description']),
    iconKey: _stringOrNull(json['icon_key']),
    label: _stringOrNull(json['label']),
    value: _stringOrNull(json['value']),
    period: _stringOrNull(json['period']),
    url: _stringOrNull(json['url']),
    sortOrder: json['sort_order'] is int ? json['sort_order'] as int : 0,
    isVisible: json['is_visible'] is bool ? json['is_visible'] as bool : true,
  );
}

class HomeHeading {
  final String title;
  final String? eyebrow;
  final String? description;

  const HomeHeading({required this.title, this.eyebrow, this.description});

  factory HomeHeading.fromJson(Map<String, dynamic> json) => HomeHeading(
    title: _requiredString(json, 'title'),
    eyebrow: _stringOrNull(json['eyebrow']),
    description: _stringOrNull(json['description']),
  );
}

class HomeCta {
  final String title;
  final String buttonLabel;
  final String buttonUrl;
  final String? eyebrow;
  final String? description;

  const HomeCta({
    required this.title,
    required this.buttonLabel,
    required this.buttonUrl,
    this.eyebrow,
    this.description,
  });

  factory HomeCta.fromJson(Map<String, dynamic> json) => HomeCta(
    title: _requiredString(json, 'title'),
    buttonLabel: _requiredString(json, 'button_label'),
    buttonUrl: _requiredString(json, 'button_url'),
    eyebrow: _stringOrNull(json['eyebrow']),
    description: _stringOrNull(json['description']),
  );
}

class HomeProjectLink {
  final String label;
  final String url;
  final String? platform;

  const HomeProjectLink({required this.label, required this.url, this.platform});

  factory HomeProjectLink.fromJson(Map<String, dynamic> json) => HomeProjectLink(
    label: json['label'] is String ? json['label'] as String : '',
    url: json['url'] is String ? json['url'] as String : '',
    platform: _stringOrNull(json['platform']),
  );
}

class HomeProject {
  final String slug;
  final String title;
  final String summary;
  final SiteMedia? cover;
  final String? category;
  final List<String> technologies;
  final List<String> platforms;
  final List<HomeProjectLink> links;
  final String? externalUrl;
  final String? demoUrl;

  const HomeProject({
    required this.slug,
    required this.title,
    required this.summary,
    required this.cover,
    required this.category,
    required this.technologies,
    required this.platforms,
    required this.links,
    required this.externalUrl,
    required this.demoUrl,
  });

  factory HomeProject.fromJson(Map<String, dynamic> json) => HomeProject(
    slug: _requiredString(json, 'slug'),
    title: _requiredString(json, 'title'),
    summary: _requiredString(json, 'summary'),
    cover: _optionalObject(json['cover'], SiteMedia.fromJson),
    category: json['category'] is Map ? _stringOrNull((json['category'] as Map)['name']) : null,
    technologies: _names(json['technologies']),
    platforms: _strings(json['platforms']),
    links: _objects(json['store_links'], HomeProjectLink.fromJson),
    externalUrl: _stringOrNull(json['external_url']),
    demoUrl: _stringOrNull(json['demo_url']),
  );
}

class HomeSeo {
  final String title;
  final String description;
  final String? canonicalUrl;
  final String? ogTitle;
  final String? ogDescription;
  final String? twitterTitle;
  final String? twitterDescription;
  final bool robotsIndex;
  final bool robotsFollow;
  final SiteMedia? ogImage;

  const HomeSeo({
    required this.title,
    required this.description,
    required this.canonicalUrl,
    required this.ogTitle,
    required this.ogDescription,
    required this.twitterTitle,
    required this.twitterDescription,
    required this.robotsIndex,
    required this.robotsFollow,
    required this.ogImage,
  });

  factory HomeSeo.fromJson(Map<String, dynamic> json) => HomeSeo(
    title: _requiredString(json, 'title'),
    description: _requiredString(json, 'meta_description'),
    canonicalUrl: _stringOrNull(json['canonical_url']),
    ogTitle: _stringOrNull(json['og_title']),
    ogDescription: _stringOrNull(json['og_description']),
    twitterTitle: _stringOrNull(json['twitter_title']),
    twitterDescription: _stringOrNull(json['twitter_description']),
    robotsIndex: json['robots_index'] is bool ? json['robots_index'] as bool : true,
    robotsFollow: json['robots_follow'] is bool ? json['robots_follow'] as bool : true,
    ogImage: _optionalObject(json['og_image'], SiteMedia.fromJson),
  );
}

class HomePageData {
  final HomeHero hero;
  final List<HomeCard>? highlights;
  final List<HomeCard>? metrics;
  final List<HomeCard>? serviceCards;
  final List<HomeCard>? valuePropositions;
  final List<HomeCard>? processSteps;
  final Map<String, HomeHeading> sectionHeadings;
  final HomeCta? cta;
  final HomeSeo seo;
  final List<HomeProject> featuredProjects;

  const HomePageData({
    required this.hero,
    required this.highlights,
    required this.metrics,
    required this.serviceCards,
    required this.valuePropositions,
    required this.processSteps,
    required this.sectionHeadings,
    required this.cta,
    required this.seo,
    required this.featuredProjects,
  });

  factory HomePageData.fromJson(Map<String, dynamic> json) {
    final content = _requiredMap(json, 'content');
    return HomePageData(
      hero: HomeHero.fromJson(_requiredMap(content, 'hero')),
      highlights: _optionalCards(content, 'highlights'),
      metrics: _optionalCards(content, 'metrics'),
      serviceCards: _optionalCards(content, 'service_cards'),
      valuePropositions: _optionalCards(content, 'value_propositions'),
      processSteps: _optionalCards(content, 'process_steps'),
      sectionHeadings: _headings(content['section_headings']),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo: HomeSeo.fromJson(_requiredMap(json, 'seo')),
      featuredProjects: _objects(json['featured_projects'], HomeProject.fromJson),
    );
  }

  List<HomeCard> visible(List<HomeCard>? cards) {
    if (cards == null) return const [];
    final result = cards.where((card) => card.isVisible).toList();
    result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return result;
  }
}

List<HomeCard>? _optionalCards(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  return _objects(json[key], HomeCard.fromJson);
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

List<String> _names(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => item['name'])
      .whereType<String>()
      .where((name) => name.isNotEmpty)
      .toList();
}

List<String> _strings(Object? value) => value is List ? value.whereType<String>().toList() : const [];

List<T> _objects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return const [];
  if (value is! List) throw const FormatException('Invalid list');
  return value.map((item) {
    if (item is! Map) throw const FormatException('Invalid list item');
    return parse(Map<String, dynamic>.from(item));
  }).toList();
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map) throw FormatException('Invalid $key');
  return Map<String, dynamic>.from(value);
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) throw FormatException('Invalid $key');
  return value;
}

String? _stringOrNull(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid object');
  return parse(Map<String, dynamic>.from(value));
}
