class SiteMedia {
  final String? url;
  final String? alt;

  const SiteMedia({required this.url, required this.alt});

  factory SiteMedia.fromJson(Map<String, dynamic> json) => SiteMedia(
    url: json['url'] is String ? json['url'] as String : null,
    alt: json['alt'] is String ? json['alt'] as String : null,
  );
}

class SiteLink {
  final String label;
  final String url;
  final int sortOrder;
  final bool isVisible;
  final bool openInNewTab;
  final String? platform;

  const SiteLink({
    required this.label,
    required this.url,
    required this.sortOrder,
    required this.isVisible,
    required this.openInNewTab,
    this.platform,
  });

  factory SiteLink.fromJson(Map<String, dynamic> json) => SiteLink(
    label: json['label'] is String ? json['label'] as String : '',
    url: json['url'] is String ? json['url'] as String : '',
    sortOrder: json['sort_order'] is int ? json['sort_order'] as int : 0,
    isVisible: json['is_visible'] is bool ? json['is_visible'] as bool : true,
    openInNewTab: json['open_in_new_tab'] is bool ? json['open_in_new_tab'] as bool : false,
    platform: json['platform'] is String ? json['platform'] as String : null,
  );
}

class SiteFooterSettings {
  final String? description;
  final String? copyrightText;
  final int? establishedYear;
  final List<SiteLink>? footerLinks;
  final List<SiteLink>? practiceLinks;

  const SiteFooterSettings({
    required this.description,
    required this.copyrightText,
    required this.establishedYear,
    required this.footerLinks,
    required this.practiceLinks,
  });

  factory SiteFooterSettings.fromJson(Map<String, dynamic> json) => SiteFooterSettings(
    description: _stringOrNull(json['description']),
    copyrightText: _stringOrNull(json['copyright_text']),
    establishedYear: json['established_year'] is int ? json['established_year'] as int : null,
    footerLinks: _optionalLinks(json, 'footer_links'),
    practiceLinks: _optionalLinks(json, 'practice_links'),
  );
}

class SiteLegalLinks {
  final String? privacyPolicyUrl;
  final String? termsUrl;
  final String? securityPolicyUrl;

  const SiteLegalLinks({required this.privacyPolicyUrl, required this.termsUrl, required this.securityPolicyUrl});

  factory SiteLegalLinks.fromJson(Map<String, dynamic> json) => SiteLegalLinks(
    privacyPolicyUrl: _stringOrNull(json['privacy_policy_url']),
    termsUrl: _stringOrNull(json['terms_url']),
    securityPolicyUrl: _stringOrNull(json['security_policy_url']),
  );
}

class SiteCtaSettings {
  final String? eyebrow;
  final String title;
  final String? description;
  final String buttonLabel;
  final String buttonUrl;

  const SiteCtaSettings({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.buttonUrl,
  });

  factory SiteCtaSettings.fromJson(Map<String, dynamic> json) => SiteCtaSettings(
    eyebrow: _stringOrNull(json['eyebrow']),
    title: json['title'] is String ? json['title'] as String : '',
    description: _stringOrNull(json['description']),
    buttonLabel: json['button_label'] is String ? json['button_label'] as String : '',
    buttonUrl: json['button_url'] is String ? json['button_url'] as String : '',
  );
}

class SiteSettings {
  final String siteTitle;
  final String tagline;
  final String introduction;
  final String contactEmail;
  final String availability;
  final String defaultSeoTitle;
  final String defaultSeoDescription;
  final String? phone;
  final String? location;
  final String? availabilityText;
  final SiteMedia? logo;
  final SiteMedia? logoLight;
  final SiteMedia? logoDark;
  final SiteMedia? favicon;
  final List<SiteLink>? navigation;
  final List<SiteLink>? socialLinks;
  final SiteFooterSettings? footer;
  final SiteLegalLinks? legalLinks;
  final SiteCtaSettings? sharedCta;

  const SiteSettings({
    required this.siteTitle,
    required this.tagline,
    required this.introduction,
    required this.contactEmail,
    required this.availability,
    required this.defaultSeoTitle,
    required this.defaultSeoDescription,
    required this.phone,
    required this.location,
    required this.availabilityText,
    required this.logo,
    required this.logoLight,
    required this.logoDark,
    required this.favicon,
    required this.navigation,
    required this.socialLinks,
    required this.footer,
    required this.legalLinks,
    required this.sharedCta,
  });

  factory SiteSettings.fromJson(Map<String, dynamic> json) => SiteSettings(
    siteTitle: _requiredString(json, 'site_title'),
    tagline: _requiredString(json, 'tagline'),
    introduction: _requiredString(json, 'introduction'),
    contactEmail: _requiredString(json, 'contact_email'),
    availability: _requiredString(json, 'availability'),
    defaultSeoTitle: _requiredString(json, 'default_seo_title'),
    defaultSeoDescription: _requiredString(json, 'default_seo_description'),
    phone: _stringOrNull(json['phone']),
    location: _stringOrNull(json['location']),
    availabilityText: _stringOrNull(json['availability_text']),
    logo: _optionalObject(json['logo'], SiteMedia.fromJson),
    logoLight: _optionalObject(json['logo_light'], SiteMedia.fromJson),
    logoDark: _optionalObject(json['logo_dark'], SiteMedia.fromJson),
    favicon: _optionalObject(json['favicon'], SiteMedia.fromJson),
    navigation: _optionalLinks(json, 'navigation'),
    socialLinks: _optionalLinks(json, 'social_links'),
    footer: _optionalObject(json['footer'], SiteFooterSettings.fromJson),
    legalLinks: _optionalObject(json['legal_links'], SiteLegalLinks.fromJson),
    sharedCta: _optionalObject(json['shared_cta'], SiteCtaSettings.fromJson),
  );

  List<SiteLink> visibleLinks(List<SiteLink>? links) {
    if (links == null) return const [];
    final visible = links.where((link) => link.isVisible && link.label.isNotEmpty && link.url.isNotEmpty).toList();
    visible.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return visible;
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Invalid $key');
  return value;
}

String? _stringOrNull(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

T? _optionalObject<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid settings object');
  return parse(Map<String, dynamic>.from(value));
}

List<SiteLink>? _optionalLinks(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key)) return null;
  final value = json[key];
  if (value == null) return null;
  if (value is! List) throw FormatException('Invalid $key');
  return value.map((item) {
    if (item is! Map) throw FormatException('Invalid $key item');
    return SiteLink.fromJson(Map<String, dynamic>.from(item));
  }).toList();
}
