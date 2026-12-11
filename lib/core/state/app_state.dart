import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/services/auth_service.dart';
import 'package:vco_network/services/opportunity_service.dart';
import 'package:vco_network/services/organization_service.dart';

/// Vai trò người dùng trong Volunteer Connect.
enum UserRole { volunteer, organization, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.volunteer => 'Tình nguyện viên',
    UserRole.organization => 'Đại diện tổ chức',
    UserRole.admin => 'Quản trị viên',
  };

  String get dbValue => name;

  bool get canPost => this == UserRole.organization || this == UserRole.admin;
  bool get canModerate => this == UserRole.admin;
}

UserRole userRoleFromString(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'admin':
      return UserRole.admin;
    case 'organization':
      return UserRole.organization;
    case 'volunteer':
    default:
      return UserRole.volunteer;
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.password = '',
    required this.role,
    this.organization,
    this.university,
    this.bio = '',
    this.skills = const [],
  });

  final String id, name, email;
  final String password;
  final UserRole role;
  final String? organization;
  final String? university;
  final String bio;
  final List<String> skills;

  factory AppUser.fromProfileMap(Map<String, dynamic> map) {
    final rawSkills = map['skills'];
    final parsedSkills = rawSkills is List
        ? rawSkills
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final rawUni = map['university']?.toString().trim();
    final rawOrg = map['organization']?.toString().trim();
    return AppUser(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      role: userRoleFromString(map['role']?.toString()),
      organization: (rawOrg != null && rawOrg.isNotEmpty) ? rawOrg : null,
      university: (rawUni != null && rawUni.isNotEmpty) ? rawUni : null,
      bio: (map['bio'] ?? '').toString(),
      skills: parsedSkills,
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? password,
    UserRole? role,
    String? organization,
    String? university,
    String? bio,
    List<String>? skills,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      organization: organization ?? this.organization,
      university: university ?? this.university,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
    );
  }
}

enum ReportStatus { open, resolved, dismissed }

extension ReportStatusX on ReportStatus {
  String get label => switch (this) {
    ReportStatus.open => 'Chờ xử lý',
    ReportStatus.resolved => 'Đã xử lý',
    ReportStatus.dismissed => 'Đã bỏ qua',
  };
}

class Report {
  const Report({
    required this.id,
    required this.activityId,
    required this.reporterId,
    required this.reporterName,
    required this.reason,
    required this.createdAt,
    this.status = ReportStatus.open,
  });

  final String id, activityId, reporterId, reporterName, reason;
  final DateTime createdAt;
  final ReportStatus status;

  Report copyWith({ReportStatus? status}) => Report(
    id: id,
    activityId: activityId,
    reporterId: reporterId,
    reporterName: reporterName,
    reason: reason,
    createdAt: createdAt,
    status: status ?? this.status,
  );
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.initials,
    this.email = '',
  });

  final String id, name, role, initials, email;

  TeamMember copyWith({String? name, String? role, String? email}) =>
      TeamMember(
        id: id,
        name: name ?? this.name,
        role: role ?? this.role,
        initials: initials,
        email: email ?? this.email,
      );
}

