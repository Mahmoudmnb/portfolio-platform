import 'home_page_data.dart';
import 'site_settings.dart';

class ProjectsPageData {
  final HomeHero intro;
  final List<HomeCard>? highlights;
  final List<HomeCard>? deliverySteps;
  final Map<String, HomeHeading> sectionHeadings;
  final HomeCta? cta;
  final HomeSeo seo;
  final List<ProjectSummary> featuredProjects;

  const ProjectsPageData({
    required this.intro,
    required this.highlights,
    required this.deliverySteps,
    required this.sectionHeadings,
    required this.cta,
    required this.seo,
    required this.featuredProjects,
  });

  factory ProjectsPageData.fromJson(Map<String, dynamic> json) {
    final content = json['content'] is Map
        ? Map<String, dynamic>.from(json['content'] as Map)
        : const <String, dynamic>{};

    final introValue = content['intro'];
    final intro = introValue is Map ? _tryParse(() => HomeHero.fromJson(Map<String, dynamic>.from(introValue))) : null;

    final seoValue = json['seo'];
    final seo = seoValue is Map ? _tryParse(() => HomeSeo.fromJson(Map<String, dynamic>.from(seoValue))) : null;

    return ProjectsPageData(
      intro: intro ?? const HomeHero(title: ''),
      highlights: _optionalCards(content, 'highlights'),
      deliverySteps: _optionalCards(content, 'delivery_steps'),
      sectionHeadings: _headings(content['section_headings']),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo:
          seo ??
          const HomeSeo(
            title: '',
            description: '',
            canonicalUrl: null,
            ogTitle: null,
            ogDescription: null,
            twitterTitle: null,
            twitterDescription: null,
            robotsIndex: true,
            robotsFollow: true,
            ogImage: null,
          ),
      featuredProjects: _objects(
        json['featured_projects'],
        ProjectSummary.fromJson,
      ).where((project) => project.isUsable).toList(),
    );
  }

  List<HomeCard> visibleHighlights() => visibleCards(highlights);

  List<HomeCard> visibleDeliverySteps() => visibleCards(deliverySteps);
}

class ProjectStoreLink {
  final String platform;
  final String label;
  final String url;

  const ProjectStoreLink({required this.platform, required this.label, required this.url});

  factory ProjectStoreLink.fromJson(Map<String, dynamic> json) => ProjectStoreLink(
    platform: json['platform'] is String ? json['platform'] as String : '',
    label: json['label'] is String ? json['label'] as String : '',
    url: json['url'] is String ? json['url'] as String : '',
  );
}

class ProjectSummary {
  final int? id;
  final String slug;
  final String title;
  final String summary;
  final bool featured;
  final int sortOrder;
  final SiteMedia? cover;
  final String? categoryName;
  final String? categorySlug;
  final String? projectType;
  final List<String> platforms;
  final List<String> technologies;
  final List<ProjectStoreLink> storeLinks;

