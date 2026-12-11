import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/models/team.dart';
import 'package:vco_network/services/auth_service.dart';
import 'package:vco_network/services/opportunity_service.dart';
import 'package:vco_network/services/organization_service.dart';
import 'package:vco_network/services/team_service.dart';

export 'package:vco_network/models/team.dart'
    show TeamData, TeamMember, TeamPlan;

/// Thông báo chuẩn khi người dùng chưa tham gia đội mà bấm nút Bóng đèn đề xuất.
const kNeedTeamToVoteMessage =
    'Bạn cần tạo hoặc tham gia một đội ở tab Đội của bạn để đề xuất hoạt động.';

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

  String get dbValue => name;
}

ReportStatus reportStatusFromString(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'resolved':
      return ReportStatus.resolved;
    case 'dismissed':
      return ReportStatus.dismissed;
    case 'open':
    default:
      return ReportStatus.open;
  }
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
    this.activityTitle,
  });

  final String id, activityId, reporterId, reporterName, reason;
  final DateTime createdAt;
  final ReportStatus status;
  final String? activityTitle;

  factory Report.fromJson(Map<String, dynamic> json) {
    String? title;
    final opp = json['opportunities'];
    if (opp is Map && opp['title'] != null) {
      title = opp['title'].toString();
    }
    return Report(
      id: (json['id'] ?? '').toString(),
      activityId: (json['opportunity_id'] ?? '').toString(),
      reporterId: (json['reporter_id'] ?? '').toString(),
      reporterName: (json['reporter_name'] ?? 'Người dùng').toString(),
      reason: (json['reason'] ?? '').toString(),
      status: reportStatusFromString(json['status']?.toString()),
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'].toString())?.toLocal() ??
                DateTime.now())
          : DateTime.now(),
      activityTitle: title,
    );
  }

  Report copyWith({ReportStatus? status, String? activityTitle}) => Report(
    id: id,
    activityId: activityId,
    reporterId: reporterId,
    reporterName: reporterName,
    reason: reason,
    createdAt: createdAt,
    status: status ?? this.status,
    activityTitle: activityTitle ?? this.activityTitle,
  );
}

/// Một hoạt động trong mục "Hoạt động dự định" của đội.
class PlannedTeamActivity {
  const PlannedTeamActivity({
    required this.activity,
    required this.isLeaderPicked,
    required this.voteCount,
    required this.memberCount,
    this.plan,
  });

  final Activity activity;
  final bool isLeaderPicked;
  final int voteCount;
  final int memberCount;
  final TeamPlan? plan;

  bool get isMajorityVoted => memberCount > 0 && voteCount * 2 > memberCount;

  String get reasonLabel {
    if (isLeaderPicked && isMajorityVoted) {
      return 'Trưởng nhóm đã chọn · Đạt $voteCount/$memberCount phiếu';
    }
    if (isLeaderPicked) return 'Trưởng nhóm đã chọn';
    return 'Đạt $voteCount/$memberCount thành viên bình chọn';
  }
}

/// Một hoạt động trong mục "Hoạt động đề xuất" của đội (voteCount > 0, chưa vào Dự định).
class RecommendedTeamActivity {
  const RecommendedTeamActivity({
    required this.activity,
    required this.voteCount,
    required this.memberCount,
  });

  final Activity activity;
  final int voteCount;
  final int memberCount;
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
/// - `AppState.supabase()`: kết nối Supabase thật (Luồng A, Luồng B, Team, Likes, Votes).
/// - `AppState.seeded()`: dữ liệu mẫu offline phục vụ unit/widget test.
class AppState extends ChangeNotifier {
  AppState._({
    required bool useSupabase,
    AuthService? authService,
    OpportunityService? opportunityService,
    OrganizationService? organizationService,
    TeamService? teamService,
  }) : _useSupabase = useSupabase,
       _authService = authService,
       _opportunityService = opportunityService,
       _organizationService = organizationService,
       _teamService = teamService;

  factory AppState.supabase({
    AuthService? authService,
    OpportunityService? opportunityService,
    OrganizationService? organizationService,
    TeamService? teamService,
  }) {
    final state = AppState._(
      useSupabase: true,
      authService: authService ?? AuthService(),
      opportunityService: opportunityService ?? OpportunityService(),
      organizationService: organizationService ?? OrganizationService(),
      teamService: teamService ?? TeamService(),
    );
    state._categories.addAll(kCategories);
    state._subscribeAuthChanges();
    return state;
  }