/// Tài khoản demo chỉ dùng cho chế độ test offline (`AppState.seeded()`).
const demoUsers = <AppUser>[
  AppUser(
    id: 'u-vol',
    name: 'Minh Anh',
    email: 'volunteer@vc.vn',
    password: '123456',
    role: UserRole.volunteer,
    university: 'Đại học Bách khoa Hà Nội',
    bio: 'Thích các hoạt động giáo dục và môi trường.',
    skills: ['Thiết kế', 'Truyền thông'],
  ),
  AppUser(
    id: 'u-vol2',
    name: 'Gia Hải',
    email: 'haisvtn@vc.vn',
    password: '123456',
    role: UserRole.volunteer,
    university: 'Đại học Bách khoa Hà Nội',
    bio: 'Năng động - tự tin - sáng tạo.',
    skills: ['Truyền thông', 'Quản lí', 'Âm nhạc'],
  ),
  AppUser(
    id: 'u-org',
    name: 'Trần Khánh',
    email: 'org@vc.vn',
    password: '123456',
    role: UserRole.organization,
    organization: 'Sài Gòn Xanh',
    bio: 'Điều phối các hoạt động bảo vệ môi trường.',
  ),
  AppUser(
    id: 'u-org2',
    name: 'Ngọc Hà',
    email: 'hust@vc.vn',
    password: '123456',
    role: UserRole.organization,
    organization: 'CLB Sinh viên HUST',
    bio: 'CLB tình nguyện của sinh viên Bách khoa.',
  ),
  AppUser(
    id: 'u-org3',
    name: 'Quốc Bảo',
    email: 'hsv@vc.vn',
    password: '123456',
    role: UserRole.organization,
    organization: 'Hội Sinh viên Hà Nội',
    bio: 'Kết nối sinh viên với các hoạt động cộng đồng.',
  ),
  AppUser(
    id: 'u-admin',
    name: 'Ban điều hành',
    email: 'admin@vc.vn',
    password: '123456',
    role: UserRole.admin,
    bio: 'Đội ngũ vận hành Volunteer Connect.',
  ),
];

/// Kho trạng thái dùng chung cho toàn ứng dụng.
///
/// Hỗ trợ 2 chế độ:
/// - `AppState.supabase()`: kết nối Supabase thật (Auth, Opportunities, Saved, Reports, Organizations).
/// - `AppState.seeded()`: dữ liệu mẫu offline phục vụ unit/widget test.
class AppState extends ChangeNotifier {
  AppState._({
    required bool useSupabase,
    AuthService? authService,
    OpportunityService? opportunityService,
    OrganizationService? organizationService,
  }) : _useSupabase = useSupabase,
       _authService = authService,
       _opportunityService = opportunityService,
       _organizationService = organizationService;

  factory AppState.supabase({
    AuthService? authService,
    OpportunityService? opportunityService,
    OrganizationService? organizationService,
  }) {
    final state = AppState._(
      useSupabase: true,
      authService: authService ?? AuthService(),
      opportunityService: opportunityService ?? OpportunityService(),
      organizationService: organizationService ?? OrganizationService(),
    );
    state._categories.addAll(kCategories);
    state._subscribeAuthChanges();
    return state;
  }

  factory AppState.seeded() {
    final state = AppState._(useSupabase: false);
    state._categories.addAll(kCategories);
    state._users.addAll(demoUsers);
    state._activities.addAll(mockActivities);
    state._teamMembers.addAll(const [
      TeamMember(
        id: 'tm1',
        name: 'Minh Anh',
        role: 'Trưởng nhóm',
        initials: 'MA',
        email: 'volunteer@vc.vn',
      ),
      TeamMember(
        id: 'tm2',
        name: 'Hoàng Quân',
        role: 'Điều phối',
        initials: 'HQ',
        email: 'quan@vc.vn',
      ),
      TeamMember(
        id: 'tm3',
        name: 'Thảo Linh',
        role: 'Tình nguyện viên',
        initials: 'TL',
        email: 'linh@vc.vn',
      ),
      TeamMember(
        id: 'tm4',
        name: 'Gia Hân',
        role: 'Truyền thông',
        initials: 'GH',
        email: 'han@vc.vn',
      ),
    ]);
    state._seedReactions();
    state._reports.addAll([
      Report(
        id: 'r1',
        activityId: 'a3',
        reporterId: 'seed-report-1',
        reporterName: 'Người dùng ẩn danh',
        reason: 'Thời gian và địa điểm chưa rõ ràng.',
        createdAt: DateTime(2026, 6, 9, 8, 30),
      ),
      Report(
        id: 'r2',
        activityId: 'a1',
        reporterId: 'seed-report-2',
        reporterName: 'Hoàng Nam',
        reason: 'Nghi ngờ nội dung trùng với bài đăng khác.',
        createdAt: DateTime(2026, 6, 9, 15, 10),
      ),
    ]);
    for (final name in state.organizations) {
      state._orgVerification[name] = true;
    }
    return state;
  }

