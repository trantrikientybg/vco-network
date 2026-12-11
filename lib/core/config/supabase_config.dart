import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Cấu hình kết nối Supabase.
///
/// Ưu tiên đọc từ `--dart-define` (`String.fromEnvironment`) để hỗ trợ build CI/CD
/// (như Vercel) không cần file `.env`, sau đó mới fallback sang `flutter_dotenv`.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get url {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (!dotenv.isInitialized) return '';
    return (dotenv.env['SUPABASE_URL'] ?? '').trim();
  }

  static String get anonKey {
    if (_envAnonKey.isNotEmpty) return _envAnonKey;
    if (!dotenv.isInitialized) return '';
    return (dotenv.env['SUPABASE_ANON_KEY'] ?? '').trim();
  }

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
