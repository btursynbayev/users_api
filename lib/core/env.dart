import 'package:flutter/foundation.dart';

/// Build-time environment values live here and nowhere else.
abstract final class Env {
  static const _host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  static String _runtimeHost = _host;
  static String get host => _runtimeHost;

  /// Runtime overrides exist only in debug builds and are never compiled into release.
  static void setDebugHost(String value) {
    if (kDebugMode) _runtimeHost = value.trim().isEmpty ? _host : value.trim();
  }
}
