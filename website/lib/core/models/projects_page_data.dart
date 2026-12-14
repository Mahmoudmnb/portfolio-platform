import 'home_page_data.dart';
import 'services_page_data.dart';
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
    final content = _requiredMap(json, 'content');
    return ProjectsPageData(
      intro: HomeHero.fromJson(_requiredMap(content, 'intro')),
      highlights: _optionalCards(content, 'highlights'),
      deliverySteps: _optionalCards(content, 'delivery_steps'),
      sectionHeadings: _headings(content['section_headings']),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo: HomeSeo.fromJson(_requiredMap(json, 'seo')),
      featuredProjects: _objects(json['featured_projects'], ProjectSummary.fromJson),
    );
  }
}

class ProjectStoreLink {
  final String platform;
  final String label;
  final String url;

  const ProjectStoreLink({required this.platform, required this.label, required this.url});

  factory ProjectStoreLink.fromJson(Map<String, dynamic> json) => ProjectStoreLink(
    platform: _requiredString(json, 'platform'),
    label: _requiredString(json, 'label'),
    url: _requiredString(json, 'url'),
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
      slug: _requiredString(json, 'slug'),
      title: _requiredString(json, 'title'),
      summary: _requiredString(json, 'summary'),
      featured: json['featured'] is bool ? json['featured'] as bool : false,
      sortOrder: json['sort_order'] is int ? json['sort_order'] as int : 0,
      cover: _optionalObject(json['cover'], SiteMedia.fromJson),
      categoryName: _stringOrNull(category?['name']),
      categorySlug: _stringOrNull(category?['slug']),
      projectType: _stringOrNull(json['project_type']),
      platforms: _strings(json['platforms']),
      technologies: _names(json['technologies']),
      storeLinks: _objects(json['store_links'], ProjectStoreLink.fromJson),
    );
  }

  bool get isUsable => title.trim().isNotEmpty && cover?.url?.trim().isNotEmpty == true;

  String? storeUrl(String platform) {
    for (final link in storeLinks) {
      if (link.platform.toLowerCase() == platform) return link.url;
    }
    return null;
  }

  String get platformLabel {
    if (platforms.isEmpty) return _titleCase(projectType?.replaceAll('_', ' ') ?? 'Multi-Platform');
    return platforms.map(_platformName).join(' • ');
  }

  String get dataCategories {
    final values = <String>{
      if (projectType != null) projectType!,
      ...platforms,
      if (categorySlug != null) categorySlug!,
    };
    return values.join(' ');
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

String? _stringOrNull(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid object');
  return parse(Map<String, dynamic>.from(value));
}

List<T> _objects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return const [];
  if (value is! List) throw const FormatException('Invalid list');
  return value.map((item) {
    if (item is! Map) throw const FormatException('Invalid list item');
    return parse(Map<String, dynamic>.from(item));
  }).toList();
}

List<String> _strings(Object? value) => value is List
    ? value.whereType<String>().where((item) => item.trim().isNotEmpty).toList()
    : const [];

List<String> _names(Object? value) => value is List
    ? value
          .whereType<Map>()
          .map((item) => item['name'])
          .whereType<String>()
          .where((item) => item.trim().isNotEmpty)
          .toList()
    : const [];