  const ProjectSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.featured,
    required this.sortOrder,
    required this.cover,
    required this.categoryName,
    required this.categorySlug,
    required this.projectType,
    required this.platforms,
    required this.technologies,
    required this.storeLinks,
  });

  factory ProjectSummary.fromJson(Map<String, dynamic> json) {
    final category = json['category'] is Map ? Map<String, dynamic>.from(json['category'] as Map) : null;
    return ProjectSummary(
      id: json['id'] is int ? json['id'] as int : null,
      slug: _stringOrEmpty(json['slug']),
      title: _stringOrEmpty(json['title']),
      summary: _stringOrEmpty(json['summary']).isNotEmpty
          ? _stringOrEmpty(json['summary'])
          : _stringOrEmpty(json['description']),
      featured: json['featured'] is bool ? json['featured'] as bool : false,
      sortOrder: json['sort_order'] is int ? json['sort_order'] as int : 0,
      cover: _optionalObject(json['cover'], SiteMedia.fromJson),
      categoryName: _stringOrNull(category?['name']),
      categorySlug: _stringOrNull(category?['slug']),
      projectType: _stringOrNull(json['project_type']),
      platforms: _strings(json['platforms']),
      technologies: _names(json['technologies']),
      storeLinks: _objects(
        json['store_links'],
        ProjectStoreLink.fromJson,
      ).where((link) => link.url.trim().isNotEmpty && link.platform.trim().isNotEmpty).toList(),
    );
  }

  bool get isUsable => title.trim().isNotEmpty && cover?.url?.trim().isNotEmpty == true;

  String? storeUrl(String platform) {
    final wanted = platform.toLowerCase();
    for (final link in storeLinks) {
      if (link.platform.toLowerCase() == wanted && link.url.trim().isNotEmpty) return link.url;
    }
    return null;
  }

  String get platformLabel {
    if (platforms.isEmpty) {
      final type = projectType?.replaceAll('_', ' ');
      return type == null || type.trim().isEmpty ? 'Multi-Platform' : _titleCase(type);
    }
    return platforms.map(_platformName).join(' • ');
  }

  String get dataCategories {
    final values = <String>{
      if (projectType != null) projectType!.toLowerCase().replaceAll(' ', '_'),
      ...platforms.map((value) => value.toLowerCase().replaceAll(' ', '_')),
      if (categorySlug != null) categorySlug!.toLowerCase(),
    };
    return values.where((value) => value.trim().isNotEmpty).join(' ');
  }
}

String _platformName(String value) => switch (value.toLowerCase()) {
  'ios' => 'iOS',
  'android' => 'Android',
  'macos' => 'macOS',
  'windows' => 'Windows',
  'linux' => 'Linux',
  'web' => 'Web',
  _ => _titleCase(value.replaceAll('_', ' ')),
};

String _titleCase(String value) => value
    .split(' ')
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join(' ');

List<HomeCard>? _optionalCards(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  if (json[key] is! List) return const [];
  final result = <HomeCard>[];
  for (final item in json[key] as List) {
    if (item is! Map) continue;
    try {
      final card = HomeCard.fromJson(Map<String, dynamic>.from(item));
      if (card.title.trim().isNotEmpty) result.add(card);
    } on Object {
      continue;
    }
  }
  return result;
}

List<HomeCard> visibleCards(List<HomeCard>? cards) {
  if (cards == null) return const [];
  final result = cards.where((card) => card.isVisible && card.title.trim().isNotEmpty).toList();
  result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return result;
}

Map<String, HomeHeading> _headings(Object? value) {
  if (value == null) return const {};
  if (value is! Map) return const {};
  final result = <String, HomeHeading>{};
  for (final entry in value.entries) {
    if (entry.key is! String || entry.value is! Map) continue;
    try {
      result[entry.key as String] = HomeHeading.fromJson(Map<String, dynamic>.from(entry.value as Map));
    } on Object {
      continue;
    }
  }
  return result;
}

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) return null;
  try {
    return parse(Map<String, dynamic>.from(value));
  } on Object {
    return null;
  }
}

List<T> _objects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  final result = <T>[];
  for (final item in value) {
    if (item is! Map) continue;
    try {
      result.add(parse(Map<String, dynamic>.from(item)));
    } on Object {
      continue;
    }
  }
  return result;
}

List<String> _strings(Object? value) =>
    value is List ? value.whereType<String>().where((item) => item.trim().isNotEmpty).toList() : const [];

List<String> _names(Object? value) => value is List
    ? value
          .whereType<Map>()
          .map((item) => item['name'])
          .whereType<String>()
          .where((item) => item.trim().isNotEmpty)
          .toList()
    : const [];

String _stringOrEmpty(Object? value) => value is String ? value : '';

String? _stringOrNull(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

T? _tryParse<T>(T Function() parse) {
  try {
    return parse();
  } on Object {
    return null;
  }
}
