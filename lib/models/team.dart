/// Model đội tình nguyện khớp bảng `public.teams` trên Supabase.
class TeamData {
  const TeamData({
    required this.id,
    required this.name,
    this.university = '',
    this.description = '',
    this.inviteCode = '',
    this.leaderId = '',
    this.memberCount = 0,
    this.createdAt,
  });

  final String id;
  final String name;
  final String university;
  final String description;
  final String inviteCode;
  final String leaderId;
  final int memberCount;
  final DateTime? createdAt;

  factory TeamData.fromJson(Map<String, dynamic> json) {
    int parsedCount = (json['member_count'] as num?)?.toInt() ?? 0;
    final rawMembers = json['team_members'];
    if (rawMembers is List && rawMembers.isNotEmpty) {
      final first = rawMembers.first;
      if (first is Map && first['count'] != null) {
        parsedCount = (first['count'] as num).toInt();
      } else {
        parsedCount = rawMembers.length;
      }
    } else if (rawMembers is Map && rawMembers['count'] != null) {
      parsedCount = (rawMembers['count'] as num).toInt();
    }

    return TeamData(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      university: (json['university'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      inviteCode: (json['invite_code'] ?? '').toString().toUpperCase(),
      leaderId: (json['leader_id'] ?? '').toString(),
      memberCount: parsedCount,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
    );
  }

  TeamData copyWith({
    String? id,
    String? name,
    String? university,
    String? description,
    String? inviteCode,
    String? leaderId,
    int? memberCount,
    DateTime? createdAt,
  }) {
    return TeamData(
      id: id ?? this.id,
      name: name ?? this.name,
      university: university ?? this.university,
      description: description ?? this.description,
      inviteCode: inviteCode ?? this.inviteCode,
      leaderId: leaderId ?? this.leaderId,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Model thành viên đội khớp bảng `public.team_members` join `public.users`.
class TeamMember {
  TeamMember({
    this.teamId = '',
    String? userId,
    String? id,
    required this.name,
    required this.role,
    String? initials,
    this.email = '',
    this.university = '',
    this.joinedAt,
  }) : userId = userId ?? id ?? '',
       initials = (initials != null && initials.trim().isNotEmpty)
           ? initials.trim()
           : computeInitials(name);

  final String teamId;
  final String userId;
  final String name;
  final String email;
  final String university;
  final String role; // 'leader' | 'member' (hoặc vai trò đội vận hành)
  final String initials;
  final DateTime? joinedAt;

  /// Tương thích ngược với các màn hình quản trị cũ dùng `member.id`.
  String get id => userId;

  bool get isLeader => role.toLowerCase() == 'leader';

  String get displayRole => switch (role.toLowerCase()) {
    'leader' => 'Trưởng nhóm',
    'member' => 'Thành viên',
    _ => role,
  };

  static String computeInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    final rawUser = json['users'];
    final userMap = rawUser is Map
        ? Map<String, dynamic>.from(rawUser)
        : const <String, dynamic>{};

    final parsedName = (userMap['name'] ?? json['name'] ?? '').toString().trim();
    final parsedEmail = (userMap['email'] ?? json['email'] ?? '')
        .toString()
        .trim();
    final displayName = parsedName.isNotEmpty
        ? parsedName
        : (parsedEmail.isNotEmpty ? parsedEmail : 'Thành viên');

    return TeamMember(
      teamId: (json['team_id'] ?? '').toString(),
      userId: (json['user_id'] ?? userMap['id'] ?? '').toString(),
      name: displayName,
      email: parsedEmail,
      university: (userMap['university'] ?? json['university'] ?? '')
          .toString()
          .trim(),
      role: (json['role'] ?? 'member').toString(),
      joinedAt: json['joined_at'] != null
          ? DateTime.tryParse(json['joined_at'].toString())?.toLocal()
          : null,
    );
  }

  TeamMember copyWith({
    String? teamId,
    String? userId,
    String? name,
    String? role,
    String? email,
    String? university,
    DateTime? joinedAt,
  }) {
    final nextName = name ?? this.name;
    return TeamMember(
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      name: nextName,
      role: role ?? this.role,
      initials: computeInitials(nextName),
      email: email ?? this.email,
      university: university ?? this.university,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

/// Model hoạt động được trưởng nhóm chốt trực tiếp vào kế hoạch (`public.team_plans`).
class TeamPlan {
  const TeamPlan({
    required this.teamId,
    required this.opportunityId,
    this.addedBy = '',
    this.signedDate,
    this.signedDateText = '',
  });

  final String teamId;
  final String opportunityId;
  final String addedBy;
  final DateTime? signedDate;
  final String signedDateText;

  String get formattedSignedDate {
    if (signedDate != null) {
      final d = signedDate!;
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }
    return signedDateText;
  }

  factory TeamPlan.fromJson(Map<String, dynamic> json) {
    final rawDate = json['signed_date']?.toString().trim() ?? '';
    final parsed = rawDate.isNotEmpty
        ? DateTime.tryParse(rawDate)?.toLocal()
        : null;
    return TeamPlan(
      teamId: (json['team_id'] ?? '').toString(),
      opportunityId: (json['opportunity_id'] ?? '').toString(),
      addedBy: (json['added_by'] ?? '').toString(),
      signedDate: parsed,
      signedDateText: rawDate,
    );
  }
}

/// Dữ liệu mẫu chỉ dùng cho chế độ test offline (`AppState.seeded()`).
final mockTeam = <TeamData>[
  TeamData(
    id: 'team-vits',
    name: 'VITS - ĐHBKHN',
    university: 'Đại học Bách khoa Hà Nội',
    description:
        'Đội tình nguyện của trường SOICTs - Kết nối sức trẻ, lan tỏa yêu thương.',
    inviteCode: 'VITS01',
    leaderId: 'u-vol',
    memberCount: 2,
    createdAt: DateTime(2026, 6, 1),
  ),
  TeamData(
    id: 'team-sinhpham',
    name: 'SVTN Sinh Phẩm',
    university: 'Đại học Bách khoa Hà Nội',
    description: 'Đội tình nguyện của trường Hóa học và Sự sống.',
    inviteCode: 'SVTN02',
    leaderId: 'u-vol2',
    memberCount: 1,
    createdAt: DateTime(2026, 6, 2),
  ),
];
