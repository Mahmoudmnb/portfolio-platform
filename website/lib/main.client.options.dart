// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:bro_tech_web/pages/contact/views/contact_form_view.dart'
    deferred as _contact_form_view;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'contact_form_view': ClientLoader(
      (p) => _contact_form_view.ContactFormView(
        nameLabel: p['nameLabel'] as String?,
        emailLabel: p['emailLabel'] as String?,
        subjectLabel: p['subjectLabel'] as String?,
        messageLabel: p['messageLabel'] as String?,
        submitLabel: p['submitLabel'] as String?,
        sendingLabel: p['sendingLabel'] as String?,
        successMessage: p['successMessage'] as String?,
        errorMessage: p['errorMessage'] as String?,
        confidentialityNote: p['confidentialityNote'] as String?,
      ),
      loader: _contact_form_view.loadLibrary,
    ),
  },
);