  factory AppState.seeded() {
    final state = AppState._(useSupabase: false);
    state._categories.addAll(kCategories);
    state._users.addAll(demoUsers);
    state._organizationList.addAll(mockOrganizations);
    state._activities.addAll(mockActivities);
    state._teamMembers.addAll([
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
    state._seedOfflineTeams();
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
    for (final org in state._organizationList) {
      state._orgVerification[org.name] = org.isVerified;
    }
    for (final name in state.organizations) {
      state._orgVerification.putIfAbsent(name, () => true);
    }
    return state;
  }

  final bool _useSupabase;
  final AuthService? _authService;
  final OpportunityService? _opportunityService;
  final OrganizationService? _organizationService;
  final TeamService? _teamService;
  StreamSubscription<sb.AuthState>? _authSub;

  final List<String> _categories = [];
  final List<AppUser> _users = [];
  final List<Organization> _organizationList = [];
  final List<Activity> _activities = [];
  final Map<String, Set<String>> _likes = {};
  final Map<String, Set<String>> _votes = {};
  final Map<String, Set<String>> _saved = {};
  final Set<String> _reportedIds = {};
  final List<Report> _reports = [];
  final List<TeamMember> _teamMembers = [];
  final Map<String, bool> _orgVerification = {};

  // State đội thật của user đang đăng nhập (`teams`, `team_members`, `team_plans`, `team_opportunity_votes`).
  TeamData? _myTeam;
  final List<TeamMember> _myTeamMembers = [];
  final Map<String, TeamPlan> _myTeamPlanMap = {};
  final Map<String, Set<String>> _myTeamVotes = {};
  bool _isLoadingTeam = false;

  // Kho đội mẫu chỉ dùng cho chế độ test offline (`AppState.seeded()`).
  final List<TeamData> _offlineTeams = [];
  final Map<String, List<TeamMember>> _offlineTeamMembers = {};
  final Map<String, Map<String, TeamPlan>> _offlineTeamPlans = {};
  final Map<String, Map<String, Set<String>>> _offlineTeamVotes = {};

  AppUser? _currentUser;
  Organization? _myOrganization;
  bool _isLoading = false;
  String? _errorMessage;
  int _activitySeq = 100;
  int _orgSeq = 100;
  int _teamSeq = 100;
  int _reportSeq = 100;
  int _memberSeq = 100;
  int _userSeq = 100;

  bool get isSupabaseMode => _useSupabase;
  bool get isLoading => _isLoading;
  bool get isLoadingTeam => _isLoadingTeam;
  String? get errorMessage => _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  List<AppUser> get users => List.unmodifiable(_users);

  List<Organization> get organizationList =>
      List.unmodifiable(_organizationList);

  /// Tổ chức thuộc sở hữu của user hiện tại (nếu có).
  Organization? get myOrganization {
    final user = _currentUser;
    if (user == null) return null;
    if (_useSupabase) return _myOrganization;
    for (final org in _organizationList) {
      if (org.ownerId == user.id ||
          (user.organization != null && org.name == user.organization)) {
        return org;
      }
    }
    return null;
  }

  // ------------------------- Getters Đội của bạn -------------------------

  TeamData? get myTeam => _myTeam;
  List<TeamMember> get myTeamMembers => List.unmodifiable(_myTeamMembers);
  Set<String> get myTeamPlans => Set.unmodifiable(_myTeamPlanMap.keys);
  Map<String, Set<String>> get myTeamVotes => {
    for (final e in _myTeamVotes.entries) e.key: Set.unmodifiable(e.value),
  };

  bool get isMyTeamLeader {
    final user = _currentUser;
    final team = _myTeam;
    if (user == null || team == null) return false;
    if (team.leaderId == user.id) return true;
    return _myTeamMembers.any((m) => m.userId == user.id && m.isLeader);
  }

  bool isTeamPlan(String activityId) => _myTeamPlanMap.containsKey(activityId);

  int teamVoteCount(String activityId) =>
      _myTeamVotes[activityId]?.length ?? 0;

  bool isTeamVoted(String activityId) {
    final user = _currentUser;
    if (user == null || _myTeam == null) return false;
    return _myTeamVotes[activityId]?.contains(user.id) ?? false;
  }

  /// Danh sách Hoạt động dự định của đội:
  /// (a) Được trưởng nhóm chọn trực tiếp trong `team_plans`, HOẶC
  /// (b) Có số bóng đèn đề xuất vượt quá 1 nửa số thành viên (`voteCount * 2 > memberCount`).
  List<PlannedTeamActivity> get plannedTeamActivities {
    if (_myTeam == null) return const [];
    final memberCount = _myTeamMembers.length;
    final result = <PlannedTeamActivity>[];

    for (final activity in _activities) {
      final plan = _myTeamPlanMap[activity.id];
      final votes = teamVoteCount(activity.id);
      final isLeaderPicked = plan != null;
      final isMajority = memberCount > 0 && votes * 2 > memberCount;
      if (isLeaderPicked || isMajority) {
        result.add(
          PlannedTeamActivity(
            activity: activity,
            isLeaderPicked: isLeaderPicked,
            voteCount: votes,
            memberCount: memberCount,
            plan: plan,
          ),
        );
      }
    }

    result.sort((a, b) {
      if (a.isLeaderPicked != b.isLeaderPicked) {
        return a.isLeaderPicked ? -1 : 1;
      }
      final voteCmp = b.voteCount.compareTo(a.voteCount);
      if (voteCmp != 0) return voteCmp;
      return _compareNewestActivity(a.activity, b.activity);
    });
    return result;
  }

  /// Danh sách Hoạt động đề xuất của đội:
  /// - Chưa nằm trong `plannedTeamActivities`
  /// - Bắt buộc có `voteCount > 0`
  /// - Sắp xếp giảm dần theo `voteCount` (bằng nhau thì mới nhất lên trước).
  List<RecommendedTeamActivity> get recommendedTeamActivities {
    if (_myTeam == null) return const [];
    final memberCount = _myTeamMembers.length;
    final plannedIds = plannedTeamActivities.map((p) => p.activity.id).toSet();
    final result = <RecommendedTeamActivity>[];

    for (final activity in _activities) {
      if (plannedIds.contains(activity.id)) continue;
      final votes = teamVoteCount(activity.id);
      if (votes <= 0) continue;
      result.add(
        RecommendedTeamActivity(
          activity: activity,
          voteCount: votes,
          memberCount: memberCount,
        ),
      );
    }

    result.sort((a, b) {
      final voteCmp = b.voteCount.compareTo(a.voteCount);
      if (voteCmp != 0) return voteCmp;
      return _compareNewestActivity(a.activity, b.activity);
    });
    return result;
  }

  static int _compareNewestActivity(Activity a, Activity b) {
    final bTime = b.createdAtDate ?? b.startTime;
    final aTime = a.createdAtDate ?? a.startTime;
    return bTime.compareTo(aTime);
  }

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
          _clearUserScopedState();
          notifyListeners();
          return;
        }
        if (event.event == sb.AuthChangeEvent.signedIn ||
            event.event == sb.AuthChangeEvent.tokenRefreshed ||
            event.event == sb.AuthChangeEvent.userUpdated) {
          await _syncCurrentUserFromSupabase();
          await refresh();
        }
      },
      onError: (_) {
        // Bỏ qua lỗi refresh token khi mất mạng; dữ liệu hiện tại vẫn giữ nguyên.
      },
    );
  }

  void _clearUserScopedState() {
    _currentUser = null;
    _myOrganization = null;
    _myTeam = null;
    _myTeamMembers.clear();
    _myTeamPlanMap.clear();
    _myTeamVotes.clear();
    _reportedIds.clear();
    if (_useSupabase) {
      _reports.clear();
    }
  }

  /// Khởi tạo dữ liệu thật từ Supabase khi mở app.
  Future<void> initialize() => refresh();

  /// Tải lại toàn bộ dữ liệu từ Supabase (session, categories, organizations,
  /// opportunities, likes, saved, team và reports nếu là admin).
  Future<void> refresh() async {
    if (!_useSupabase) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _syncCurrentUserFromSupabase();

      final oppService = _opportunityService!;
      final orgService = _organizationService!;
      final results = await Future.wait<Object?>([
        oppService.fetchCategories(),
        oppService.fetchOpportunities(),
        orgService.getAllOrganizations(),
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

      final fetchedOrgs = results[2] as List<Organization>;
      _organizationList
        ..clear()
        ..addAll(fetchedOrgs);

      _orgVerification.clear();
      for (final org in _organizationList) {
        _orgVerification[org.name] = org.isVerified;
      }
      for (final a in _activities) {
        if (a.org.isNotEmpty) {
          _orgVerification.putIfAbsent(a.org, () => a.verified);
        }
      }

      // Lấy lượt thích thật từ bảng `opportunity_likes` (không chặn luồng chính nếu chưa GRANT anon).
      try {
        final likesMap = await oppService.getAllLikes();
        _likes
          ..clear()
          ..addAll(likesMap);
      } catch (e) {
        debugPrint('Fetch likes error: $e');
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
      _clearUserScopedState();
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
    final orgService = _organizationService;
    if (!_useSupabase || user == null || oppService == null) return;

    try {
      final savedIds = await oppService.fetchSavedOpportunityIds(user.id);
      _saved[user.id] = savedIds;
    } catch (_) {}

    try {
      final reportedIds = await oppService.fetchReportedOpportunityIds(user.id);
      _reportedIds
        ..clear()
        ..addAll(reportedIds);
    } catch (_) {}

    if (orgService != null) {
      try {
        _myOrganization = await orgService.getMyOrganization(user.id);
        if (_myOrganization != null &&
            _currentUser?.organization != _myOrganization!.name) {
          _currentUser = _currentUser?.copyWith(
            organization: _myOrganization!.name,
          );
        }
      } catch (_) {}
    }

    await _loadMyTeamFromSupabase();

    if (isAdmin) {
      try {
        final rawReports = await oppService.getAllReports();
        _reports
          ..clear()
          ..addAll(rawReports.map(Report.fromJson));
      } catch (e) {
        debugPrint('Fetch admin reports error: $e');
      }
    }
  }

  Future<void> _loadMyTeamFromSupabase() async {
    final user = _currentUser;
    final teamService = _teamService;
    if (!_useSupabase || user == null || teamService == null) {
      _myTeam = null;
      _myTeamMembers.clear();
      _myTeamPlanMap.clear();
      _myTeamVotes.clear();
      return;
    }

    try {
      final bundle = await teamService.getMyTeam(user.id);
      if (bundle == null) {
        _myTeam = null;
        _myTeamMembers.clear();
        _myTeamPlanMap.clear();
        _myTeamVotes.clear();
        return;
      }
      _myTeam = bundle.team;
      _myTeamMembers
        ..clear()
        ..addAll(bundle.members);
      _myTeamPlanMap
        ..clear()
        ..addEntries(bundle.plans.map((p) => MapEntry(p.opportunityId, p)));
      _myTeamVotes
        ..clear()
        ..addAll(bundle.votes);
    } catch (e) {
      debugPrint('Load my team error: $e');
    }
  }

  Future<void> refreshMyTeam() async {
    if (!_useSupabase) {
      _syncSeededTeamForCurrentUser();
      notifyListeners();
      return;
    }
    _isLoadingTeam = true;
    notifyListeners();
    try {
      await _loadMyTeamFromSupabase();
    } finally {
      _isLoadingTeam = false;
      notifyListeners();
    }
  }

  String _formatDbError(Object error, String fallback) {
    if (error is sb.PostgrestException) {
      debugPrint('Supabase PostgrestException (${error.code}): ${error.message}');
      if (error.code == '42501') {
        return 'Bạn không có quyền thực hiện thao tác này (RLS).';
      }
      if (error.code == '23505') {
        return 'Dữ liệu bị trùng lặp. Vui lòng kiểm tra lại.';
      }
      if (error.code == '23503') {
        return 'Dữ liệu liên kết không hợp lệ.';
      }
      if (error.message.isNotEmpty) return error.message;
    }
    return fallback;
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
    final myOrg = myOrganization;
    if (myOrg != null && activity.organizationId == myOrg.id) return true;
    return user.role == UserRole.organization &&
        user.organization != null &&
        user.organization == activity.org;
  }

  /// Quyền xóa bài tuân thủ RLS: Admin xóa được mọi bài; chủ bài chỉ xóa được bài `pending`.
  bool canDelete(Activity activity) {
    if (isAdmin) return true;
    return canManage(activity) && activity.status == PostStatus.pending;
  }

  bool canPost() => _currentUser?.role.canPost ?? false;

  List<Activity> get myActivities {
    final user = _currentUser;
    if (user == null) return const [];
    final myOrg = myOrganization;
    return _activities
        .where(
          (a) =>
              a.ownerId == user.id ||
              (myOrg != null &&
                  a.organizationId.isNotEmpty &&
                  a.organizationId == myOrg.id) ||
              (user.organization != null && a.org == user.organization),
        )
        .toList(growable: false);
  }

  // ------------------------- Xác thực -------------------------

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
      await refresh();
      return null;
    } catch (e) {
      return AuthService.formatAuthError(e);
    }
  }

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
    final profanityErr = ContentFilter.validateAll({
      'Họ và tên': name,
      'Tên tổ chức': organization,
    });
    if (profanityErr != null) return profanityErr;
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
      await refresh();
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
    _clearUserScopedState();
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
    final profanityErr = ContentFilter.validateAll({
      'Họ và tên': name,
      'Tên tổ chức': organization,
      'Trường / đơn vị': university,
      'Giới thiệu': bio,
      'Kỹ năng': skills?.join(' '),
    });
    if (profanityErr != null) return profanityErr;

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
    _syncSeededTeamForCurrentUser();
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
    final profanityErr = ContentFilter.validateAll({
      'Họ và tên': name,
      'Tên tổ chức': organization,
    });
    if (profanityErr != null) return profanityErr;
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
    _syncSeededTeamForCurrentUser();
    notifyListeners();
    return null;
  }

  void logout() {
    if (_useSupabase) {
      unawaited(logoutAsync());
      return;
    }
    _clearUserScopedState();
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

  // ------------------------- Đội của bạn (Teams & Votes & Plans) -------------------------

  Future<List<TeamData>> searchTeamsAsync({String query = ''}) async {
    if (_useSupabase && _teamService != null) {
      return _teamService.searchTeams(query: query);
    }
    final q = query.trim().toLowerCase();
    final list = _offlineTeams
        .map(
          (t) => t.copyWith(
            memberCount: _offlineTeamMembers[t.id]?.length ?? t.memberCount,
          ),
        )
        .toList();
    if (q.isEmpty) return list;
    return list
        .where(
          (t) =>
              t.name.toLowerCase().contains(q) ||
              t.university.toLowerCase().contains(q) ||
              t.inviteCode.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Future<String?> createTeamAsync({
    required String name,
    String university = '',
    String description = '',
  }) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để tạo đội.';
    if (name.trim().length < 2) return 'Vui lòng nhập tên đội (ít nhất 2 ký tự).';
    final profanityErr = ContentFilter.validateAll({
      'Tên đội': name,
      'Trường / đơn vị': university,
      'Mô tả đội': description,
    });
    if (profanityErr != null) return profanityErr;
    if (_myTeam != null) return 'Bạn đã thuộc một đội rồi.';

    if (!_useSupabase) {
      final id = 'team-${_teamSeq++}';
      final code = 'VC${_teamSeq.toString().padLeft(4, '0')}';
      final team = TeamData(
        id: id,
        name: name.trim(),
        university: university.trim(),
        description: description.trim(),
        inviteCode: code,
        leaderId: user.id,
        memberCount: 1,
        createdAt: DateTime.now(),
      );
      _offlineTeams.insert(0, team);
      _offlineTeamMembers[id] = [
        TeamMember(
          teamId: id,
          userId: user.id,
          name: user.name,
          email: user.email,
          university: user.university ?? '',
          role: 'leader',
          joinedAt: DateTime.now(),
        ),
      ];
      _offlineTeamPlans[id] = {};
      _offlineTeamVotes[id] = {};
      _syncSeededTeamForCurrentUser();
      notifyListeners();
      return null;
    }

    try {
      await _teamService!.createTeam(
        leaderId: user.id,
        name: name,
        university: university,
        description: description,
      );
      await _loadMyTeamFromSupabase();
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể tạo đội mới. Vui lòng thử lại.');
    }
  }

  Future<String?> updateTeamAsync({
    required String name,
    String university = '',
    String description = '',
  }) async {
    final team = _myTeam;
    if (team == null) return 'Bạn chưa tham gia đội nào.';
    if (!isMyTeamLeader) return 'Chỉ trưởng nhóm mới được sửa thông tin đội.';
    if (name.trim().length < 2) return 'Vui lòng nhập tên đội (ít nhất 2 ký tự).';
    final profanityErr = ContentFilter.validateAll({
      'Tên đội': name,
      'Trường / đơn vị': university,
      'Mô tả đội': description,
    });
    if (profanityErr != null) return profanityErr;

    if (!_useSupabase) {
      final updated = team.copyWith(
        name: name.trim(),
        university: university.trim(),
        description: description.trim(),
      );
      final idx = _offlineTeams.indexWhere((t) => t.id == team.id);
      if (idx >= 0) _offlineTeams[idx] = updated;
      _myTeam = updated;
      notifyListeners();
      return null;
    }

    try {
      final updated = await _teamService!.updateTeam(
        teamId: team.id,
        name: name,
        university: university,
        description: description,
      );
      _myTeam = updated.copyWith(memberCount: _myTeamMembers.length);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể cập nhật thông tin đội.');
    }
  }

  Future<String?> joinTeamAsync(String teamId) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để tham gia đội.';
    if (_myTeam != null) return 'Bạn đã thuộc một đội khác. Hãy rời đội cũ trước.';

    if (!_useSupabase) {
      final idx = _offlineTeams.indexWhere((t) => t.id == teamId);
      if (idx < 0) return 'Không tìm thấy đội.';
      final members = _offlineTeamMembers.putIfAbsent(teamId, () => []);
      if (!members.any((m) => m.userId == user.id)) {
        members.add(
          TeamMember(
            teamId: teamId,
            userId: user.id,
            name: user.name,
            email: user.email,
            university: user.university ?? '',
            role: 'member',
            joinedAt: DateTime.now(),
          ),
        );
      }
      _syncSeededTeamForCurrentUser();
      notifyListeners();
      return null;
    }

    try {
      await _teamService!.joinTeam(teamId: teamId, userId: user.id);
      await _loadMyTeamFromSupabase();
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể tham gia đội. Vui lòng thử lại.');
    }
  }

  Future<String?> leaveTeamAsync() async {
    final user = _currentUser;
    final team = _myTeam;
    if (user == null || team == null) return 'Bạn chưa tham gia đội nào.';
    final leader = isMyTeamLeader;

    if (!_useSupabase) {
      final members = _offlineTeamMembers[team.id] ?? [];
      final votes = _offlineTeamVotes[team.id];
      if (votes != null) {
        for (final set in votes.values) {
          set.remove(user.id);
        }
        votes.removeWhere((_, set) => set.isEmpty);
      }
      members.removeWhere((m) => m.userId == user.id);
      if (leader) {
        if (members.isEmpty) {
          _offlineTeams.removeWhere((t) => t.id == team.id);
          _offlineTeamMembers.remove(team.id);
          _offlineTeamPlans.remove(team.id);
          _offlineTeamVotes.remove(team.id);
        } else {
          members[0] = members[0].copyWith(role: 'leader');
          final idx = _offlineTeams.indexWhere((t) => t.id == team.id);
          if (idx >= 0) {
            _offlineTeams[idx] = _offlineTeams[idx].copyWith(
              leaderId: members[0].userId,
            );
          }
        }
      }
      _syncSeededTeamForCurrentUser();
      notifyListeners();
      return null;
    }

    try {
      await _teamService!.leaveTeam(
        teamId: team.id,
        userId: user.id,
        isLeader: leader,
        members: List.of(_myTeamMembers),
      );
      _myTeam = null;
      _myTeamMembers.clear();
      _myTeamPlanMap.clear();
      _myTeamVotes.clear();
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể rời đội. Vui lòng thử lại.');
    }
  }

  Future<String?> removeMemberFromMyTeamAsync(String memberUserId) async {
    final user = _currentUser;
    final team = _myTeam;
    if (user == null || team == null) return 'Bạn chưa tham gia đội nào.';
    if (!isMyTeamLeader) return 'Chỉ trưởng nhóm mới được xóa thành viên.';
    if (memberUserId == user.id) {
      return 'Hãy dùng chức năng "Rời đội" để rời khỏi đội của bạn.';
    }

    if (!_useSupabase) {
      final members = _offlineTeamMembers[team.id];
      members?.removeWhere((m) => m.userId == memberUserId);
      final votes = _offlineTeamVotes[team.id];
      if (votes != null) {
        for (final set in votes.values) {
          set.remove(memberUserId);
        }
        votes.removeWhere((_, set) => set.isEmpty);
      }
      _syncSeededTeamForCurrentUser();
      notifyListeners();
      return null;
    }

    try {
      await _teamService!.removeMember(teamId: team.id, userId: memberUserId);
      await _loadMyTeamFromSupabase();
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể xóa thành viên khỏi đội.');
    }
  }

  /// Nút Bóng đèn (Đề xuất hoạt động cho đội):
  /// - Chưa đăng nhập -> nhắc đăng nhập.
  /// - Chưa có đội -> KHÔNG đổi dữ liệu, trả thông báo `kNeedTeamToVoteMessage`.
  /// - Đã có đội -> lưu thật vào `team_opportunity_votes` (optimistic update + rollback).
  Future<String?> toggleTeamVoteAsync(String activityId) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để đề xuất hoạt động.';
    final team = _myTeam;
    if (team == null) return kNeedTeamToVoteMessage;

    final set = _myTeamVotes.putIfAbsent(activityId, () => <String>{});
    final currentlyVoted = set.contains(user.id);

    if (currentlyVoted) {
      set.remove(user.id);
      if (set.isEmpty) _myTeamVotes.remove(activityId);
    } else {
      set.add(user.id);
    }

    if (!_useSupabase) {
      // Đồng bộ cả _votes & kho đội offline cho các test hiện có.
      final offlineMap = _offlineTeamVotes.putIfAbsent(team.id, () => {});
      final offlineSet = offlineMap.putIfAbsent(activityId, () => <String>{});
      currentlyVoted ? offlineSet.remove(user.id) : offlineSet.add(user.id);
      final legacySet = _votes.putIfAbsent(activityId, () => <String>{});
      currentlyVoted ? legacySet.remove(user.id) : legacySet.add(user.id);
      notifyListeners();
      return null;
    }

    notifyListeners();

    try {
      await _teamService!.toggleTeamVote(
        teamId: team.id,
        opportunityId: activityId,
        userId: user.id,
        currentlyVoted: currentlyVoted,
      );
      return null;
    } catch (e) {
      // Rollback nếu ghi Supabase thất bại.
      final rollbackSet = _myTeamVotes.putIfAbsent(
        activityId,
        () => <String>{},
      );
      if (currentlyVoted) {
        rollbackSet.add(user.id);
      } else {
        rollbackSet.remove(user.id);
        if (rollbackSet.isEmpty) _myTeamVotes.remove(activityId);
      }
      notifyListeners();
      return _formatDbError(e, 'Không thể cập nhật đề xuất. Vui lòng thử lại.');
    }
  }

  /// Trưởng nhóm chốt hoạt động vào mục "Hoạt động dự định" (`team_plans`).
  Future<String?> addTeamPlanAsync(String activityId) async {
    final user = _currentUser;
    final team = _myTeam;
    if (user == null || team == null) return 'Bạn chưa tham gia đội nào.';
    if (!isMyTeamLeader && !isAdmin) {
      return 'Chỉ trưởng nhóm mới có quyền chốt hoạt động dự định.';
    }
    if (_myTeamPlanMap.containsKey(activityId)) return null;

    if (!_useSupabase) {
      final plan = TeamPlan(
        teamId: team.id,
        opportunityId: activityId,
        addedBy: user.id,
        signedDate: DateTime.now(),
      );
      _myTeamPlanMap[activityId] = plan;
      _offlineTeamPlans.putIfAbsent(team.id, () => {})[activityId] = plan;
      notifyListeners();
      return null;
    }

    try {
      final created = await _teamService!.addTeamPlan(
        teamId: team.id,
        opportunityId: activityId,
        addedBy: user.id,
      );
      _myTeamPlanMap[activityId] = created;
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể chốt hoạt động dự định.');
    }
  }

  /// Trưởng nhóm gỡ hoạt động khỏi `team_plans`.
  Future<String?> removeTeamPlanAsync(String activityId) async {
    final user = _currentUser;
    final team = _myTeam;
    if (user == null || team == null) return 'Bạn chưa tham gia đội nào.';
    if (!isMyTeamLeader && !isAdmin) {
      return 'Chỉ trưởng nhóm mới có quyền gỡ hoạt động dự định.';
    }

    if (!_useSupabase) {
      _myTeamPlanMap.remove(activityId);
      _offlineTeamPlans[team.id]?.remove(activityId);
      notifyListeners();
      return null;
    }

    try {
      await _teamService!.removeTeamPlan(
        teamId: team.id,
        opportunityId: activityId,
      );
      _myTeamPlanMap.remove(activityId);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể gỡ hoạt động khỏi dự định.');
    }
  }

  // ------------------------- Hồ sơ Tổ chức & Xác minh -------------------------

  Future<String?> createOrganizationAsync({
    required String name,
    required String description,
    required String contact,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để tạo hồ sơ tổ chức.';
    final profanityErr = ContentFilter.validateAll({
      'Tên tổ chức': name,
      'Mô tả tổ chức': description,
      'Thông tin liên hệ': contact,
    });
    if (profanityErr != null) return profanityErr;

    if (!_useSupabase) {
      final created = Organization(
        id: 'org-${_orgSeq++}',
        ownerId: user.id,
        name: name.trim(),
        description: description.trim(),
        contact: contact.trim(),
        verificationStatus: VerificationStatus.pending,
        createdAt: DateTime.now(),
      );
      _organizationList.insert(0, created);
      _myOrganization = created;
      _orgVerification[created.name] = false;
      _currentUser = user.copyWith(organization: created.name);
      notifyListeners();
      return null;
    }

    try {
      final created = await _organizationService!.createOrganization(
        ownerId: user.id,
        name: name,
        description: description,
        contact: contact,
      );
      _myOrganization = created;
      _upsertOrganization(created);
      _currentUser = user.copyWith(organization: created.name);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(
        e,
        'Không thể tạo hồ sơ tổ chức. Vui lòng thử lại.',
      );
    }
  }

  Future<String?> updateOrganizationAsync({
    required String id,
    required String name,
    required String description,
    required String contact,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập.';
    final profanityErr = ContentFilter.validateAll({
      'Tên tổ chức': name,
      'Mô tả tổ chức': description,
      'Thông tin liên hệ': contact,
    });
    if (profanityErr != null) return profanityErr;

    if (!_useSupabase) {
      final idx = _organizationList.indexWhere((o) => o.id == id);
      if (idx < 0) return 'Không tìm thấy hồ sơ tổ chức.';
      final updated = _organizationList[idx].copyWith(
        name: name.trim(),
        description: description.trim(),
        contact: contact.trim(),
      );
      _organizationList[idx] = updated;
      if (_myOrganization?.id == id) _myOrganization = updated;
      _currentUser = user.copyWith(organization: updated.name);
      notifyListeners();
      return null;
    }

    try {
      final updated = await _organizationService!.updateOrganization(
        id: id,
        name: name,
        description: description,
        contact: contact,
      );
      _upsertOrganization(updated);
      if (_myOrganization?.id == id) _myOrganization = updated;
      _currentUser = user.copyWith(organization: updated.name);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(
        e,
        'Không thể cập nhật hồ sơ tổ chức. Vui lòng thử lại.',
      );
    }
  }

  Future<String?> setOrganizationVerificationStatusAsync(
    String organizationId,
    VerificationStatus status,
  ) async {
    if (!isAdmin) return 'Chỉ quản trị viên mới có quyền xác minh tổ chức.';

    if (!_useSupabase) {
      final idx = _organizationList.indexWhere((o) => o.id == organizationId);
      if (idx < 0) return 'Không tìm thấy tổ chức.';
      final updated = _organizationList[idx].copyWith(
        verificationStatus: status,
      );
      _organizationList[idx] = updated;
      _orgVerification[updated.name] = updated.isVerified;
      _syncActivitiesForOrganization(updated);
      notifyListeners();
      return null;
    }

    try {
      final updated = await _organizationService!.updateVerificationStatus(
        id: organizationId,
        status: status,
      );
      _upsertOrganization(updated);
      _orgVerification[updated.name] = updated.isVerified;
      _syncActivitiesForOrganization(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(
        e,
        'Không thể cập nhật trạng thái xác minh tổ chức.',
      );
    }
  }

  void _upsertOrganization(Organization org) {
    final idx = _organizationList.indexWhere((o) => o.id == org.id);
    if (idx >= 0) {
      _organizationList[idx] = org;
    } else {
      _organizationList.insert(0, org);
    }
    _orgVerification[org.name] = org.isVerified;
  }

  void _syncActivitiesForOrganization(Organization org) {
    for (var i = 0; i < _activities.length; i++) {
      final a = _activities[i];
      if (a.organizationId == org.id || a.org == org.name) {
        _activities[i] = a.copyWith(
          organization: org,
          org: org.name,
          verified: org.isVerified,
        );
      }
    }
  }

  // ------------------------- Bài đăng (CRUD & Kiểm duyệt) -------------------------

  String nextActivityId() => 'p${_activitySeq++}';

  Future<String?> submitActivityAsync({
    Activity? existing,
    required String organizationId,
    required String organizationName,
    required String title,
    required String description,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    required String dateText,
    required String category,
    required String registrationUrl,
    required int slots,
    int registeredCount = 0,
    required List<String> skills,
    String? imageUrl,
    bool publishNow = false,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để đăng hoạt động.';
    if (!canPost()) return 'Tài khoản của bạn không có quyền đăng hoạt động.';
    final profanityErr = ContentFilter.validateAll({
      'Tên hoạt động': title,
      'Mô tả hoạt động': description,
      'Địa điểm': location,
      'Thời gian': dateText,
      'Kỹ năng': skills.join(' '),
    });
    if (profanityErr != null) return profanityErr;

    final targetStatus = (isAdmin && publishNow)
        ? PostStatus.published
        : PostStatus.pending;

    if (!_useSupabase) {
      Organization? matchedOrg;
      for (final o in _organizationList) {
        if (o.id == organizationId || o.name == organizationName) {
          matchedOrg = o;
          break;
        }
      }
      final activity = Activity(
        id: existing?.id ?? nextActivityId(),
        organizationId: matchedOrg?.id ?? organizationId,
        organization: matchedOrg,
        title: title.trim(),
        category: category,
        org: matchedOrg?.name ?? organizationName.trim(),
        location: location.trim(),
        startTime: startTime,
        endTime: endTime,
        dateText: dateText.trim(),
        slots: slots,
        registeredCount: registeredCount,
        description: description.trim(),
        imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
        ownerId: existing?.ownerId ?? user.id,
        verified:
            matchedOrg?.isVerified ??
            existing?.verified ??
            isOrganizationVerified(organizationName.trim()),
        registrationUrl: registrationUrl.trim(),
        skills: skills,
        createdAt: existing?.createdAt ?? _formatShortDate(DateTime.now()),
        createdAtDate: existing?.createdAtDate ?? DateTime.now(),
        status: targetStatus,
      );
      saveActivity(activity, publishNow: isAdmin && publishNow);
      return null;
    }

    try {
      final Activity saved;
      if (existing == null) {
        saved = await _opportunityService!.createOpportunity(
          organizationId: organizationId,
          ownerId: user.id,
          title: title,
          description: description,
          location: location,
          startTime: startTime,
          endTime: endTime,
          dateText: dateText,
          category: category,
          registrationUrl: registrationUrl,
          slots: slots,
          registeredCount: registeredCount,
          skills: skills,
          imageUrl: imageUrl,
          status: targetStatus,
        );
      } else {
        saved = await _opportunityService!.updateOpportunity(
          id: existing.id,
          organizationId: isAdmin ? organizationId : null,
          title: title,
          description: description,
          location: location,
          startTime: startTime,
          endTime: endTime,
          dateText: dateText,
          category: category,
          registrationUrl: registrationUrl,
          slots: slots,
          registeredCount: registeredCount,
          skills: skills,
          imageUrl: imageUrl,
          status: targetStatus,
          clearRejectionReason: isAdmin,
        );
      }
      _upsertActivity(saved);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể lưu bài đăng. Vui lòng thử lại.');
    }
  }

  Future<String?> approveActivityAsync(String id) async {
    if (!isAdmin) return 'Chỉ quản trị viên mới có quyền duyệt bài.';
    if (!_useSupabase) {
      approveActivity(id);
      return null;
    }
    try {
      final updated = await _opportunityService!.updateOpportunityStatus(
        id: id,
        status: PostStatus.published,
      );
      _upsertActivity(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể duyệt bài đăng.');
    }
  }

  Future<String?> rejectActivityAsync(String id, String reason) async {
    if (!isAdmin) return 'Chỉ quản trị viên mới có quyền từ chối bài.';
    if (!_useSupabase) {
      rejectActivity(id, reason);
      return null;
    }
    try {
      final updated = await _opportunityService!.updateOpportunityStatus(
        id: id,
        status: PostStatus.rejected,
        rejectionReason: reason,
      );
      _upsertActivity(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể từ chối bài đăng.');
    }
  }

  Future<String?> closeActivityAsync(String id) async {
    final activity = activityById(id);
    if (activity == null) return 'Không tìm thấy bài đăng.';
    if (!isAdmin && !canManage(activity)) {
      return 'Bạn không có quyền đóng bài đăng này.';
    }
    if (!_useSupabase) {
      updateActivity(activity.copyWith(status: PostStatus.closed));
      return null;
    }
    try {
      final updated = await _opportunityService!.updateOpportunityStatus(
        id: id,
        status: PostStatus.closed,
      );
      _upsertActivity(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể đóng bài đăng.');
    }
  }

  Future<String?> reopenActivityAsync(String id) async {
    if (!isAdmin) return 'Chỉ quản trị viên mới có quyền mở lại bài.';
    if (!_useSupabase) {
      reopenActivity(id);
      return null;
    }
    try {
      final updated = await _opportunityService!.updateOpportunityStatus(
        id: id,
        status: PostStatus.published,
      );
      _upsertActivity(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể mở lại bài đăng.');
    }
  }

  Future<String?> submitForReviewAsync(String id) async {
    final activity = activityById(id);
    if (activity == null) return 'Không tìm thấy bài đăng.';
    if (!canManage(activity)) {
      return 'Bạn không có quyền gửi duyệt lại bài này.';
    }
    if (!_useSupabase) {
      submitForReview(id);
      return null;
    }
    try {
      final updated = await _opportunityService!.updateOpportunityStatus(
        id: id,
        status: PostStatus.pending,
      );
      _upsertActivity(updated);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể gửi duyệt lại bài đăng.');
    }
  }

  Future<String?> deleteActivityAsync(String id) async {
    final activity = activityById(id);
    if (activity == null) return 'Không tìm thấy bài đăng.';
    if (!canDelete(activity)) {
      return 'Chỉ quản trị viên hoặc chủ bài (khi bài đang chờ duyệt) mới được xóa.';
    }
    if (!_useSupabase) {
      deleteActivity(id);
      return null;
    }
    try {
      await _opportunityService!.deleteOpportunity(id);
      _removeActivityLocally(id);
      notifyListeners();
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể xóa bài đăng.');
    }
  }

  void _upsertActivity(Activity activity) {
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index >= 0) {
      _activities[index] = activity;
    } else {
      _activities.insert(0, activity);
    }
  }

  void _removeActivityLocally(String id) {
    _activities.removeWhere((a) => a.id == id);
    _likes.remove(id);
    _votes.remove(id);
    _myTeamVotes.remove(id);
    _myTeamPlanMap.remove(id);
    for (final saved in _saved.values) {
      saved.remove(id);
    }
    _reports.removeWhere((r) => r.activityId == id);
  }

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
    _removeActivityLocally(id);
    notifyListeners();
  }

  void updateActivity(Activity activity) {
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index < 0) return;
    _activities[index] = activity;
    notifyListeners();
  }

  // ------------------------- Tương tác (Like, Vote, Save) -------------------------

  int likeCount(String activityId) => _likes[activityId]?.length ?? 0;

  int voteCount(String activityId) => _useSupabase
      ? teamVoteCount(activityId)
      : (_votes[activityId]?.length ?? 0);

  bool isLiked(String activityId) =>
      _currentUser != null &&
      (_likes[activityId]?.contains(_currentUser!.id) ?? false);

  bool isVoted(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    if (_myTeam != null) {
      return _myTeamVotes[activityId]?.contains(user.id) ?? false;
    }
    return !_useSupabase && (_votes[activityId]?.contains(user.id) ?? false);
  }

  bool isSaved(String activityId) =>
      _currentUser != null &&
      (_saved[_currentUser!.id]?.contains(activityId) ?? false);

  bool toggleLike(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _likes.putIfAbsent(activityId, () => <String>{});
    set.contains(user.id) ? set.remove(user.id) : set.add(user.id);
    notifyListeners();
    return true;
  }

  /// Bật/tắt lượt thích có nối `opportunity_likes` trên Supabase (optimistic update + rollback).
  Future<String?> toggleLikeAsync(String activityId) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để thích hoạt động.';
    final set = _likes.putIfAbsent(activityId, () => <String>{});
    final currentlyLiked = set.contains(user.id);

    if (currentlyLiked) {
      set.remove(user.id);
    } else {
      set.add(user.id);
    }
    notifyListeners();

    if (!_useSupabase) return null;

    try {
      await _opportunityService!.toggleLike(
        opportunityId: activityId,
        userId: user.id,
        currentlyLiked: currentlyLiked,
      );
      return null;
    } catch (e) {
      if (currentlyLiked) {
        set.add(user.id);
      } else {
        set.remove(user.id);
      }
      notifyListeners();
      return _formatDbError(e, 'Không thể cập nhật lượt thích. Vui lòng thử lại.');
    }
  }

  bool toggleVote(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _votes.putIfAbsent(activityId, () => <String>{});
    set.contains(user.id) ? set.remove(user.id) : set.add(user.id);
    notifyListeners();
    return true;
  }

  bool toggleSave(String activityId) {
    final user = _currentUser;
    if (user == null) return false;
    final set = _saved.putIfAbsent(user.id, () => <String>{});
    set.contains(activityId) ? set.remove(activityId) : set.add(activityId);
    notifyListeners();
    return true;
  }

  Future<String?> toggleSaveAsync(String activityId) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để lưu hoạt động.';
    final currentlySaved = isSaved(activityId);
    final set = _saved.putIfAbsent(user.id, () => <String>{});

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
    final source = _myTeam != null ? _myTeamVotes : _votes;
    var count = 0;
    for (final set in source.values) {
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

  Future<String?> submitReportAsync(String activityId, String reason) async {
    final user = _currentUser;
    if (user == null) return 'Vui lòng đăng nhập để gửi báo cáo.';
    if (reason.trim().length < 5) {
      return 'Vui lòng mô tả ít nhất 5 ký tự.';
    }
    final profanityErr = ContentFilter.validate(reason, fieldLabel: 'Lý do báo cáo');
    if (profanityErr != null) return profanityErr;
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

  Future<String?> updateReportStatusAsync(
    String reportId,
    ReportStatus status,
  ) async {
    if (!isAdmin) return 'Chỉ quản trị viên mới có quyền xử lý báo cáo.';
    if (!_useSupabase) {
      _setReportStatus(reportId, status);
      return null;
    }
    try {
      await _opportunityService!.updateReportStatus(
        reportId: reportId,
        status: status.dbValue,
      );
      _setReportStatus(reportId, status);
      return null;
    } catch (e) {
      return _formatDbError(e, 'Không thể cập nhật trạng thái báo cáo.');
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
      for (final item in _organizationList) {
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
    for (final org in _organizationList) {
      names.add(org.name);
    }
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
    for (final org in _organizationList) {
      if (org.name == organization) return org.isVerified;
    }
    for (final activity in _activities) {
      if (activity.org == organization) return activity.verified;
    }
    return false;
  }

  void setOrganizationVerified(String organization, bool verified) {
    if (!isAdmin) return;
    _orgVerification[organization] = verified;
    for (var i = 0; i < _organizationList.length; i++) {
      if (_organizationList[i].name == organization) {
        _organizationList[i] = _organizationList[i].copyWith(
          verificationStatus: verified
              ? VerificationStatus.verified
              : VerificationStatus.pending,
        );
      }
    }
    for (var i = 0; i < _activities.length; i++) {
      if (_activities[i].org == organization) {
        _activities[i] = _activities[i].copyWith(verified: verified);
      }
    }
    notifyListeners();
  }

  // ------------------------- Đội vận hành (Admin tab 5) -------------------------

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
        initials: TeamMember.computeInitials(trimmed),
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
      (_myTeam != null ? _myTeamVotes : _votes)
          .values
          .fold(0, (sum, set) => sum + set.length);
  int get pendingCount => pendingActivities.length;
  int get publicCount => publishedActivities.length;
  int get rejectedCount => rejectedActivities.length;
  int get closedCount =>
      _activities.where((a) => a.status == PostStatus.closed).length;
  int get openReportCount => openReports.length;

  // ------------------------- Dữ liệu mẫu (offline) -------------------------

  void _seedOfflineTeams() {
    _offlineTeams.addAll(mockTeam);
    _offlineTeamMembers['team-vits'] = [
      TeamMember(
        teamId: 'team-vits',
        userId: 'u-vol',
        name: 'Minh Anh',
        email: 'volunteer@vc.vn',
        university: 'Đại học Bách khoa Hà Nội',
        role: 'leader',
        joinedAt: DateTime(2026, 6, 1, 9, 0),
      ),
      TeamMember(
        teamId: 'team-vits',
        userId: 'tm-quan',
        name: 'Hoàng Quân',
        email: 'quan@vc.vn',
        university: 'Đại học Bách khoa Hà Nội',
        role: 'member',
        joinedAt: DateTime(2026, 6, 2, 10, 0),
      ),
    ];
    _offlineTeamPlans['team-vits'] = {
      'a1': TeamPlan(
        teamId: 'team-vits',
        opportunityId: 'a1',
        addedBy: 'u-vol',
        signedDate: DateTime(2026, 6, 10),
      ),
    };
    _offlineTeamVotes['team-vits'] = {
      'a2': {'tm-quan'}, // 1/2 thành viên -> nằm ở Hoạt động đề xuất
    };

    _offlineTeamMembers['team-sinhpham'] = [
      TeamMember(
        teamId: 'team-sinhpham',
        userId: 'u-vol2',
        name: 'Gia Hải',
        email: 'haisvtn@vc.vn',
        university: 'Đại học Bách khoa Hà Nội',
        role: 'leader',
        joinedAt: DateTime(2026, 6, 2, 8, 0),
      ),
    ];
    _offlineTeamPlans['team-sinhpham'] = {};
    _offlineTeamVotes['team-sinhpham'] = {};
  }

  void _syncSeededTeamForCurrentUser() {
    final user = _currentUser;
    _myTeam = null;
    _myTeamMembers.clear();
    _myTeamPlanMap.clear();
    _myTeamVotes.clear();
    if (user == null) return;

    for (final team in _offlineTeams) {
      final members = _offlineTeamMembers[team.id] ?? const <TeamMember>[];
      if (members.any((m) => m.userId == user.id)) {
        _myTeam = team.copyWith(memberCount: members.length);
        _myTeamMembers.addAll(members);
        final plans = _offlineTeamPlans[team.id];
        if (plans != null) _myTeamPlanMap.addAll(plans);
        final votes = _offlineTeamVotes[team.id];
        if (votes != null) {
          for (final entry in votes.entries) {
            _myTeamVotes[entry.key] = Set<String>.from(entry.value);
          }
        }
        return;
      }
    }
  }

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

  static String _formatShortDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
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
