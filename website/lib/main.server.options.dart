// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:bro_tech_web/pages/contact/views/contact_form_view.dart'
    as _contact_form_view;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _contact_form_view.ContactFormView:
        ClientTarget<_contact_form_view.ContactFormView>(
          'contact_form_view',
          params: __contact_form_viewContactFormView,
        ),
  },
);

Map<String, Object?> __contact_form_viewContactFormView(
  _contact_form_view.ContactFormView c,
) => {
  'nameLabel': c.nameLabel,
  'emailLabel': c.emailLabel,
  'subjectLabel': c.subjectLabel,
  'messageLabel': c.messageLabel,
  'submitLabel': c.submitLabel,
  'sendingLabel': c.sendingLabel,
  'successMessage': c.successMessage,
  'errorMessage': c.errorMessage,
  'confidentialityNote': c.confidentialityNote,
};
