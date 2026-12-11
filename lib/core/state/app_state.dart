import 'package:flutter/widgets.dart';

import 'package:vco_network/models/activity.dart';

/// Vai trò người dùng trong Volunteer Connect.
enum UserRole { volunteer, organization, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.volunteer => 'Tình nguyện viên',
    UserRole.organization => 'Đại diện tổ chức',
    UserRole.admin => 'Quản trị viên',
  };

  bool get canPost => this == UserRole.organization || this == UserRole.admin;
  bool get canModerate => this == UserRole.admin;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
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

/// Tài khoản demo. Trong bản thật, mật khẩu phải do Supabase Auth quản lý,
/// không lưu trong mã nguồn phía client.
const demoUsers = <AppUser>[
  AppUser(
    id: 'u-vol',
    name: 'Minh Anh',
    email: 'volunteer@vc.vn',
    password: '123456',
    role: UserRole.volunteer,
    //volunteer_team: 'VITs',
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
/// Bản MVP lưu dữ liệu trong bộ nhớ để có thể chạy demo và kiểm thử mà không
/// cần backend. Khi tích hợp Supabase, thay phần đọc/ghi trong lớp này bằng
/// repository gọi API; giao diện không cần thay đổi.
class AppState extends ChangeNotifier {
  AppState._();

  factory AppState.seeded() {
    final state = AppState._();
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

  final List<AppUser> _users = [];
  final List<Activity> _activities = [];
  final Map<String, Set<String>> _likes = {};
  final Map<String, Set<String>> _votes = {};
  final Map<String, Set<String>> _saved = {};
  final List<Report> _reports = [];
  final List<TeamMember> _teamMembers = [];
  final Map<String, bool> _orgVerification = {};

  AppUser? _currentUser;
  int _activitySeq = 100;
  int _reportSeq = 100;
  int _memberSeq = 100;
  int _userSeq = 100;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  List<AppUser> get users => List.unmodifiable(_users);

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
    notifyListeners();
    return report;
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
