import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  final String apiBaseUrl;

  static Future<AppConfig> load({http.Client? client}) async {
    final apiOverride = const String.fromEnvironment('API_BASE_URL');
    if (apiOverride.isNotEmpty) {
      return AppConfig(apiBaseUrl: _normalize(apiOverride));
    }

    if (kIsWeb) {
      final ownsClient = client == null;
      final requestClient = client ?? http.Client();
      try {
        final response = await requestClient.get(Uri.base.resolve('config.json'));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final baseUrl = json['apiBaseUrl'] as String?;
          if (baseUrl != null && baseUrl.isNotEmpty) {
            return AppConfig(apiBaseUrl: _normalize(Uri.base.resolve(baseUrl).toString()));
          }
        }
      } catch (_) {
        // Use the same-origin API default when no runtime config is available.
      } finally {
        if (ownsClient) {
          requestClient.close();
        }
      }

      return AppConfig(apiBaseUrl: _normalize(Uri.base.resolve('/api').toString()));
    }

    throw StateError('Set API_BASE_URL when building a non-web application.');
  }

  static String _normalize(String url) {
    final uri = Uri.parse(url);
    if (!uri.isAbsolute) {
      throw FormatException('API base URL must be absolute after resolution.', url);
    }

    return uri.toString().endsWith('/') ? uri.toString() : '${uri.toString()}/';
  }
}