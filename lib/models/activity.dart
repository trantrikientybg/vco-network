/// Trạng thái kiểm duyệt của một bài đăng cơ hội tình nguyện.
enum PostStatus { pending, published, rejected, closed }

extension PostStatusX on PostStatus {
  String get label => switch (this) {
    PostStatus.pending => 'Chờ duyệt',
    PostStatus.published => 'Đã công khai',
    PostStatus.rejected => 'Bị từ chối',
    PostStatus.closed => 'Đã đóng',
  };

  bool get isPublic => this == PostStatus.published;
}

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.org,
    required this.city,
    required this.dateText,
    required this.slots,
    required this.description,
    this.verified = true,
    this.ownerId = 'u-org',
    this.status = PostStatus.published,
    this.registrationUrl = '',
    this.skills = const [],
    this.createdAt = '10/06/2026',
    this.rejectionReason,
  });

  final String id, title, category, org, city, dateText, description;
  final int slots;
  final bool verified;
  final String ownerId;
  final PostStatus status;
  final String registrationUrl;
  final List<String> skills;
  final String createdAt;
  final String? rejectionReason;

  Activity copyWith({
    String? id,
    String? title,
    String? category,
    String? org,
    String? city,
    String? dateText,
    int? slots,
    String? description,
    bool? verified,
    String? ownerId,
    PostStatus? status,
    String? registrationUrl,
    List<String>? skills,
    String? createdAt,
    String? rejectionReason,
    bool clearRejectionReason = false,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      org: org ?? this.org,
      city: city ?? this.city,
      dateText: dateText ?? this.dateText,
      slots: slots ?? this.slots,
      description: description ?? this.description,
      verified: verified ?? this.verified,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      registrationUrl: registrationUrl ?? this.registrationUrl,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
    );
  }
}

const kCategories = [
  'Tất cả',
  'Môi trường',
  'Giáo dục',
  'Cộng đồng',
  'Y tế',
  'Sự kiện',
];

// Dữ liệu mẫu. Khi có backend: thay bằng gọi API / Supabase.
final mockActivities = <Activity>[
  const Activity(
    id: 'a1',
    title: 'Một buổi sáng, một bờ sông xanh',
    category: 'Môi trường',
    org: 'Sài Gòn Xanh',
    city: 'TP. Hồ Chí Minh',
    dateText: 'Chủ nhật, 21/06',
    slots: 40,
    description:
        'Chủ nhật này, cùng Sài Gòn Xanh nhặt rác ven sông và trả lại lối đi sạch hơn cho mọi người.\n\n'
        'Rủ một người bạn đi cùng nhé! Một buổi sáng góp sức là cách đơn giản để bắt đầu chăm sóc dòng sông của thành phố.',
    ownerId: 'u-org',
    registrationUrl: 'https://forms.gle/saigonxanh',
    skills: ['Làm việc nhóm'],
  ),
  const Activity(
    id: 'a2',
    title: 'Dạy kèm tiếng Anh cho em nhỏ',
    category: 'Giáo dục',
    org: 'CLB Sinh viên HUST',
    city: 'Hà Nội',
    dateText: 'Thứ bảy, 20/06',
    slots: 8,
    description:
        'Đồng hành cùng các em nhỏ trong buổi học tiếng Anh cuối tuần.',
    ownerId: 'u-org2',
    registrationUrl: 'https://forms.gle/hustenglish',
    skills: ['Ngoại ngữ', 'Giảng dạy'],
  ),
  const Activity(
    id: 'a3',
    title: 'Gói bánh chưng tặng người neo đơn',
    category: 'Cộng đồng',
    org: 'Hội Sinh viên Hà Nội',
    city: 'Hà Nội',
    dateText: 'Chủ nhật, 28/06',
    slots: 20,
    description: 'Cùng gói bánh và trao quà cho người neo đơn trong khu phố.',
    ownerId: 'u-org3',
    registrationUrl: 'https://forms.gle/banhchung',
    skills: ['Nấu ăn', 'Tổ chức sự kiện'],
  ),
  const Activity(
    id: 'a4',
    title: 'Trồng 200 cây xanh ven đê',
    category: 'Môi trường',
    org: 'Sài Gòn Xanh',
    city: 'TP. Hồ Chí Minh',
    dateText: 'Chủ nhật, 05/07',
    slots: 60,
    description:
        'Hoạt động trồng cây và dọn vệ sinh ven đê. Cần tình nguyện viên có sức khỏe tốt.',
    ownerId: 'u-org',
    status: PostStatus.pending,
    registrationUrl: 'https://forms.gle/trongcay',
    skills: ['Sức bền'],
    createdAt: '09/06/2026',
  ),
  const Activity(
    id: 'a5',
    title: 'Lớp học vẽ miễn phí cho trẻ em',
    category: 'Giáo dục',
    org: 'CLB Sinh viên HUST',
    city: 'Hà Nội',
    dateText: 'Thứ bảy, 11/07',
    slots: 6,
    description: 'Hướng dẫn các em nhỏ vẽ tranh và trang trí lớp học.',
    ownerId: 'u-org2',
    status: PostStatus.rejected,
    rejectionReason:
        'Thiếu thông tin liên hệ và liên kết đăng ký không hợp lệ.',
    createdAt: '08/06/2026',
  ),
];

/// Hàm thuần (không phụ thuộc UI) nên dễ viết unit test.
List<Activity> filterActivities(
  List<Activity> all, {
  String category = 'Tất cả',
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  return all.where((a) {
    final okCat = category == 'Tất cả' || a.category == category;
    final haystack =
        '${a.title} ${a.org} ${a.city} ${a.description} ${a.skills.join(' ')}'
            .toLowerCase();
    final okQ = q.isEmpty || haystack.contains(q);
    return okCat && okQ;
  }).toList();
}
