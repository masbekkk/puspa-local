import 'dart:core';

/// Utility for validating URLs
class UrlValidator {
  /// Validate if a string is a valid URL
  static bool isValidUrl(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }

    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  /// Extract URL from QR code data
  /// Returns null if not a valid URL
  static String? extractUrl(String qrData) {
    if (isValidUrl(qrData)) {
      return qrData;
    }
    return null;
  }
}

