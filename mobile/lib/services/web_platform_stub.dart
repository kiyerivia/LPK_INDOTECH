import 'dart:ui';

/// Non-web stub for browser lifecycle listeners, notifications, and links.
VoidCallback registerWebVisibilityResume(VoidCallback onResume) {
  return () {};
}

void notifyIncomingOrderOnWeb({
  required String title,
  required String body,
}) {}

void openExternalUrl(String url) {}