  final bool _useSupabase;
  final AuthService? _authService;
  final OpportunityService? _opportunityService;
  final OrganizationService? _organizationService;
  StreamSubscription<sb.AuthState>? _authSub;

  final List<String> _categories = [];
  final List<AppUser> _users = [];
  final List<Activity> _activities = [];
  final Map<String, Set<String>> _likes = {};
  final Map<String, Set<String>> _votes = {};
  final Map<String, Set<String>> _saved = {};
  final Set<String> _reportedIds = {};
  final List<Report> _reports = [];
  final List<TeamMember> _teamMembers = [];
  final Map<String, bool> _orgVerification = {};

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  int _activitySeq = 100;
  int _reportSeq = 100;
  int _memberSeq = 100;
  int _userSeq = 100;

  bool get isSupabaseMode => _useSupabase;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  List<AppUser> get users => List.unmodifiable(_users);

  List<String> get categories => List.unmodifiable(_categories);

  List<String> get availableLocations {
    final set = <String>{};
    for (final a in publishedActivities) {
      final loc = a.location.trim();
      if (loc.isNotEmpty) set.add(loc);
    }
    final sorted = set.toList()..sort();
    return ['Tất cả', ...sorted];
  }

  List<Activity> get activities => List.unmodifiable(_activities);
  List<Activity> get publishedActivities => _activities
      .where((a) => a.status == PostStatus.published)
      .toList(growable: false);
  List<Activity> get pendingActivities => _activities
      .where((a) => a.status == PostStatus.pending)
      .toList(growable: false);
  List<Activity> get rejectedActivities => _activities
      .where((a) => a.status == PostStatus.rejected)
      .toList(growable: false);

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _subscribeAuthChanges() {
    final auth = _authService;
    if (!_useSupabase || auth == null) return;
    _authSub = auth.onAuthStateChange.listen(
      (event) async {
        if (event.event == sb.AuthChangeEvent.signedOut) {
          _currentUser = null;
          _reportedIds.clear();
          notifyListeners();
          return;
        }
        if (event.event == sb.AuthChangeEvent.signedIn ||
            event.event == sb.AuthChangeEvent.tokenRefreshed ||
            event.event == sb.AuthChangeEvent.userUpdated) {
          await _syncCurrentUserFromSupabase();
          await _loadUserScopedData();
          notifyListeners();
        }
      },
      onError: (_) {
        // Bỏ qua lỗi refresh token khi mất mạng; dữ liệu hiện tại vẫn giữ nguyên.
      },
    );
  }

  /// Khởi tạo dữ liệu thật từ Supabase khi mở app.
  Future<void> initialize() => refresh();

  /// Tải lại toàn bộ dữ liệu từ Supabase (session, categories, opportunities, saved).
  Future<void> refresh() async {
    if (!_useSupabase) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _syncCurrentUserFromSupabase();

      final oppService = _opportunityService!;
      final results = await Future.wait<Object?>([
        oppService.fetchCategories(),
        oppService.fetchOpportunities(),
      ]);

      final fetchedCategories = results[0] as List<String>;
      _categories
        ..clear()
        ..add('Tất cả')
        ..addAll(
          fetchedCategories.isNotEmpty
              ? fetchedCategories
              : kCategories.where((c) => c != 'Tất cả'),
        );

      final fetchedOpportunities = results[1] as List<Activity>;
      _activities
        ..clear()
        ..addAll(fetchedOpportunities);

      for (final a in _activities) {
        if (a.org.isNotEmpty) {
          _orgVerification[a.org] = a.verified;
        }
      }

      await _loadUserScopedData();
    } on sb.PostgrestException catch (e) {
      debugPrint('Supabase PostgrestException (${e.code}): ${e.message}');
      if (e.code == '42501') {
        _errorMessage =
            'Không có quyền truy cập dữ liệu (${e.message}). Hãy kiểm tra GRANT quyền và RLS trên Supabase.';
      } else {
        _errorMessage = 'Lỗi máy chủ Supabase (${e.code ?? 'DB'}): ${e.message}';
      }
    } catch (e) {
      debugPrint('Supabase refresh error: $e');
      _errorMessage =
          'Không thể tải dữ liệu từ máy chủ. Vui lòng kiểm tra kết nối mạng và thử lại.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncCurrentUserFromSupabase() async {
    final auth = _authService;
    if (!_useSupabase || auth == null) return;
    if (auth.currentAuthUser == null) {
      _currentUser = null;
      return;
    }
    try {
      final map = await auth.fetchCurrentProfile();
      _currentUser = map != null ? AppUser.fromProfileMap(map) : null;
    } catch (_) {
      final u = auth.currentAuthUser;
      if (u != null) {
        final meta = u.userMetadata ?? const <String, dynamic>{};
        _currentUser = AppUser(
          id: u.id,
          name: (meta['name'] ?? u.email ?? '').toString(),
          email: u.email ?? '',
          role: userRoleFromString(meta['role']?.toString()),
          organization: meta['organization']?.toString(),
        );
      }
    }
  }

