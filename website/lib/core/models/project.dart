import 'category.dart';
import 'content.dart';
import 'technology.dart';

class StoreLink {
  const StoreLink({required this.platform, required this.label, required this.url});
  final String platform;
  final String label;
  final String url;
  factory StoreLink.fromJson(JsonMap json) => StoreLink(
    platform: requiredString(json, 'platform'),
    label: requiredString(json, 'label'),
    url: requiredString(json, 'url'),
  );
}

class GalleryItem {
  const GalleryItem({required this.media, this.altText, this.sortOrder = 0});
  final MediaAsset media;
  final String? altText;
  final int sortOrder;
  factory GalleryItem.fromJson(JsonMap json) => GalleryItem(
    media: MediaAsset.fromJson(jsonObject(json['media'], 'media')),
    altText: json['alt_text'] as String?,
    sortOrder: json['sort_order'] as int? ?? 0,
  );
}

class Project {
  const Project({
    required this.id,
    required this.kind,
    required this.slug,
    required this.title,
    required this.featured,
    required this.sortOrder,
    required this.technologies,
    required this.platforms,
    required this.storeLinks,
    required this.outcomes,
    required this.gallery,
    this.summary,
    this.description,
    this.challenge,
    this.solution,
    this.projectType,
    this.repositoryUrl,
    this.demoUrl,
    this.externalUrl,
    this.cover,
    this.category,
    this.publishedAt,
    this.seoTitle,
    this.seoDescription,
  });

  final int id;
  final String kind;
  final String slug;
  final String title;
  final String? summary;
  final String? description;
  final String? challenge;
  final String? solution;
  final String? projectType;
  final bool featured;
  final int sortOrder;
  final String? repositoryUrl;
  final String? demoUrl;
  final String? externalUrl;
  final MediaAsset? cover;
  final Category? category;
  final List<Technology> technologies;
  final List<String> platforms;
  final List<StoreLink> storeLinks;
  final List<String> outcomes;
  final List<GalleryItem> gallery;
  final DateTime? publishedAt;
  final String? seoTitle;
  final String? seoDescription;

  factory Project.fromJson(JsonMap json) => Project(
    id: requiredInt(json, 'id'),
    kind: requiredString(json, 'kind'),
    slug: requiredString(json, 'slug'),
    title: requiredString(json, 'title'),
    summary: json['summary'] as String?,
    description: json['description'] as String?,
    challenge: json['challenge'] as String?,
    solution: json['solution'] as String?,
    projectType: json['project_type'] as String?,
    featured: json['featured'] as bool? ?? false,
    sortOrder: json['sort_order'] as int? ?? 0,
    repositoryUrl: json['repository_url'] as String?,
    demoUrl: json['demo_url'] as String?,
    externalUrl: json['external_url'] as String?,
    cover: json['cover'] == null ? null : MediaAsset.fromJson(jsonObject(json['cover'], 'cover')),
    category: json['category'] == null ? null : Category.fromJson(jsonObject(json['category'], 'category')),
    technologies: (json['technologies'] as List? ?? const [])
        .map((item) => Technology.fromJson(jsonObject(item, 'technology')))
        .toList(),
    platforms: (json['platforms'] as List? ?? const []).whereType<String>().toList(),
    storeLinks: (json['store_links'] as List? ?? const [])
        .map((item) => StoreLink.fromJson(jsonObject(item, 'store link')))
        .toList(),
    outcomes: (json['outcomes'] as List? ?? const []).whereType<String>().toList(),
    gallery: (json['gallery'] as List? ?? const [])
        .map((item) => GalleryItem.fromJson(jsonObject(item, 'gallery item')))
        .toList(),
    publishedAt: json['published_at'] is String ? DateTime.parse(json['published_at'] as String) : null,
    seoTitle: json['seo_title'] as String?,
    seoDescription: json['seo_description'] as String?,
  );
}
