// Generated from docs/openapi.yaml by tool/generate_contract.py.
// ignore_for_file: non_constant_identifier_names
// Response types never serve as write payloads.

class Media {
  final int id;
  final int width;
  final int height;
  final String? url;
  final String? thumbnail_url;
  final String? alt;
  final int? file_size;
  final String display_mime_type;
  final String mime_type;
  const Media({
    required this.id,
    required this.width,
    required this.height,
    required this.url,
    required this.thumbnail_url,
    required this.alt,
    required this.file_size,
    required this.display_mime_type,
    required this.mime_type,
  });
  factory Media.fromJson(Map<String, dynamic> json) => Media(
    id: json['id'] as int,
    width: json['width'] as int,
    height: json['height'] as int,
    url: json['url'] == null ? null : json['url'] as String,
    thumbnail_url: json['thumbnail_url'] == null
        ? null
        : json['thumbnail_url'] as String,
    alt: json['alt'] == null ? null : json['alt'] as String,
    file_size: json['file_size'] == null ? null : json['file_size'] as int,
    display_mime_type: json['display_mime_type'] as String? ?? 'image/webp',
    mime_type:
        json['mime_type'] as String? ??
        json['display_mime_type'] as String? ??
        'image/webp',
  );
}

class AdminMedia {
  final int id;
  final int width;
  final int height;
  final String? url;
  final String? thumbnail_url;
  final String status;
  final String original_filename;
  final String mime_type;
  final int bytes;
  final int usage_count;
  final String? failure_message;
  final String created_at;
  final String updated_at;
  final String? alt;
  final int? file_size;
  final String display_mime_type;
  const AdminMedia({
    required this.id,
    required this.width,
    required this.height,
    required this.url,
    required this.thumbnail_url,
    required this.status,
    required this.original_filename,
    required this.mime_type,
    required this.bytes,
    required this.usage_count,
    required this.failure_message,
    required this.created_at,
    required this.updated_at,
    required this.alt,
    required this.file_size,
    required this.display_mime_type,
  });
  factory AdminMedia.fromJson(Map<String, dynamic> json) => AdminMedia(
    id: json['id'] as int,
    width: json['width'] as int,
    height: json['height'] as int,
    url: json['url'] == null ? null : json['url'] as String,
    thumbnail_url: json['thumbnail_url'] == null
        ? null
        : json['thumbnail_url'] as String,
    status: json['status'] as String,
    original_filename: json['original_filename'] as String,
    mime_type: json['mime_type'] as String,
    bytes: json['bytes'] as int,
    usage_count: json['usage_count'] as int,
    failure_message: json['failure_message'] == null
        ? null
        : json['failure_message'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    alt: json['alt'] == null ? null : json['alt'] as String,
    file_size: json['file_size'] == null ? null : json['file_size'] as int,
    display_mime_type: json['display_mime_type'] as String,
  );
}

class Link {
  final String label;
  final String url;
  final int? sort_order;
  final bool? is_visible;
  const Link({
    required this.label,
    required this.url,
    required this.sort_order,
    required this.is_visible,
  });
  factory Link.fromJson(Map<String, dynamic> json) => Link(
    label: json['label'] as String,
    url: json['url'] as String,
    sort_order: json['sort_order'] == null ? null : json['sort_order'] as int,
    is_visible: json['is_visible'] == null ? null : json['is_visible'] as bool,
  );
}

class SocialLink {
  final String label;
  final String url;
  final int? sort_order;
  final bool? is_visible;
  final String? platform;
  const SocialLink({
    required this.label,
    required this.url,
    required this.sort_order,
    required this.is_visible,
    required this.platform,
  });
  factory SocialLink.fromJson(Map<String, dynamic> json) => SocialLink(
    label: json['label'] as String,
    url: json['url'] as String,
    sort_order: json['sort_order'] == null ? null : json['sort_order'] as int,
    is_visible: json['is_visible'] == null ? null : json['is_visible'] as bool,
    platform: json['platform'] == null ? null : json['platform'] as String,
  );
}

class NavigationLink {
  final String label;
  final String url;
  final int? sort_order;
  final bool? is_visible;
  final bool? open_in_new_tab;
  const NavigationLink({
    required this.label,
    required this.url,
    required this.sort_order,
    required this.is_visible,
    required this.open_in_new_tab,
  });
  factory NavigationLink.fromJson(Map<String, dynamic> json) => NavigationLink(
    label: json['label'] as String,
    url: json['url'] as String,
    sort_order: json['sort_order'] == null ? null : json['sort_order'] as int,
    is_visible: json['is_visible'] == null ? null : json['is_visible'] as bool,
    open_in_new_tab: json['open_in_new_tab'] == null
        ? null
        : json['open_in_new_tab'] as bool,
  );
}

class Footer {
  final String? description;
  final String? copyright_text;
  final int? established_year;
  final List<NavigationLink>? footer_links;
  final List<NavigationLink>? practice_links;
  const Footer({
    required this.description,
    required this.copyright_text,
    required this.established_year,
    required this.footer_links,
    required this.practice_links,
  });
  factory Footer.fromJson(Map<String, dynamic> json) => Footer(
    description: json['description'] == null
        ? null
        : json['description'] as String,
    copyright_text: json['copyright_text'] == null
        ? null
        : json['copyright_text'] as String,
    established_year: json['established_year'] == null
        ? null
        : json['established_year'] as int,
    footer_links: json['footer_links'] == null
        ? null
        : (json['footer_links'] as List? ?? const [])
              .map(
                (v) => NavigationLink.fromJson(
                  Map<String, dynamic>.from(v as Map),
                ),
              )
              .toList(),
    practice_links: json['practice_links'] == null
        ? null
        : (json['practice_links'] as List? ?? const [])
              .map(
                (v) => NavigationLink.fromJson(
                  Map<String, dynamic>.from(v as Map),
                ),
              )
              .toList(),
  );
}

class LegalLinks {
  final String? privacy_policy_url;
  final String? terms_url;
  final String? security_policy_url;
  const LegalLinks({
    required this.privacy_policy_url,
    required this.terms_url,
    required this.security_policy_url,
  });
  factory LegalLinks.fromJson(Map<String, dynamic> json) => LegalLinks(
    privacy_policy_url: json['privacy_policy_url'] == null
        ? null
        : json['privacy_policy_url'] as String,
    terms_url: json['terms_url'] == null ? null : json['terms_url'] as String,
    security_policy_url: json['security_policy_url'] == null
        ? null
        : json['security_policy_url'] as String,
  );
}

class Category {
  final int id;
  final String slug;
  final String name;
  final String? description;
  final int sort_order;
  final String created_at;
  final String updated_at;
  const Category({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.sort_order,
    required this.created_at,
    required this.updated_at,
  });
  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as int,
    slug: json['slug'] as String,
    name: json['name'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
    sort_order: json['sort_order'] as int,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
  );
}

class Technology {
  final int id;
  final String slug;
  final String name;
  final String? website_url;
  final String created_at;
  final String updated_at;
  const Technology({
    required this.id,
    required this.slug,
    required this.name,
    required this.website_url,
    required this.created_at,
    required this.updated_at,
  });
  factory Technology.fromJson(Map<String, dynamic> json) => Technology(
    id: json['id'] as int,
    slug: json['slug'] as String,
    name: json['name'] as String,
    website_url: json['website_url'] == null
        ? null
        : json['website_url'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
  );
}

class TeamMember {
  final int id;
  final String slug;
  final String name;
  final String role_title;
  final String bio;
  final int sort_order;
  final Media? photo;
  final List<Link> links;
  final String created_at;
  final String updated_at;
  const TeamMember({
    required this.id,
    required this.slug,
    required this.name,
    required this.role_title,
    required this.bio,
    required this.sort_order,
    required this.photo,
    required this.links,
    required this.created_at,
    required this.updated_at,
  });
  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
    id: json['id'] as int,
    slug: json['slug'] as String,
    name: json['name'] as String,
    role_title: json['role_title'] as String,
    bio: json['bio'] as String,
    sort_order: json['sort_order'] as int,
    photo: json['photo'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['photo'] as Map)),
    links: (json['links'] as List? ?? const [])
        .map((v) => Link.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
  );
}

class Service {
  final int id;
  final String slug;
  final String title;
  final String summary;
  final String description;
  final String? icon_key;
  final int sort_order;
  final String created_at;
  final String updated_at;
  final List<String> features;
  final String? cta_label;
  final String? cta_url;
  final Media? cover;
  final String seo_title;
  final String seo_description;
  const Service({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.description,
    required this.icon_key,
    required this.sort_order,
    required this.created_at,
    required this.updated_at,
    required this.features,
    required this.cta_label,
    required this.cta_url,
    required this.cover,
    required this.seo_title,
    required this.seo_description,
  });
  factory Service.fromJson(Map<String, dynamic> json) => Service(
    id: json['id'] as int,
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    description: json['description'] as String,
    icon_key: json['icon_key'] == null ? null : json['icon_key'] as String,
    sort_order: json['sort_order'] as int,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    features: (json['features'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
    cta_label: json['cta_label'] == null ? null : json['cta_label'] as String,
    cta_url: json['cta_url'] == null ? null : json['cta_url'] as String,
    cover: json['cover'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['cover'] as Map)),
    seo_title: json['seo_title'] as String,
    seo_description: json['seo_description'] as String,
  );
}

class Settings {
  final int id;
  final String site_title;
  final String tagline;
  final String introduction;
  final String contact_email;
  final String availability;
  final String default_seo_title;
  final String default_seo_description;
  final List<SocialLink> social_links;
  final Media? logo;
  final String created_at;
  final String updated_at;
  final String? phone;
  final String? location;
  final String? availability_text;
  final List<NavigationLink> navigation;
  final Footer footer;
  final ContentCta shared_cta;
  final LegalLinks legal_links;
  final Media? logo_light;
  final Media? logo_dark;
  final Media? favicon;
  const Settings({
    required this.id,
    required this.site_title,
    required this.tagline,
    required this.introduction,
    required this.contact_email,
    required this.availability,
    required this.default_seo_title,
    required this.default_seo_description,
    required this.social_links,
    required this.logo,
    required this.created_at,
    required this.updated_at,
    required this.phone,
    required this.location,
    required this.availability_text,
    required this.navigation,
    required this.footer,
    required this.shared_cta,
    required this.legal_links,
    required this.logo_light,
    required this.logo_dark,
    required this.favicon,
  });
  factory Settings.fromJson(Map<String, dynamic> json) => Settings(
    id: json['id'] as int,
    site_title: json['site_title'] as String,
    tagline: json['tagline'] as String,
    introduction: json['introduction'] as String,
    contact_email: json['contact_email'] as String,
    availability: json['availability'] as String,
    default_seo_title: json['default_seo_title'] as String,
    default_seo_description: json['default_seo_description'] as String,
    social_links: (json['social_links'] as List? ?? const [])
        .map((v) => SocialLink.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    logo: json['logo'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['logo'] as Map)),
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    phone: json['phone'] == null ? null : json['phone'] as String,
    location: json['location'] == null ? null : json['location'] as String,
    availability_text: json['availability_text'] == null
        ? null
        : json['availability_text'] as String,
    navigation: (json['navigation'] as List? ?? const [])
        .map(
          (v) => NavigationLink.fromJson(Map<String, dynamic>.from(v as Map)),
        )
        .toList(),
    footer: Footer.fromJson(Map<String, dynamic>.from(json['footer'] as Map)),
    shared_cta: ContentCta.fromJson(
      Map<String, dynamic>.from(json['shared_cta'] as Map),
    ),
    legal_links: LegalLinks.fromJson(
      Map<String, dynamic>.from(json['legal_links'] as Map),
    ),
    logo_light: json['logo_light'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['logo_light'] as Map)),
    logo_dark: json['logo_dark'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['logo_dark'] as Map)),
    favicon: json['favicon'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['favicon'] as Map)),
  );
}