  Future<void> _loadUserScopedData() async {
    final user = _currentUser;
    final oppService = _opportunityService;
    if (!_useSupabase || user == null || oppService == null) return;
    try {
      final savedIds = await oppService.fetchSavedOpportunityIds(user.id);
      _saved[user.id] = savedIds;
    } catch (_) {
      // Giữ trạng thái lưu hiện tại nếu lỗi mạng tạm thời.
    }
    try {
      final reportedIds = await oppService.fetchReportedOpportunityIds(user.id);
      _reportedIds
        ..clear()
        ..addAll(reportedIds);
    } catch (_) {
      // RLS có thể giới hạn SELECT reports tùy cấu hình; không chặn luồng chính.
    }
  }

  Activity? activityById(String id) {
    for (final activity in _activities) {
      if (activity.id == id) return activity;
    }
    return null;
  }

  bool canManage(Activity activity) {
    final user = _currentUser;
    if (user == null) return false;
    if (user.role == UserRole.admin) return true;
    if (activity.ownerId == user.id) return true;
    return user.role == UserRole.organization &&
        user.organization != null &&
        user.organization == activity.org;
  }

  bool canPost() => _currentUser?.role.canPost ?? false;

  List<Activity> get myActivities {
    final user = _currentUser;
    if (user == null) return const [];
    return _activities
        .where(
          (a) =>
              a.ownerId == user.id ||
              (user.organization != null && a.org == user.organization),
        )
        .toList(growable: false);
  }

  // ------------------------- Xác thực -------------------------

  /// Đăng nhập bất đồng bộ (dùng Supabase Auth khi ở chế độ live, fallback local khi test offline).
  Future<String?> loginAsync({
    required String email,
    required String password,
  }) async {
    if (!_useSupabase) {
      return login(email: email, password: password);
    }
    try {
      await _authService!.signIn(email: email, password: password);
      await _syncCurrentUserFromSupabase();
      await _loadUserScopedData();
      notifyListeners();
      return null;
    } catch (e) {
      return AuthService.formatAuthError(e);
    }
  }

  /// Đăng ký bất đồng bộ (dùng Supabase Auth khi ở chế độ live, fallback local khi test offline).
  Future<String?> registerAsync({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? organization,
  }) async {
    if (!_useSupabase) {
      return register(
        name: name,
        email: email,
        password: password,
        role: role,
        organization: organization,
      );
    }
    final normalized = email.trim().toLowerCase();
    if (name.trim().length < 2) return 'Vui lòng nhập họ tên.';
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return 'Email không hợp lệ.';
    }
    if (password.length < 6) return 'Mật khẩu cần ít nhất 6 ký tự.';
    if (role == UserRole.admin) {
      return 'Không thể tự đăng ký tài khoản quản trị.';
    }
    if (role == UserRole.organization &&
        (organization == null || organization.trim().isEmpty)) {
      return 'Vui lòng nhập tên tổ chức.';
    }

