import 'package:supabase_flutter/supabase_flutter.dart';

/// Tầng giao tiếp Supabase Auth và bảng `public.users`.
class AuthService {
  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User? get currentAuthUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? organizationName,
  }) async {
    final normalizedRole = role == 'organization' ? 'organization' : 'volunteer';
    return _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: {
        'name': name.trim(),
        'role': normalizedRole,
        if (organizationName != null && organizationName.trim().isNotEmpty)
          'organization': organizationName.trim(),
      },
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Lấy hồ sơ người dùng hiện tại từ bảng `public.users`.
  /// Nếu user có vai trò `organization`, kèm thêm tên tổ chức thuộc sở hữu (nếu có).
  Future<Map<String, dynamic>?> fetchCurrentProfile() async {
    final authUser = currentAuthUser;
    if (authUser == null) return null;

    final row = await _client
        .from('users')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    final metadata = authUser.userMetadata ?? const <String, dynamic>{};
    final profile = <String, dynamic>{
      'id': authUser.id,
      'email': authUser.email ?? '',
      'name': (row?['name'] ?? metadata['name'] ?? authUser.email ?? '')
          .toString(),
      'role': (row?['role'] ?? metadata['role'] ?? 'volunteer').toString(),
      'university': row?['university']?.toString(),
      'bio': (row?['bio'] ?? '').toString(),
      'skills': row?['skills'] is List ? row!['skills'] : const <dynamic>[],
      'organization': metadata['organization']?.toString(),
    };

    if (profile['role'] == 'organization') {
      try {
        final orgRow = await _client
            .from('organizations')
            .select('name')
            .eq('owner_id', authUser.id)
            .limit(1)
            .maybeSingle();
        if (orgRow != null && orgRow['name'] != null) {
          profile['organization'] = orgRow['name'].toString();
        }
      } catch (_) {
        // Bỏ qua nếu chưa có bản ghi organizations cho tài khoản này.
      }
    }

    return profile;
  }

  Future<void> updateProfile({
    required String userId,
    String? name,
    String? university,
    String? bio,
    List<String>? skills,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name.trim();
    if (university != null) updates['university'] = university.trim();
    if (bio != null) updates['bio'] = bio.trim();
    if (skills != null) updates['skills'] = skills;
    if (updates.isEmpty) return;

    await _client.from('users').update(updates).eq('id', userId);
  }

  /// Chuyển lỗi từ Supabase Auth sang thông báo tiếng Việt thân thiện.
  static String formatAuthError(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid credentials')) {
        return 'Email hoặc mật khẩu không đúng.';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already exists') ||
          msg.contains('duplicate')) {
        return 'Email này đã được sử dụng.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Email chưa được xác nhận. Vui lòng kiểm tra hộp thư của bạn.';
      }
      if (msg.contains('password') && msg.contains('6')) {
        return 'Mật khẩu cần ít nhất 6 ký tự.';
      }
      if (msg.contains('rate limit') || msg.contains('too many requests')) {
        return 'Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút.';
      }
      return error.message;
    }
    if (error is PostgrestException) {
      return error.message;
    }
    return 'Không thể kết nối đến hệ thống xác thực. Vui lòng thử lại.';
  }
}