class EntrySummary {
  final int id;
  final String kind;
  final String slug;
  final String title;
  final String summary;
  final bool featured;
  final int sort_order;
  final String? repository_url;
  final String? demo_url;
  final String? external_url;
  final Media? cover;
  final Category? category;
  final List<Technology> technologies;
  final String? published_at;
  final String seo_title;
  final String seo_description;
  final String created_at;
  final String updated_at;
  final String? project_type;
  final List<String> platforms;
  final List<Map<String, dynamic>> store_links;
  const EntrySummary({
    required this.id,
    required this.kind,
    required this.slug,
    required this.title,
    required this.summary,
    required this.featured,
    required this.sort_order,
    required this.repository_url,
    required this.demo_url,
    required this.external_url,
    required this.cover,
    required this.category,
    required this.technologies,
    required this.published_at,
    required this.seo_title,
    required this.seo_description,
    required this.created_at,
    required this.updated_at,
    required this.project_type,
    required this.platforms,
    required this.store_links,
  });
  factory EntrySummary.fromJson(Map<String, dynamic> json) => EntrySummary(
    id: json['id'] as int,
    kind: json['kind'] as String,
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    featured: json['featured'] as bool,
    sort_order: json['sort_order'] as int,
    repository_url: json['repository_url'] == null
        ? null
        : json['repository_url'] as String,
    demo_url: json['demo_url'] == null ? null : json['demo_url'] as String,
    external_url: json['external_url'] == null
        ? null
        : json['external_url'] as String,
    cover: json['cover'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['cover'] as Map)),
    category: json['category'] == null
        ? null
        : Category.fromJson(Map<String, dynamic>.from(json['category'] as Map)),
    technologies: (json['technologies'] as List? ?? const [])
        .map((v) => Technology.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    published_at: json['published_at'] == null
        ? null
        : json['published_at'] as String,
    seo_title: json['seo_title'] as String,
    seo_description: json['seo_description'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    project_type: json['project_type'] == null
        ? null
        : json['project_type'] as String,
    platforms: (json['platforms'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
    store_links: (json['store_links'] as List? ?? const [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .toList(),
  );
}

class EntryDetail {
  final int id;
  final String kind;
  final String slug;
  final String title;
  final String summary;
  final bool featured;
  final int sort_order;
  final String? repository_url;
  final String? demo_url;
  final String? external_url;
  final Media? cover;
  final Category? category;
  final List<Technology> technologies;
  final String? published_at;
  final String seo_title;
  final String seo_description;
  final String created_at;
  final String updated_at;
  final String description;
  final List<Map<String, dynamic>> gallery;
  final List<TeamMember> contributors;
  final String? project_type;
  final List<String> platforms;
  final List<Map<String, dynamic>> store_links;
  final String? challenge;
  final String? solution;
  final List<String> outcomes;
  const EntryDetail({
    required this.id,
    required this.kind,
    required this.slug,
    required this.title,
    required this.summary,
    required this.featured,
    required this.sort_order,
    required this.repository_url,
    required this.demo_url,
    required this.external_url,
    required this.cover,
    required this.category,
    required this.technologies,
    required this.published_at,
    required this.seo_title,
    required this.seo_description,
    required this.created_at,
    required this.updated_at,
    required this.description,
    required this.gallery,
    required this.contributors,
    required this.project_type,
    required this.platforms,
    required this.store_links,
    required this.challenge,
    required this.solution,
    required this.outcomes,
  });
  factory EntryDetail.fromJson(Map<String, dynamic> json) => EntryDetail(
    id: json['id'] as int,
    kind: json['kind'] as String,
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    featured: json['featured'] as bool,
    sort_order: json['sort_order'] as int,
    repository_url: json['repository_url'] == null
        ? null
        : json['repository_url'] as String,
    demo_url: json['demo_url'] == null ? null : json['demo_url'] as String,
    external_url: json['external_url'] == null
        ? null
        : json['external_url'] as String,
    cover: json['cover'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['cover'] as Map)),
    category: json['category'] == null
        ? null
        : Category.fromJson(Map<String, dynamic>.from(json['category'] as Map)),
    technologies: (json['technologies'] as List? ?? const [])
        .map((v) => Technology.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    published_at: json['published_at'] == null
        ? null
        : json['published_at'] as String,
    seo_title: json['seo_title'] as String,
    seo_description: json['seo_description'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    description: json['description'] as String,
    gallery: (json['gallery'] as List? ?? const [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .toList(),
    contributors: (json['contributors'] as List? ?? const [])
        .map((v) => TeamMember.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    project_type: json['project_type'] == null
        ? null
        : json['project_type'] as String,
    platforms: (json['platforms'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
    store_links: (json['store_links'] as List? ?? const [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .toList(),
    challenge: json['challenge'] == null ? null : json['challenge'] as String,
    solution: json['solution'] == null ? null : json['solution'] as String,
    outcomes: (json['outcomes'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
  );
}

class AdminCategory {
  final int id;
  final String slug;
  final String name;
  final String? description;
  final int sort_order;
  final String created_at;
  final String updated_at;
  const AdminCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.sort_order,
    required this.created_at,
    required this.updated_at,
  });
  factory AdminCategory.fromJson(Map<String, dynamic> json) => AdminCategory(
    id: json['id'] as int,
    slug: json['slug'] as String,
    name: json['name'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
    sort_order: json['sort_order'] as int,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
  );
}

class AdminTechnology {
  final int id;
  final String slug;
  final String name;
  final String? website_url;
  final String created_at;
  final String updated_at;
  const AdminTechnology({
    required this.id,
    required this.slug,
    required this.name,
    required this.website_url,
    required this.created_at,
    required this.updated_at,
  });
  factory AdminTechnology.fromJson(Map<String, dynamic> json) =>
      AdminTechnology(
        id: json['id'] as int,
        slug: json['slug'] as String,
        name: json['name'] as String,
        website_url: json['website_url'] == null
            ? null
            : json['website_url'] as String,
        created_at: json['created_at'] as String,
        updated_at: json['updated_at'] as String,
      );
}

class AdminService {
  final int id;
  final String slug;
  final String title;
  final String summary;
  final String description;
  final String? icon_key;
  final int sort_order;
  final String created_at;
  final String updated_at;
  final bool is_active;
  final List<String> features;
  final String? cta_label;
  final String? cta_url;
  final AdminMedia? cover;
  final String seo_title;
  final String seo_description;
  final int? cover_media_id;
  const AdminService({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.description,
    required this.icon_key,
    required this.sort_order,
    required this.created_at,
    required this.updated_at,
    required this.is_active,
    required this.features,
    required this.cta_label,
    required this.cta_url,
    required this.cover,
    required this.seo_title,
    required this.seo_description,
    required this.cover_media_id,
  });
  factory AdminService.fromJson(Map<String, dynamic> json) => AdminService(
    id: json['id'] as int,
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    description: json['description'] as String,
    icon_key: json['icon_key'] == null ? null : json['icon_key'] as String,
    sort_order: json['sort_order'] as int,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    is_active: json['is_active'] as bool,
    features: (json['features'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
    cta_label: json['cta_label'] == null ? null : json['cta_label'] as String,
    cta_url: json['cta_url'] == null ? null : json['cta_url'] as String,
    cover: json['cover'] == null
        ? null
        : AdminMedia.fromJson(Map<String, dynamic>.from(json['cover'] as Map)),
    seo_title: json['seo_title'] as String,
    seo_description: json['seo_description'] as String,
    cover_media_id: json['cover_media_id'] == null
        ? null
        : json['cover_media_id'] as int,
  );
}

class AdminTeamMember {
  final int id;
  final String slug;
  final String name;
  final String role_title;
  final String bio;
  final int sort_order;
  final AdminMedia? photo;
  final List<Link> links;
  final String created_at;
  final String updated_at;
  final bool is_active;
  final int? photo_media_id;
  const AdminTeamMember({
    required this.id,
    required this.slug,
    required this.name,
    required this.role_title,
    required this.bio,
    required this.sort_order,
    required this.photo,
    required this.links,
    required this.created_at,
    required this.updated_at,
    required this.is_active,
    required this.photo_media_id,
  });
  factory AdminTeamMember.fromJson(Map<String, dynamic> json) =>
      AdminTeamMember(
        id: json['id'] as int,
        slug: json['slug'] as String,
        name: json['name'] as String,
        role_title: json['role_title'] as String,
        bio: json['bio'] as String,
        sort_order: json['sort_order'] as int,
        photo: json['photo'] == null
            ? null
            : AdminMedia.fromJson(
                Map<String, dynamic>.from(json['photo'] as Map),
              ),
        links: (json['links'] as List? ?? const [])
            .map((v) => Link.fromJson(Map<String, dynamic>.from(v as Map)))
            .toList(),
        created_at: json['created_at'] as String,
        updated_at: json['updated_at'] as String,
        is_active: json['is_active'] as bool,
        photo_media_id: json['photo_media_id'] == null
            ? null
            : json['photo_media_id'] as int,
      );
}

class AdminSettings {
  final int id;
  final String site_title;
  final String tagline;
  final String introduction;
  final String contact_email;
  final String availability;
  final String default_seo_title;
  final String default_seo_description;
  final List<SocialLink> social_links;
  final AdminMedia? logo;
  final String created_at;
  final String updated_at;
  final int? logo_media_id;
  final String? phone;
  final String? location;
  final String? availability_text;
  final List<NavigationLink> navigation;
  final Footer footer;
  final ContentCta shared_cta;
  final LegalLinks legal_links;
  final AdminMedia? logo_light;
  final AdminMedia? logo_dark;
  final AdminMedia? favicon;
  final int? logo_light_media_id;
  final int? logo_dark_media_id;
  final int? favicon_media_id;
  const AdminSettings({
    required this.id,
    required this.site_title,
    required this.tagline,
    required this.introduction,
    required this.contact_email,
    required this.availability,
    required this.default_seo_title,
    required this.default_seo_description,
    required this.social_links,
    required this.logo,
    required this.created_at,
    required this.updated_at,
    required this.logo_media_id,
    required this.phone,
    required this.location,
    required this.availability_text,
    required this.navigation,
    required this.footer,
    required this.shared_cta,
    required this.legal_links,
    required this.logo_light,
    required this.logo_dark,
    required this.favicon,
    required this.logo_light_media_id,
    required this.logo_dark_media_id,
    required this.favicon_media_id,
  });
  factory AdminSettings.fromJson(Map<String, dynamic> json) => AdminSettings(
    id: json['id'] as int,
    site_title: json['site_title'] as String,
    tagline: json['tagline'] as String,
    introduction: json['introduction'] as String,
    contact_email: json['contact_email'] as String,
    availability: json['availability'] as String,
    default_seo_title: json['default_seo_title'] as String,
    default_seo_description: json['default_seo_description'] as String,
    social_links: (json['social_links'] as List? ?? const [])
        .map((v) => SocialLink.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    logo: json['logo'] == null
        ? null
        : AdminMedia.fromJson(Map<String, dynamic>.from(json['logo'] as Map)),
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    logo_media_id: json['logo_media_id'] == null
        ? null
        : json['logo_media_id'] as int,
    phone: json['phone'] == null ? null : json['phone'] as String,
    location: json['location'] == null ? null : json['location'] as String,
    availability_text: json['availability_text'] == null
        ? null
        : json['availability_text'] as String,
    navigation: (json['navigation'] as List? ?? const [])
        .map(
          (v) => NavigationLink.fromJson(Map<String, dynamic>.from(v as Map)),
        )
        .toList(),
    footer: Footer.fromJson(Map<String, dynamic>.from(json['footer'] as Map)),
    shared_cta: ContentCta.fromJson(
      Map<String, dynamic>.from(json['shared_cta'] as Map),
    ),
    legal_links: LegalLinks.fromJson(
      Map<String, dynamic>.from(json['legal_links'] as Map),
    ),
    logo_light: json['logo_light'] == null
        ? null
        : AdminMedia.fromJson(
            Map<String, dynamic>.from(json['logo_light'] as Map),
          ),
    logo_dark: json['logo_dark'] == null
        ? null
        : AdminMedia.fromJson(
            Map<String, dynamic>.from(json['logo_dark'] as Map),
          ),
    favicon: json['favicon'] == null
        ? null
        : AdminMedia.fromJson(
            Map<String, dynamic>.from(json['favicon'] as Map),
          ),
    logo_light_media_id: json['logo_light_media_id'] == null
        ? null
        : json['logo_light_media_id'] as int,
    logo_dark_media_id: json['logo_dark_media_id'] == null
        ? null
        : json['logo_dark_media_id'] as int,
    favicon_media_id: json['favicon_media_id'] == null
        ? null
        : json['favicon_media_id'] as int,
  );
}

class AdminEntry {
  final int id;
  final String kind;
  final String slug;
  final String title;
  final String summary;
  final bool featured;
  final int sort_order;
  final String? repository_url;
  final String? demo_url;
  final String? external_url;
  final AdminMedia? cover;
  final Category? category;
  final List<Technology> technologies;
  final String? published_at;
  final String seo_title;
  final String seo_description;
  final String created_at;
  final String updated_at;
  final String description;
  final List<Map<String, dynamic>> gallery;
  final List<AdminTeamMember> contributors;
  final String status;
  final int? category_id;
  final int? cover_media_id;
  final String? project_type;
  final List<String> platforms;
  final List<Map<String, dynamic>> store_links;
  final String? challenge;
  final String? solution;
  final List<String> outcomes;
  const AdminEntry({
    required this.id,
    required this.kind,
    required this.slug,
    required this.title,
    required this.summary,
    required this.featured,
    required this.sort_order,
    required this.repository_url,
    required this.demo_url,
    required this.external_url,
    required this.cover,
    required this.category,
    required this.technologies,
    required this.published_at,
    required this.seo_title,
    required this.seo_description,
    required this.created_at,
    required this.updated_at,
    required this.description,
    required this.gallery,
    required this.contributors,
    required this.status,
    required this.category_id,
    required this.cover_media_id,
    required this.project_type,
    required this.platforms,
    required this.store_links,
    required this.challenge,
    required this.solution,
    required this.outcomes,
  });
  factory AdminEntry.fromJson(Map<String, dynamic> json) => AdminEntry(
    id: json['id'] as int,
    kind: json['kind'] as String,
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    featured: json['featured'] as bool,
    sort_order: json['sort_order'] as int,
    repository_url: json['repository_url'] == null
        ? null
        : json['repository_url'] as String,
    demo_url: json['demo_url'] == null ? null : json['demo_url'] as String,
    external_url: json['external_url'] == null
        ? null
        : json['external_url'] as String,
    cover: json['cover'] == null
        ? null
        : AdminMedia.fromJson(Map<String, dynamic>.from(json['cover'] as Map)),
    category: json['category'] == null
        ? null
        : Category.fromJson(Map<String, dynamic>.from(json['category'] as Map)),
    technologies: (json['technologies'] as List? ?? const [])
        .map((v) => Technology.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    published_at: json['published_at'] == null
        ? null
        : json['published_at'] as String,
    seo_title: json['seo_title'] as String,
    seo_description: json['seo_description'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    description: json['description'] as String,
    gallery: (json['gallery'] as List? ?? const [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .toList(),
    contributors: (json['contributors'] as List? ?? const [])
        .map(
          (v) => AdminTeamMember.fromJson(Map<String, dynamic>.from(v as Map)),
        )
        .toList(),
    status: json['status'] as String,
    category_id: json['category_id'] == null
        ? null
        : json['category_id'] as int,
    cover_media_id: json['cover_media_id'] == null
        ? null
        : json['cover_media_id'] as int,
    project_type: json['project_type'] == null
        ? null
        : json['project_type'] as String,
    platforms: (json['platforms'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
    store_links: (json['store_links'] as List? ?? const [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .toList(),
    challenge: json['challenge'] == null ? null : json['challenge'] as String,
    solution: json['solution'] == null ? null : json['solution'] as String,
    outcomes: (json['outcomes'] as List? ?? const [])
        .map((v) => v as String)
        .toList(),
  );
}

class Inquiry {
  final int id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final String status;
  final String? internal_note;
  final String submitted_at;
  final String? last_status_changed_at;
  final String created_at;
  final String updated_at;
  final String? source_page;
  const Inquiry({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    required this.status,
    required this.internal_note,
    required this.submitted_at,
    required this.last_status_changed_at,
    required this.created_at,
    required this.updated_at,
    required this.source_page,
  });
  factory Inquiry.fromJson(Map<String, dynamic> json) => Inquiry(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    subject: json['subject'] as String,
    message: json['message'] as String,
    status: json['status'] as String,
    internal_note: json['internal_note'] == null
        ? null
        : json['internal_note'] as String,
    submitted_at: json['submitted_at'] as String,
    last_status_changed_at: json['last_status_changed_at'] == null
        ? null
        : json['last_status_changed_at'] as String,
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    source_page: json['source_page'] == null
        ? null
        : json['source_page'] as String,
  );
}

class AuditEvent {
  final int id;
  final int? actor_id;
  final String action;
  final String entity_type;
  final int entity_id;
  final Map<String, dynamic> summary;
  final String created_at;
  const AuditEvent({
    required this.id,
    required this.actor_id,
    required this.action,
    required this.entity_type,
    required this.entity_id,
    required this.summary,
    required this.created_at,
  });
  factory AuditEvent.fromJson(Map<String, dynamic> json) => AuditEvent(
    id: json['id'] as int,
    actor_id: json['actor_id'] == null ? null : json['actor_id'] as int,
    action: json['action'] as String,
    entity_type: json['entity_type'] as String,
    entity_id: json['entity_id'] as int,
    summary: Map<String, dynamic>.from(json['summary'] as Map),
    created_at: json['created_at'] as String,
  );
}

class User {
  final int id;
  final String name;
  final String email;
  const User({required this.id, required this.name, required this.email});
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
  );
}

class LoginResult {
  final String token;
  final String token_type;
  final String expires_at;
  final User user;
  const LoginResult({
    required this.token,
    required this.token_type,
    required this.expires_at,
    required this.user,
  });
  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
    token: json['token'] as String,
    token_type: json['token_type'] as String,
    expires_at: json['expires_at'] as String,
    user: User.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
  );
}

class Totals {
  final int page_view;
  final int entry_view;
  final int contact_click;
  const Totals({
    required this.page_view,
    required this.entry_view,
    required this.contact_click,
  });
  factory Totals.fromJson(Map<String, dynamic> json) => Totals(
    page_view: json['page_view'] as int,
    entry_view: json['entry_view'] as int,
    contact_click: json['contact_click'] as int,
  );
}

class AnalyticsMeta {
  final String start_date;
  final String end_date;
  final int retention_days;
  const AnalyticsMeta({
    required this.start_date,
    required this.end_date,
    required this.retention_days,
  });
  factory AnalyticsMeta.fromJson(Map<String, dynamic> json) => AnalyticsMeta(
    start_date: json['start_date'] as String,
    end_date: json['end_date'] as String,
    retention_days: json['retention_days'] as int,
  );
}

class PaginationMeta {
  final int current_page;
  final int per_page;
  final int last_page;
  final int total;
  const PaginationMeta({
    required this.current_page,
    required this.per_page,
    required this.last_page,
    required this.total,
  });
  factory PaginationMeta.fromJson(Map<String, dynamic> json) => PaginationMeta(
    current_page: json['current_page'] as int,
    per_page: json['per_page'] as int,
    last_page: json['last_page'] as int,
    total: json['total'] as int,
  );
}

class PageHeading {
  final String? eyebrow;
  final String title;
  final String? description;
  const PageHeading({
    required this.eyebrow,
    required this.title,
    required this.description,
  });
  factory PageHeading.fromJson(Map<String, dynamic> json) => PageHeading(
    eyebrow: json['eyebrow'] == null ? null : json['eyebrow'] as String,
    title: json['title'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
  );
}

class PageHero {
  final String? eyebrow;
  final String title;
  final String? description;
  final String? highlighted_text;
  final Map<String, dynamic>? primary_cta;
  final Map<String, dynamic>? secondary_cta;
  const PageHero({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlighted_text,
    required this.primary_cta,
    required this.secondary_cta,
  });
  factory PageHero.fromJson(Map<String, dynamic> json) => PageHero(
    eyebrow: json['eyebrow'] == null ? null : json['eyebrow'] as String,
    title: json['title'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
    highlighted_text: json['highlighted_text'] == null
        ? null
        : json['highlighted_text'] as String,
    primary_cta: json['primary_cta'] == null
        ? null
        : Map<String, dynamic>.from(json['primary_cta'] as Map),
    secondary_cta: json['secondary_cta'] == null
        ? null
        : Map<String, dynamic>.from(json['secondary_cta'] as Map),
  );
}

class PageCard {
  final String title;
  final String? description;
  final String? icon_key;
  final String? label;
  final String? value;
  final String? period;
  final String? url;
  final int? sort_order;
  final bool? is_visible;
  const PageCard({
    required this.title,
    required this.description,
    required this.icon_key,
    required this.label,
    required this.value,
    required this.period,
    required this.url,
    required this.sort_order,
    required this.is_visible,
  });
  factory PageCard.fromJson(Map<String, dynamic> json) => PageCard(
    title: json['title'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
    icon_key: json['icon_key'] == null ? null : json['icon_key'] as String,
    label: json['label'] == null ? null : json['label'] as String,
    value: json['value'] == null ? null : json['value'] as String,
    period: json['period'] == null ? null : json['period'] as String,
    url: json['url'] == null ? null : json['url'] as String,
    sort_order: json['sort_order'] == null ? null : json['sort_order'] as int,
    is_visible: json['is_visible'] == null ? null : json['is_visible'] as bool,
  );
}

class ContentCta {
  final String? eyebrow;
  final String title;
  final String? description;
  final String button_label;
  final String button_url;
  const ContentCta({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.button_label,
    required this.button_url,
  });
  factory ContentCta.fromJson(Map<String, dynamic> json) => ContentCta(
    eyebrow: json['eyebrow'] == null ? null : json['eyebrow'] as String,
    title: json['title'] as String,
    description: json['description'] == null
        ? null
        : json['description'] as String,
    button_label: json['button_label'] as String,
    button_url: json['button_url'] as String,
  );
}

class ContactFormContent {
  final String? name_label;
  final String? email_label;
  final String? subject_label;
  final String? message_label;
  final String? submit_label;
  final String? sending_label;
  final String? success_message;
  final String? error_message;
  final String? confidentiality_note;
  final List<String>? subject_options;
  const ContactFormContent({
    required this.name_label,
    required this.email_label,
    required this.subject_label,
    required this.message_label,
    required this.submit_label,
    required this.sending_label,
    required this.success_message,
    required this.error_message,
    required this.confidentiality_note,
    required this.subject_options,
  });
  factory ContactFormContent.fromJson(Map<String, dynamic> json) =>
      ContactFormContent(
        name_label: json['name_label'] == null
            ? null
            : json['name_label'] as String,
        email_label: json['email_label'] == null
            ? null
            : json['email_label'] as String,
        subject_label: json['subject_label'] == null
            ? null
            : json['subject_label'] as String,
        message_label: json['message_label'] == null
            ? null
            : json['message_label'] as String,
        submit_label: json['submit_label'] == null
            ? null
            : json['submit_label'] as String,
        sending_label: json['sending_label'] == null
            ? null
            : json['sending_label'] as String,
        success_message: json['success_message'] == null
            ? null
            : json['success_message'] as String,
        error_message: json['error_message'] == null
            ? null
            : json['error_message'] as String,
        confidentiality_note: json['confidentiality_note'] == null
            ? null
            : json['confidentiality_note'] as String,
        subject_options: json['subject_options'] == null
            ? null
            : (json['subject_options'] as List? ?? const [])
                  .map((v) => v as String)
                  .toList(),
      );
}

class HomePageContent {
  final PageHero hero;
  final List<PageCard>? highlights;
  final List<PageCard>? service_cards;
  final List<PageCard>? value_propositions;
  final List<PageCard>? process_steps;
  final List<PageCard>? metrics;
  final ContentCta cta;
  final Map<String, dynamic>? section_headings;
  const HomePageContent({
    required this.hero,
    required this.highlights,
    required this.service_cards,
    required this.value_propositions,
    required this.process_steps,
    required this.metrics,
    required this.cta,
    required this.section_headings,
  });
  factory HomePageContent.fromJson(Map<String, dynamic> json) =>
      HomePageContent(
        hero: PageHero.fromJson(Map<String, dynamic>.from(json['hero'] as Map)),
        highlights: json['highlights'] == null
            ? null
            : (json['highlights'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        service_cards: json['service_cards'] == null
            ? null
            : (json['service_cards'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        value_propositions: json['value_propositions'] == null
            ? null
            : (json['value_propositions'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        process_steps: json['process_steps'] == null
            ? null
            : (json['process_steps'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        metrics: json['metrics'] == null
            ? null
            : (json['metrics'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        cta: ContentCta.fromJson(Map<String, dynamic>.from(json['cta'] as Map)),
        section_headings: json['section_headings'] == null
            ? null
            : Map<String, dynamic>.from(json['section_headings'] as Map),
      );
}

class AboutPageContent {
  final PageHero intro;
  final List<PageCard>? highlights;
  final List<PageCard>? principles;
  final List<PageCard>? journey_phases;
  final List<PageCard>? philosophy_items;
  final List<PageCard>? specializations;
  final ContentCta cta;
  final Map<String, dynamic>? section_headings;
  const AboutPageContent({
    required this.intro,
    required this.highlights,
    required this.principles,
    required this.journey_phases,
    required this.philosophy_items,
    required this.specializations,
    required this.cta,
    required this.section_headings,
  });
  factory AboutPageContent.fromJson(Map<String, dynamic> json) =>
      AboutPageContent(
        intro: PageHero.fromJson(
          Map<String, dynamic>.from(json['intro'] as Map),
        ),
        highlights: json['highlights'] == null
            ? null
            : (json['highlights'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        principles: json['principles'] == null
            ? null
            : (json['principles'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        journey_phases: json['journey_phases'] == null
            ? null
            : (json['journey_phases'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        philosophy_items: json['philosophy_items'] == null
            ? null
            : (json['philosophy_items'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        specializations: json['specializations'] == null
            ? null
            : (json['specializations'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        cta: ContentCta.fromJson(Map<String, dynamic>.from(json['cta'] as Map)),
        section_headings: json['section_headings'] == null
            ? null
            : Map<String, dynamic>.from(json['section_headings'] as Map),
      );
}

class ServicesPageContent {
  final PageHero intro;
  final List<PageCard>? highlights;
  final List<PageCard>? capabilities;
  final List<PageCard>? solutions;
  final List<PageCard>? delivery_steps;
  final ContentCta cta;
  final Map<String, dynamic>? section_headings;
  const ServicesPageContent({
    required this.intro,
    required this.highlights,
    required this.capabilities,
    required this.solutions,
    required this.delivery_steps,
    required this.cta,
    required this.section_headings,
  });
  factory ServicesPageContent.fromJson(Map<String, dynamic> json) =>
      ServicesPageContent(
        intro: PageHero.fromJson(
          Map<String, dynamic>.from(json['intro'] as Map),
        ),
        highlights: json['highlights'] == null
            ? null
            : (json['highlights'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        capabilities: json['capabilities'] == null
            ? null
            : (json['capabilities'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        solutions: json['solutions'] == null
            ? null
            : (json['solutions'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        delivery_steps: json['delivery_steps'] == null
            ? null
            : (json['delivery_steps'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        cta: ContentCta.fromJson(Map<String, dynamic>.from(json['cta'] as Map)),
        section_headings: json['section_headings'] == null
            ? null
            : Map<String, dynamic>.from(json['section_headings'] as Map),
      );
}

class ProjectsPageContent {
  final PageHero intro;
  final List<PageCard>? highlights;
  final List<PageCard>? delivery_steps;
  final ContentCta cta;
  final Map<String, dynamic>? section_headings;
  const ProjectsPageContent({
    required this.intro,
    required this.highlights,
    required this.delivery_steps,
    required this.cta,
    required this.section_headings,
  });
  factory ProjectsPageContent.fromJson(Map<String, dynamic> json) =>
      ProjectsPageContent(
        intro: PageHero.fromJson(
          Map<String, dynamic>.from(json['intro'] as Map),
        ),
        highlights: json['highlights'] == null
            ? null
            : (json['highlights'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        delivery_steps: json['delivery_steps'] == null
            ? null
            : (json['delivery_steps'] as List? ?? const [])
                  .map(
                    (v) =>
                        PageCard.fromJson(Map<String, dynamic>.from(v as Map)),
                  )
                  .toList(),
        cta: ContentCta.fromJson(Map<String, dynamic>.from(json['cta'] as Map)),
        section_headings: json['section_headings'] == null
            ? null
            : Map<String, dynamic>.from(json['section_headings'] as Map),
      );
}

class ContactPageContent {
  final PageHero intro;
  final ContactFormContent form;
  final ContentCta cta;
  final Map<String, dynamic>? section_headings;
  const ContactPageContent({
    required this.intro,
    required this.form,
    required this.cta,
    required this.section_headings,
  });
  factory ContactPageContent.fromJson(Map<String, dynamic> json) =>
      ContactPageContent(
        intro: PageHero.fromJson(
          Map<String, dynamic>.from(json['intro'] as Map),
        ),
        form: ContactFormContent.fromJson(
          Map<String, dynamic>.from(json['form'] as Map),
        ),
        cta: ContentCta.fromJson(Map<String, dynamic>.from(json['cta'] as Map)),
        section_headings: json['section_headings'] == null
            ? null
            : Map<String, dynamic>.from(json['section_headings'] as Map),
      );
}

class PageSeo {
  final String title;
  final String meta_description;
  final String? canonical_url;
  final String? og_title;
  final String? og_description;
  final String? twitter_title;
  final String? twitter_description;
  final bool robots_index;
  final bool robots_follow;
  final Media? og_image;
  const PageSeo({
    required this.title,
    required this.meta_description,
    required this.canonical_url,
    required this.og_title,
    required this.og_description,
    required this.twitter_title,
    required this.twitter_description,
    required this.robots_index,
    required this.robots_follow,
    required this.og_image,
  });
  factory PageSeo.fromJson(Map<String, dynamic> json) => PageSeo(
    title: json['title'] as String,
    meta_description: json['meta_description'] as String,
    canonical_url: json['canonical_url'] == null
        ? null
        : json['canonical_url'] as String,
    og_title: json['og_title'] == null ? null : json['og_title'] as String,
    og_description: json['og_description'] == null
        ? null
        : json['og_description'] as String,
    twitter_title: json['twitter_title'] == null
        ? null
        : json['twitter_title'] as String,
    twitter_description: json['twitter_description'] == null
        ? null
        : json['twitter_description'] as String,
    robots_index: json['robots_index'] as bool,
    robots_follow: json['robots_follow'] as bool,
    og_image: json['og_image'] == null
        ? null
        : Media.fromJson(Map<String, dynamic>.from(json['og_image'] as Map)),
  );
}

class AdminPageSeo {
  final String title;
  final String meta_description;
  final String? canonical_url;
  final String? og_title;
  final String? og_description;
  final String? twitter_title;
  final String? twitter_description;
  final bool robots_index;
  final bool robots_follow;
  final AdminMedia? og_image;
  const AdminPageSeo({
    required this.title,
    required this.meta_description,
    required this.canonical_url,
    required this.og_title,
    required this.og_description,
    required this.twitter_title,
    required this.twitter_description,
    required this.robots_index,
    required this.robots_follow,
    required this.og_image,
  });
  factory AdminPageSeo.fromJson(Map<String, dynamic> json) => AdminPageSeo(
    title: json['title'] as String,
    meta_description: json['meta_description'] as String,
    canonical_url: json['canonical_url'] == null
        ? null
        : json['canonical_url'] as String,
    og_title: json['og_title'] == null ? null : json['og_title'] as String,
    og_description: json['og_description'] == null
        ? null
        : json['og_description'] as String,
    twitter_title: json['twitter_title'] == null
        ? null
        : json['twitter_title'] as String,
    twitter_description: json['twitter_description'] == null
        ? null
        : json['twitter_description'] as String,
    robots_index: json['robots_index'] as bool,
    robots_follow: json['robots_follow'] as bool,
    og_image: json['og_image'] == null
        ? null
        : AdminMedia.fromJson(
            Map<String, dynamic>.from(json['og_image'] as Map),
          ),
  );
}

class Page {
  final String page_key;
  final String locale;
  final Map<String, dynamic> content;
  final Map<String, dynamic> seo;
  final List<EntrySummary> featured_projects;
  final String created_at;
  final String updated_at;
  const Page({
    required this.page_key,
    required this.locale,
    required this.content,
    required this.seo,
    required this.featured_projects,
    required this.created_at,
    required this.updated_at,
  });
  factory Page.fromJson(Map<String, dynamic> json) => Page(
    page_key: json['page_key'] as String,
    locale: json['locale'] as String,
    content: Map<String, dynamic>.from(json['content'] as Map),
    seo: Map<String, dynamic>.from(json['seo'] as Map),
    featured_projects: (json['featured_projects'] as List? ?? const [])
        .map((v) => EntrySummary.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
  );
}

class AdminPage {
  final String page_key;
  final String locale;
  final Map<String, dynamic> content;
  final Map<String, dynamic> seo;
  final List<AdminEntry> featured_projects;
  final String created_at;
  final String updated_at;
  final String status;
  final int? og_image_media_id;
  final List<int> featured_entry_ids;
  const AdminPage({
    required this.page_key,
    required this.locale,
    required this.content,
    required this.seo,
    required this.featured_projects,
    required this.created_at,
    required this.updated_at,
    required this.status,
    required this.og_image_media_id,
    required this.featured_entry_ids,
  });
  factory AdminPage.fromJson(Map<String, dynamic> json) => AdminPage(
    page_key: json['page_key'] as String,
    locale: json['locale'] as String,
    content: Map<String, dynamic>.from(json['content'] as Map),
    seo: Map<String, dynamic>.from(json['seo'] as Map),
    featured_projects: (json['featured_projects'] as List? ?? const [])
        .map((v) => AdminEntry.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
    created_at: json['created_at'] as String,
    updated_at: json['updated_at'] as String,
    status: json['status'] as String,
    og_image_media_id: json['og_image_media_id'] == null
        ? null
        : json['og_image_media_id'] as int,
    featured_entry_ids: (json['featured_entry_ids'] as List? ?? const [])
        .map((v) => v as int)
        .toList(),
  );
}
