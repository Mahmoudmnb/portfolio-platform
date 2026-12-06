typedef JsonMap = Map<String, dynamic>;

JsonMap jsonObject(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$field must be an object.');
}

String requiredString(JsonMap json, String field) {
  final value = json[field];
  if (value is String) return value;
  throw FormatException('$field must be a string.');
}

int requiredInt(JsonMap json, String field) {
  final value = json[field];
  if (value is int) return value;
  throw FormatException('$field must be an integer.');
}

class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.url,
    required this.thumbnailUrl,
    required this.width,
    required this.height,
    this.alt,
    this.fileSize,
  });

  final int id;
  final String url;
  final String thumbnailUrl;
  final int width;
  final int height;
  final String? alt;
  final int? fileSize;

  factory MediaAsset.fromJson(JsonMap json) => MediaAsset(
    id: requiredInt(json, 'id'),
    url: requiredString(json, 'url'),
    thumbnailUrl: requiredString(json, 'thumbnail_url'),
    width: requiredInt(json, 'width'),
    height: requiredInt(json, 'height'),
    alt: json['alt'] as String?,
    fileSize: json['file_size'] as int?,
  );
}

class LinkItem {
  const LinkItem({required this.label, required this.url, this.sortOrder = 0});
  final String label;
  final String url;
  final int sortOrder;

  factory LinkItem.fromJson(JsonMap json) => LinkItem(
    label: requiredString(json, 'label'),
    url: requiredString(json, 'url'),
    sortOrder: json['sort_order'] as int? ?? 0,
  );
}

class SeoData {
  const SeoData({
    required this.title,
    required this.description,
    this.canonicalUrl,
    this.ogTitle,
    this.ogDescription,
    this.twitterTitle,
    this.twitterDescription,
    this.image,
    this.robotsIndex = true,
    this.robotsFollow = true,
  });
  final String title;
  final String description;
  final String? canonicalUrl;
  final String? ogTitle;
  final String? ogDescription;
  final String? twitterTitle;
  final String? twitterDescription;
  final MediaAsset? image;
  final bool robotsIndex;
  final bool robotsFollow;

  factory SeoData.fromJson(JsonMap json) => SeoData(
    title: requiredString(json, 'title'),
    description: requiredString(json, 'meta_description'),
    canonicalUrl: json['canonical_url'] as String?,
    ogTitle: json['og_title'] as String?,
    ogDescription: json['og_description'] as String?,
    twitterTitle: json['twitter_title'] as String?,
    twitterDescription: json['twitter_description'] as String?,
    image: json['og_image'] == null ? null : MediaAsset.fromJson(jsonObject(json['og_image'], 'og_image')),
    robotsIndex: json['robots_index'] as bool? ?? true,
    robotsFollow: json['robots_follow'] as bool? ?? true,
  );
}

class PageContent {
  const PageContent({
    required this.pageKey,
    required this.content,
    required this.seo,
    required this.featuredProjects,
  });
  final String pageKey;
  final JsonMap content;
  final SeoData seo;
  final List<JsonMap> featuredProjects;

  factory PageContent.fromJson(JsonMap json) => PageContent(
    pageKey: requiredString(json, 'page_key'),
    content: jsonObject(json['content'], 'content'),
    seo: SeoData.fromJson(jsonObject(json['seo'], 'seo')),
    featuredProjects: (json['featured_projects'] as List? ?? const [])
        .map((item) => jsonObject(item, 'featured_projects item'))
        .toList(),
  );
}

class SiteSettings {
  const SiteSettings({
    required this.siteTitle,
    required this.navigation,
    required this.socialLinks,
    this.logoLight,
    this.logoDark,
    this.favicon,
    this.footer,
    this.sharedCta,
  });
  final String siteTitle;
  final List<LinkItem> navigation;
  final List<LinkItem> socialLinks;
  final MediaAsset? logoLight;
  final MediaAsset? logoDark;
  final MediaAsset? favicon;
  final JsonMap? footer;
  final JsonMap? sharedCta;

  factory SiteSettings.fromJson(JsonMap json) => SiteSettings(
    siteTitle: requiredString(json, 'site_title'),
    navigation: (json['navigation'] as List? ?? const [])
        .map((item) => LinkItem.fromJson(jsonObject(item, 'navigation item')))
        .toList(),
    socialLinks: (json['social_links'] as List? ?? const [])
        .map((item) => LinkItem.fromJson(jsonObject(item, 'social link')))
        .toList(),
    logoLight: _media(json['logo_light'], 'logo_light'),
    logoDark: _media(json['logo_dark'], 'logo_dark'),
    favicon: _media(json['favicon'], 'favicon'),
    footer: json['footer'] == null ? null : jsonObject(json['footer'], 'footer'),
    sharedCta: json['shared_cta'] == null ? null : jsonObject(json['shared_cta'], 'shared_cta'),
  );

  static MediaAsset? _media(Object? value, String field) =>
      value == null ? null : MediaAsset.fromJson(jsonObject(value, field));
}

class ServiceItem {
  const ServiceItem({
    required this.slug,
    required this.title,
    required this.summary,
    required this.description,
    this.iconKey,
    this.cover,
    this.features = const [],
  });
  final String slug;
  final String title;
  final String summary;
  final String description;
  final String? iconKey;
  final MediaAsset? cover;
  final List<String> features;

  factory ServiceItem.fromJson(JsonMap json) => ServiceItem(
    slug: requiredString(json, 'slug'),
    title: requiredString(json, 'title'),
    summary: requiredString(json, 'summary'),
    description: requiredString(json, 'description'),
    iconKey: json['icon_key'] as String?,
    cover: json['cover'] == null ? null : MediaAsset.fromJson(jsonObject(json['cover'], 'cover')),
    features: (json['features'] as List? ?? const []).whereType<String>().toList(),
  );
}
