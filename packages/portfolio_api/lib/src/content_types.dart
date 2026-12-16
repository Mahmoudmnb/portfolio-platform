enum PageStatus {
  draft,
  published;

  static PageStatus? tryParse(Object? value) =>
      values.where((item) => item.name == value).firstOrNull;
}

enum ProjectType {
  mobileApp('mobile_app'),
  webApp('web_app'),
  desktopApp('desktop_app'),
  platform('platform');

  const ProjectType(this.wireValue);
  final String wireValue;

  static ProjectType? tryParse(Object? value) =>
      values.where((item) => item.wireValue == value).firstOrNull;
}

enum ProjectPlatform {
  android,
  ios,
  web,
  windows,
  macos,
  linux;

  static ProjectPlatform? tryParse(Object? value) =>
      values.where((item) => item.name == value).firstOrNull;
}
