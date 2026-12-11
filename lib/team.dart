class Plans {
  const Plans({required this.id, required this.signedDate});
  final String id, signedDate;
}

class Recommended {
  const Recommended({required this.id, required this.vote});
  final String id;
  final int vote;
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.initials,
    this.email = '',
    this.teamId = 1,
  });

  final String id, name, role, initials, email;
  final int teamId;

  TeamMember copyWith({
    String? name,
    String? role,
    String? email,
    int? teamId,
  }) =>
      TeamMember(
        id: id,
        name: name ?? this.name,
        role: role ?? this.role,
        initials: initials,
        email: email ?? this.email,
        teamId: teamId ?? this.teamId,
      );
}

class TeamData {
  const TeamData({
    required this.name,
    required this.teamId,
    required this.university,
    required this.description,
    required this.plannedActivities,
    required this.recommendedActivities,
    this.members = const [],
  });

  final String name, university, description;
  final int teamId;
  final List<Plans> plannedActivities;
  final List<Recommended> recommendedActivities;
  final List<TeamMember> members;
}

const mockTeam = <TeamData>[
  TeamData(
    name: 'Chưa gia nhập đội',
    university: '',
    teamId: 0,
    description:
    'Hãy gia nhập một đội để có thể tham gia các hoạt động tình nguyện',
    plannedActivities: [],
    recommendedActivities: [],
    members: [],
  ),
  TeamData(
    name: 'VITS - ĐHBKHN',
    university: 'Đại học Bách khoa Hà Nội',
    teamId: 1,
    description:
        'Đội tình nguyện của trường SOICTs - Kết nối sức trẻ, lan tỏa yêu thương.',
    plannedActivities: [Plans(id: 'a1', signedDate: '10/6')],
    recommendedActivities: [
      Recommended(id: 'a2', vote: 10),
      Recommended(id: 'a3', vote: 5),
    ],
    members: [
      TeamMember(
        id: 'tm1', name: 'Minh Anh', role: 'Trưởng nhóm', initials: 'MA', email: 'volunteer@vc.vn', teamId: 1,
      ),
      TeamMember(
        id: 'tm2', name: 'Hoàng Quân', role: 'Điều phối', initials: 'HQ', email: 'quan@vc.vn', teamId: 1,
      ),
      TeamMember(
        id: 'tm3', name: 'Thảo Linh', role: 'Tình nguyện viên', initials: 'TL', email: 'linh@vc.vn', teamId: 1,
      ),
      TeamMember(
        id: 'tm4', name: 'Gia Hân', role: 'Truyền thông', initials: 'GH', email: 'han@vc.vn', teamId: 1,
      ),
    ],
  ),
  TeamData(
    name: 'SVTN Sinh Phẩm',
    university: 'Đại học Bách khoa Hà Nội',
    teamId: 2,
    description: 'Đội tình nguyện của trường Hóa học và Sự sống.',
    plannedActivities: [Plans(id: 'a3', signedDate: '7/6')],
    recommendedActivities: [
      Recommended(id: 'a1', vote: 2),
      Recommended(id: 'a3', vote: 8),
    ],

    members: [
      TeamMember(
        id: 'sp1', name: 'Đỗ Tài', role: 'Trưởng nhóm', initials: 'ĐT', email: 'volunteer@vc.vn', teamId: 2,
      ),
      TeamMember(
        id: 'sp2', name: 'Khánh Linh', role: 'Điều phối', initials: 'KL', email: 'khanhlinh@vc.vn', teamId: 2,
      ),
      TeamMember(
        id: 'sp3', name: 'Hoàng Quý', role: 'Tình nguyện viên', initials: 'HQ', email: 'yungquy@vc.vn', teamId: 2,
      ),
      TeamMember(
        id: 'sp4', name: 'Hoàng Lê Tuấn Minh', role: 'Tình nguyện viên', initials: 'GH', email: 'html@vc.vn', teamId: 2,
      ),
    ],
  ),
];