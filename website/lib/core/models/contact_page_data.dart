import 'home_page_data.dart';

class ContactFormContent {
  final String? nameLabel;
  final String? emailLabel;
  final String? subjectLabel;
  final String? messageLabel;
  final String? submitLabel;
  final String? sendingLabel;
  final String? successMessage;
  final String? errorMessage;
  final String? confidentialityNote;
  final List<String>? subjectOptions;

  const ContactFormContent({
    required this.nameLabel,
    required this.emailLabel,
    required this.subjectLabel,
    required this.messageLabel,
    required this.submitLabel,
    required this.sendingLabel,
    required this.successMessage,
    required this.errorMessage,
    required this.confidentialityNote,
    required this.subjectOptions,
  });

  factory ContactFormContent.fromJson(Map<String, dynamic> json) => ContactFormContent(
    nameLabel: _stringOrNull(json['name_label']),
    emailLabel: _stringOrNull(json['email_label']),
    subjectLabel: _stringOrNull(json['subject_label']),
    messageLabel: _stringOrNull(json['message_label']),
    submitLabel: _stringOrNull(json['submit_label']),
    sendingLabel: _stringOrNull(json['sending_label']),
    successMessage: _stringOrNull(json['success_message']),
    errorMessage: _stringOrNull(json['error_message']),
    confidentialityNote: _stringOrNull(json['confidentiality_note']),
    subjectOptions: _optionalStrings(json, 'subject_options'),
  );
}

class ContactPageData {
  final HomeHero intro;
  final ContactFormContent? form;
  final HomeCta? cta;
  final HomeSeo seo;

  const ContactPageData({
    required this.intro,
    required this.form,
    required this.cta,
    required this.seo,
  });

  factory ContactPageData.fromJson(Map<String, dynamic> json) {
    final content = _requiredMap(json, 'content');
    return ContactPageData(
      intro: HomeHero.fromJson(_requiredMap(content, 'intro')),
      form: _optionalObject(content['form'], ContactFormContent.fromJson),
      cta: _optionalObject(content['cta'], HomeCta.fromJson),
      seo: HomeSeo.fromJson(_requiredMap(json, 'seo')),
    );
  }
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

List<String>? _optionalStrings(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  final value = json[key];
  if (value is! List) throw FormatException('Invalid $key');
  return value.whereType<String>().where((item) => item.trim().isNotEmpty).toList();
}

String? _stringOrNull(Object? value) => value is String && value.trim().isNotEmpty ? value : null;
