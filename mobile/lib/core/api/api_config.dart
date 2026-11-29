import 'package:flutter/foundation.dart';

/// Resolves the API base URL per runtime target without hard-coding production hosts.
abstract final class ApiConfig {
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (kIsWeb) return 'http://localhost:8080';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8080',
      TargetPlatform.iOS => 'http://localhost:8080',
      _ => 'http://localhost:8080',
    };
  }
}
