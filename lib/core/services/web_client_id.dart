// This file is compiled only for web. It reads the meta tag inserted into
// `web/index.html` to determine whether a google-signin client id exists.
import 'dart:html' as html;

bool hasGoogleClientId() {
  try {
    final meta =
        html.document.querySelector('meta[name="google-signin-client_id"]');
    if (meta == null) return false;
    final content = meta.getAttribute('content');
    return content != null && content.isNotEmpty;
  } catch (_) {
    return false;
  }
}