    try {
      final response = await _authService!.signUp(
        email: normalized,
        password: password,
        name: name.trim(),
        role: role.dbValue,
        organizationName: organization,
      );
      if (response.session == null) {
        return 'Đăng ký thành công. Vui lòng kiểm tra email để xác nhận tài khoản trước khi đăng nhập.';
      }
      await _syncCurrentUserFromSupabase();
      await _loadUserScopedData();
      notifyListeners();
      return null;
    } catch (e) {
      return AuthService.formatAuthError(e);
    }
  }

  Future<void> logoutAsync() async {
    if (_useSupabase && _authService != null) {
      try {
        await _authService.signOut();
      } catch (_) {}
    }
    _currentUser = null;
    _reportedIds.clear();
    notifyListeners();
  }

  Future<String?> updateProfileAsync({
    String? name,
    String? organization,
    String? university,
    String? bio,
    List<String>? skills,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Bạn chưa đăng nhập.';

    if (!_useSupabase) {
      updateProfile(
        name: name,
        organization: organization,
        university: university,
        bio: bio,
        skills: skills,
      );
      return null;
    }

    try {
      await _authService!.updateProfile(
        userId: user.id,
        name: name,
        university: university,
        bio: bio,
        skills: skills,
      );
      _currentUser = user.copyWith(
        name: name,
        organization: organization,
        university: university,
        bio: bio,
        skills: skills,
      );
      notifyListeners();
      return null;
    } catch (e) {
      return AuthService.formatAuthError(e);
    }
  }

  String? login({required String email, required String password}) {
    final normalized = email.trim().toLowerCase();
    AppUser? found;
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized) {
        found = user;
        break;
      }
    }
    if (found == null || found.password != password) {
      return 'Email hoặc mật khẩu không đúng.';
    }
    _currentUser = found;
    notifyListeners();
    return null;
  }

  String? register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? organization,
  }) {
    final normalized = email.trim().toLowerCase();
    if (name.trim().length < 2) return 'Vui lòng nhập họ tên.';
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return 'Email không hợp lệ.';
    }
    if (password.length < 6) return 'Mật khẩu cần ít nhất 6 ký tự.';
    if (role == UserRole.admin) {
      return 'Không thể tự đăng ký tài khoản quản trị.';
    }
    if (_users.any((u) => u.email.toLowerCase() == normalized)) {
      return 'Email này đã được sử dụng.';
    }
    if (role == UserRole.organization &&
        (organization == null || organization.trim().isEmpty)) {
      return 'Vui lòng nhập tên tổ chức.';
    }
    final user = AppUser(
      id: 'u${_userSeq++}',
      name: name.trim(),
      email: normalized,
      password: password,
      role: role,
      organization: role == UserRole.organization ? organization!.trim() : null,
    );
    _users.add(user);
    _currentUser = user;
    if (user.organization != null) {
      _orgVerification[user.organization!] = false;
    }
    notifyListeners();
    return null;
  }

  void logout() {
    if (_useSupabase) {
      unawaited(logoutAsync());
      return;
    }
    _currentUser = null;
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? organization,
    String? university,
    String? bio,
    List<String>? skills,
  }) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name,
      organization: organization,
      university: university,
      bio: bio,
      skills: skills,
    );
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index >= 0) _users[index] = updated;
    _currentUser = updated;
    notifyListeners();
  }

  // ------------------------- Bài đăng -------------------------

  String nextActivityId() => 'p${_activitySeq++}';

  /// Lưu bài mới hoặc cập nhật bài đã có.
  /// [publishNow] chỉ nên dùng khi quản trị viên tạo/sửa bài.
  void saveActivity(Activity activity, {bool publishNow = false}) {
    final user = _currentUser;
    if (user == null) return;
    final status = publishNow ? PostStatus.published : PostStatus.pending;
    final updated = activity.copyWith(
      status: status,
      rejectionReason: null,
      clearRejectionReason: true,
    );
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index >= 0) {
      _activities[index] = updated;
    } else {
      _activities.add(updated);
    }
    notifyListeners();
  }

  void submitForReview(String id) {
    final activity = activityById(id);
    if (activity == null) return;
    updateActivity(
      activity.copyWith(status: PostStatus.pending, clearRejectionReason: true),
    );
  }

  void approveActivity(String id) {
    if (!isAdmin) return;
    final activity = activityById(id);
    if (activity == null) return;
    updateActivity(
      activity.copyWith(
        status: PostStatus.published,
        clearRejectionReason: true,
      ),
    );
  }

  void rejectActivity(String id, String reason) {
    if (!isAdmin) return;
    final activity = activityById(id);
    if (activity == null) return;
    updateActivity(
      activity.copyWith(
        status: PostStatus.rejected,
        rejectionReason: reason.trim().isEmpty
            ? 'Không đạt yêu cầu kiểm duyệt.'
            : reason.trim(),
      ),
    );
  }

  void closeActivity(String id) {
    if (!isAdmin) return;
    final activity = activityById(id);
    if (activity == null) return;
    updateActivity(activity.copyWith(status: PostStatus.closed));
  }

  void reopenActivity(String id) {
    if (!isAdmin) return;
    final activity = activityById(id);
    if (activity == null) return;
    updateActivity(
      activity.copyWith(
        status: PostStatus.published,
        clearRejectionReason: true,
      ),
    );
  }

  void deleteActivity(String id) {
    final activity = activityById(id);
    if (activity == null || !canManage(activity)) return;
    _activities.removeWhere((a) => a.id == id);
    _likes.remove(id);
    _votes.remove(id);
    for (final saved in _saved.values) {
      saved.remove(id);
    }
    _reports.removeWhere((r) => r.activityId == id);
    notifyListeners();
  }

  void updateActivity(Activity activity) {
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index < 0) return;
    _activities[index] = activity;
    notifyListeners();
  }

  // ------------------------- Tương tác -------------------------

  int likeCount(String activityId) => _likes[activityId]?.length ?? 0;
  int voteCount(String activityId) => _votes[activityId]?.length ?? 0;

  bool isLiked(String activityId) =>
      _currentUser != null &&
      (_likes[activityId]?.contains(_currentUser!.id) ?? false);

  bool isVoted(String activityId) =>
      _currentUser != null &&
      (_votes[activityId]?.contains(_currentUser!.id) ?? false);

  bool isSaved(String activityId) =>
      _currentUser != null &&
      (_saved[_currentUser!.id]?.contains(activityId) ?? false);

  /// Trả về false nếu chưa đăng nhập.
  bool toggleLike(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _likes.putIfAbsent(activityId, () => <String>{});
    set.contains(user.id) ? set.remove(user.id) : set.add(user.id);
    notifyListeners();
    return true;
  }

  /// Trả về false nếu chưa đăng nhập.
  bool toggleVote(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _votes.putIfAbsent(activityId, () => <String>{});
    set.contains(user.id) ? set.remove(user.id) : set.add(user.id);
    notifyListeners();
    return true;
  }

  /// Trả về false nếu chưa đăng nhập.
  bool toggleSave(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _saved.putIfAbsent(user.id, () => <String>{});
    set.contains(activityId) ? set.remove(activityId) : set.add(activityId);
    notifyListeners();
    return true;
  }

  /// Lưu / bỏ lưu hoạt động có đồng bộ bảng `saved_opportunities` trên Supabase.
  /// Trả về `null` nếu thành công, hoặc thông báo lỗi nếu thất bại.
  Future<String?> toggleSaveAsync(String activityId) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để lưu hoạt động.';
    final currentlySaved = isSaved(activityId);
    final set = _saved.putIfAbsent(user.id, () => <String>{});

    // Cập nhật lạc quan (optimistic update)
    if (currentlySaved) {
      set.remove(activityId);
    } else {
      set.add(activityId);
    }
    notifyListeners();

    if (!_useSupabase) return null;

    try {
      await _opportunityService!.toggleSavedOpportunity(
        userId: user.id,
        opportunityId: activityId,
        currentlySaved: currentlySaved,
      );
      return null;
    } catch (_) {
      // Rollback nếu ghi Supabase thất bại
      if (currentlySaved) {
        set.add(activityId);
      } else {
        set.remove(activityId);
      }
      notifyListeners();
      return 'Không thể cập nhật mục đã lưu. Vui lòng thử lại.';
    }
  }

  List<Activity> get savedActivities {
    final user = _currentUser;
    if (user == null) return const [];
    final ids = _saved[user.id] ?? const <String>{};
    return _activities.where((a) => ids.contains(a.id)).toList(growable: false);
  }

  int get myLikeCount {
    final user = _currentUser;
    if (user == null) return 0;
    var count = 0;
    for (final set in _likes.values) {
      if (set.contains(user.id)) count++;
    }
    return count;
  }

  int get myVoteCount {
    final user = _currentUser;
    if (user == null) return 0;
    var count = 0;
    for (final set in _votes.values) {
      if (set.contains(user.id)) count++;
    }
    return count;
  }

  // ------------------------- Báo cáo -------------------------

  List<Report> get reports => List.unmodifiable(_reports);
  List<Report> get openReports => _reports
      .where((r) => r.status == ReportStatus.open)
      .toList(growable: false);

  bool hasReported(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    if (_reportedIds.contains(activityId)) return true;
    return _reports.any(
      (r) =>
          r.activityId == activityId &&
          r.reporterId == user.id &&
          r.status == ReportStatus.open,
    );
  }

  Report? addReport(String activityId, String reason) {
    final user = _currentUser;
    if (user == null || reason.trim().length < 5) return null;
    if (hasReported(activityId)) return null;
    final report = Report(
      id: 'r${_reportSeq++}',
      activityId: activityId,
      reporterId: user.id,
      reporterName: user.name,
      reason: reason.trim(),
      createdAt: DateTime.now(),
    );
    _reports.add(report);
    _reportedIds.add(activityId);
    notifyListeners();
    return report;
  }

  /// Gửi báo cáo vào Supabase `reports` (hoặc local khi test offline).
  /// Trả về `null` nếu thành công, hoặc chuỗi lỗi tiếng Việt.
  Future<String?> submitReportAsync(String activityId, String reason) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để gửi báo cáo.';
    if (reason.trim().length < 5) {
      return 'Vui lòng mô tả ít nhất 5 ký tự.';
    }
    if (hasReported(activityId)) {
      return 'Bạn đã báo cáo hoạt động này rồi.';
    }

    if (!_useSupabase) {
      addReport(activityId, reason);
      return null;
    }

    try {
      await _opportunityService!.submitReport(
        opportunityId: activityId,
        reporterId: user.id,
        reporterName: user.name.isNotEmpty ? user.name : user.email,
        reason: reason,
      );
      _reportedIds.add(activityId);
      notifyListeners();
      return null;
    } on OpportunityServiceException catch (e) {
      if (e.message.contains('đã báo cáo')) {
        _reportedIds.add(activityId);
        notifyListeners();
      }
      return e.message;
    } catch (_) {
      return 'Không thể gửi báo cáo. Vui lòng thử lại.';
    }
  }

  void resolveReport(String reportId) {
    if (!isAdmin) return;
    _setReportStatus(reportId, ReportStatus.resolved);
  }

  void dismissReport(String reportId) {
    if (!isAdmin) return;
    _setReportStatus(reportId, ReportStatus.dismissed);
  }

  void _setReportStatus(String reportId, ReportStatus status) {
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index < 0) return;
    _reports[index] = _reports[index].copyWith(status: status);
    notifyListeners();
  }

  // ------------------------- Tổ chức -------------------------

  /// Tải thông tin chi tiết tổ chức và danh sách hoạt động công khai của tổ chức đó.
  Future<({Organization? organization, List<Activity> activities})>
  fetchOrganizationDetail(
    String organizationId, {
    Organization? fallbackOrganization,
    String? fallbackOrgName,
  }) async {
    if (_useSupabase &&
        _organizationService != null &&
        organizationId.trim().isNotEmpty) {
      final results = await Future.wait<Object?>([
        _organizationService.fetchOrganizationById(organizationId),
        _organizationService.fetchPublishedOpportunities(organizationId),
      ]);
      final org = (results[0] as Organization?) ?? fallbackOrganization;
      final acts = results[1] as List<Activity>;
      return (organization: org, activities: acts);
    }

    Organization? org = fallbackOrganization;
    if (org == null) {
      for (final item in mockOrganizations) {
        if ((organizationId.isNotEmpty && item.id == organizationId) ||
            (fallbackOrgName != null && item.name == fallbackOrgName)) {
          org = item;
          break;
        }
      }
    }
    if (org == null && fallbackOrgName != null && fallbackOrgName.isNotEmpty) {
      org = Organization(
        id: organizationId,
        name: fallbackOrgName,
        verificationStatus: isOrganizationVerified(fallbackOrgName)
            ? VerificationStatus.verified
            : VerificationStatus.pending,
      );
    }

    final acts = publishedActivities
        .where(
          (a) =>
              (organizationId.isNotEmpty &&
                  a.organizationId == organizationId) ||
              (org != null && a.org == org.name),
        )
        .toList(growable: false);
    return (organization: org, activities: acts);
  }

  List<String> get organizations {
    final names = <String>{};
    for (final activity in _activities) {
      names.add(activity.org);
    }
    for (final user in _users) {
      if (user.organization != null) names.add(user.organization!);
    }
    final list = names.toList()..sort();
    return list;
  }

  bool isOrganizationVerified(String organization) {
    if (_orgVerification.containsKey(organization)) {
      return _orgVerification[organization]!;
    }
    for (final activity in _activities) {
      if (activity.org == organization) return activity.verified;
    }
    return false;
  }

  void setOrganizationVerified(String organization, bool verified) {
    if (!isAdmin) return;
    _orgVerification[organization] = verified;
    for (var i = 0; i < _activities.length; i++) {
      if (_activities[i].org == organization) {
        _activities[i] = _activities[i].copyWith(verified: verified);
      }
    }
    notifyListeners();
  }

  // ------------------------- Đội vận hành -------------------------

  List<TeamMember> get teamMembers => List.unmodifiable(_teamMembers);

  void addTeamMember({
    required String name,
    required String role,
    String email = '',
  }) {
    final trimmed = name.trim();
    if (!isAdmin || trimmed.isEmpty) return;
    _teamMembers.add(
      TeamMember(
        id: 'tm${_memberSeq++}',
        name: trimmed,
        role: role,
        initials: _initialsFor(trimmed),
        email: email.trim(),
      ),
    );
    notifyListeners();
  }

  void updateTeamMemberRole(String memberId, String role) {
    if (!isAdmin) return;
    final index = _teamMembers.indexWhere((m) => m.id == memberId);
    if (index < 0) return;
    _teamMembers[index] = _teamMembers[index].copyWith(role: role);
    notifyListeners();
  }

  void removeTeamMember(String memberId) {
    if (!isAdmin) return;
    _teamMembers.removeWhere((m) => m.id == memberId);
    notifyListeners();
  }

  // ------------------------- Thống kê -------------------------

  int get totalLikeCount =>
      _likes.values.fold(0, (sum, set) => sum + set.length);
  int get totalVoteCount =>
      _votes.values.fold(0, (sum, set) => sum + set.length);
  int get pendingCount => pendingActivities.length;
  int get publicCount => publishedActivities.length;
  int get rejectedCount => rejectedActivities.length;
  int get closedCount =>
      _activities.where((a) => a.status == PostStatus.closed).length;
  int get openReportCount => openReports.length;

  // ------------------------- Dữ liệu mẫu -------------------------

  void _seedReactions() {
    void seed(String id, {required int likes, required int votes}) {
      _likes[id] = {for (var i = 0; i < likes; i++) 'seed-like-$id-$i'};
      _votes[id] = {for (var i = 0; i < votes; i++) 'seed-vote-$id-$i'};
    }

    seed('a1', likes: 12, votes: 4);
    seed('a2', likes: 8, votes: 3);
    seed('a3', likes: 5, votes: 2);
    seed('a4', likes: 1, votes: 0);
  }

  static String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Cung cấp [AppState] cho toàn bộ cây widget và tự động rebuild khi có thay đổi.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope chưa được đặt phía trên widget này.');
    return scope!.notifier!;
  }
}
