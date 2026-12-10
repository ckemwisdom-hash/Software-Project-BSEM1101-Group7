import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stores and loads Supabase connection credentials.
/// Defaults to the configured project URL and publishable key, and supports
/// `--dart-define=SUPABASE_URL=...` / `SUPABASE_ANON_KEY=...` overrides as
/// well as runtime configuration saved via [SharedPreferences].
class SupabaseConfig {
  SupabaseConfig._();

  static const String _prefUrlKey = 'fcc_supabase_url';
  static const String _prefAnonKey = 'fcc_supabase_anon_key';
  static const String _prefDemoOverrideKey = 'fcc_force_demo_mode';

  static const String defaultUrl = 'https://ymdhzowlxfdgjtwhqdcz.supabase.co';
  static const String defaultAnonKey =
      'sb_publishable_8WZ8VVQpIUEEFxiuRVpjvw_k0b2SICg';

  static const String envUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: defaultUrl);
  static const String envAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: defaultAnonKey);

  static String _url = envUrl;
  static String _anonKey = envAnonKey;
  static bool _forceDemo = false;
  static bool _sdkInitialized = false;

  static String get url => _url;
  static String get anonKey => _anonKey;
  static bool get isConfigured =>
      !_forceDemo && _url.trim().isNotEmpty && _anonKey.trim().isNotEmpty;
  static bool get isSdkInitialized => _sdkInitialized;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _forceDemo = prefs.getBool(_prefDemoOverrideKey) ?? false;

    final savedUrl = (prefs.getString(_prefUrlKey) ?? '').trim();
    final savedKey = (prefs.getString(_prefAnonKey) ?? '').trim();

    _url = savedUrl.isNotEmpty ? savedUrl : envUrl.trim();
    _anonKey = savedKey.isNotEmpty ? savedKey : envAnonKey.trim();
  }

  static Future<void> save(String url, String anonKey) async {
    _url = url.trim();
    _anonKey = anonKey.trim();
    _forceDemo = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUrlKey, _url);
    await prefs.setString(_prefAnonKey, _anonKey);
    await prefs.setBool(_prefDemoOverrideKey, false);
  }

  static Future<void> setDemoOverride() async {
    _forceDemo = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefDemoOverrideKey, true);
  }

  static Future<void> clear() async {
    _url = envUrl.trim();
    _anonKey = envAnonKey.trim();
    _forceDemo = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefUrlKey);
    await prefs.remove(_prefAnonKey);
    await prefs.setBool(_prefDemoOverrideKey, true);
  }

  static Future<void> ensureInitialized() async {
    if (!isConfigured) return;
    if (_sdkInitialized) {
      await Supabase.instance.dispose();
      _sdkInitialized = false;
    }
    await Supabase.initialize(
      url: _url,
      publishableKey: _anonKey,
    );
    _sdkInitialized = true;
  }
}
