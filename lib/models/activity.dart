import 'package:vco_network/models/organization.dart';

/// Trạng thái kiểm duyệt / vòng đời của một cơ hội tình nguyện.
enum PostStatus { pending, published, rejected, closed, expired }

extension PostStatusX on PostStatus {
  String get label => switch (this) {
    PostStatus.pending => 'Chờ duyệt',
    PostStatus.published => 'Đã công khai',
    PostStatus.rejected => 'Bị từ chối',
    PostStatus.closed => 'Đã đóng',
    PostStatus.expired => 'Đã hết hạn',
  };

  String get dbValue => name;

  bool get isPublic => this == PostStatus.published;
}

PostStatus postStatusFromString(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'published':
      return PostStatus.published;
    case 'rejected':
      return PostStatus.rejected;
    case 'closed':
      return PostStatus.closed;
    case 'expired':
      return PostStatus.expired;
    case 'pending':
    default:
      return PostStatus.pending;
  }
}

/// Bộ lọc thời gian trên màn Khám phá.
enum TimeFilter { all, weekend, next7Days, thisMonth }

extension TimeFilterX on TimeFilter {
  String get label => switch (this) {
    TimeFilter.all => 'Tất cả',
    TimeFilter.weekend => 'Cuối tuần',
    TimeFilter.next7Days => '7 ngày tới',
    TimeFilter.thisMonth => 'Tháng này',
  };
}

/// Model cơ hội tình nguyện khớp bảng `public.opportunities` (join `organizations(*)`).
class Activity {
  Activity({
    required this.id,
    required this.title,
    required this.category,
    String? org,
    String? location,
    String? city,
    required this.dateText,
    required this.slots,
    this.registeredCount = 0,
    required this.description,
    this.organizationId = '',
    this.organization,
    DateTime? startTime,
    DateTime? endTime,
    this.imageUrl,
    bool? verified,
    this.ownerId = 'u-org',
    this.status = PostStatus.published,
    this.registrationUrl = '',
    this.skills = const [],
    this.createdAt = '10/06/2026',
    this.createdAtDate,
    this.rejectionReason,
  }) : _org = org ?? organization?.name ?? '',
       _verified = verified ?? organization?.isVerified ?? true,
       location = location ?? city ?? '',
       startTime = startTime ?? DateTime(2027, 6, 20, 8, 0),
       endTime = endTime ?? DateTime(2027, 6, 20, 17, 0);

  final String id;
  final String organizationId;
  final Organization? organization;
  final String title;
  final String category;
  final String _org;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String dateText;
  final String description;
  final String? imageUrl;
  final int slots;
  final int registeredCount;
  final bool _verified;
  final String ownerId;
  final PostStatus status;
  final String registrationUrl;
  final List<String> skills;
  final String createdAt;
  final DateTime? createdAtDate;
  final String? rejectionReason;

  /// Getter tương thích ngược với các màn hình cũ.
  String get org =>
      organization?.name.isNotEmpty == true ? organization!.name : _org;

  /// Getter tương thích ngược: ưu tiên trạng thái xác minh của `Organization`.
  bool get verified =>
      organization != null ? organization!.isVerified : _verified;

  /// Getter tương thích ngược cho địa điểm.
  String get city => location;

  /// Chuỗi hiển thị gọn số lượng người tham gia dạng `registeredCount/slots`.
  String get slotsSummary => '$registeredCount/$slots';

  /// Trạng thái hiển thị hiệu lực: nếu bài đang `published` nhưng đã quá `endTime`
  /// thì xem như `expired`.
  PostStatus get effectiveStatus {
    if (status == PostStatus.published && endTime.isBefore(DateTime.now())) {
      return PostStatus.expired;
    }
    return status;
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    final orgRaw = json['organizations'];
    Organization? parsedOrg;
    if (orgRaw is Map<String, dynamic>) {
      parsedOrg = Organization.fromJson(orgRaw);
    } else if (orgRaw is Map) {
      parsedOrg = Organization.fromJson(Map<String, dynamic>.from(orgRaw));
    }

    final parsedStart = json['start_time'] != null
        ? DateTime.tryParse(json['start_time'].toString())?.toLocal()
        : null;
    final parsedEnd = json['end_time'] != null
        ? DateTime.tryParse(json['end_time'].toString())?.toLocal()
        : null;
    final start = parsedStart ?? DateTime.now();
    final end = parsedEnd ?? start.add(const Duration(hours: 4));

    final rawDateText = (json['date_text'] ?? '').toString().trim();
    final formattedDateText = rawDateText.isNotEmpty
        ? rawDateText
        : _formatShortDate(start);

    final rawSkills = json['skills'];
    final parsedSkills = rawSkills is List
        ? rawSkills
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final rawCreatedAt = json['created_at']?.toString();
    final createdDate = rawCreatedAt != null
        ? DateTime.tryParse(rawCreatedAt)?.toLocal()
        : null;

    final rawImageUrl = json['image_url']?.toString().trim();

    return Activity(
      id: (json['id'] ?? '').toString(),
      organizationId: (json['organization_id'] ?? parsedOrg?.id ?? '')
          .toString(),
      organization: parsedOrg,
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      org: parsedOrg?.name ?? (json['org'] ?? '').toString(),
      location: (json['location'] ?? json['city'] ?? '').toString(),
      startTime: start,
      endTime: end,
      dateText: formattedDateText,
      slots: (json['slots'] as num?)?.toInt() ?? 0,
      registeredCount: (json['registered_count'] as num?)?.toInt() ?? 0,
      description: (json['description'] ?? '').toString(),
      imageUrl: (rawImageUrl != null && rawImageUrl.isNotEmpty)
          ? rawImageUrl
          : null,
      verified: parsedOrg?.isVerified ?? (json['verified'] as bool? ?? false),
      ownerId: (json['owner_id'] ?? '').toString(),
      status: postStatusFromString(json['status']?.toString()),
      registrationUrl: (json['registration_url'] ?? '').toString(),
      skills: parsedSkills,
      createdAt: createdDate != null
          ? _formatShortDate(createdDate)
          : (rawCreatedAt ?? ''),
      createdAtDate: createdDate,
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }

  static String _formatShortDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Activity copyWith({
    String? id,
    String? organizationId,
    Organization? organization,
    String? title,
    String? category,
    String? org,
    String? location,
    String? city,
    DateTime? startTime,
    DateTime? endTime,
    String? dateText,
    int? slots,
    int? registeredCount,
    String? description,
    String? imageUrl,
    bool? verified,
    String? ownerId,
    PostStatus? status,
    String? registrationUrl,
    List<String>? skills,
    String? createdAt,
    DateTime? createdAtDate,
    String? rejectionReason,
    bool clearRejectionReason = false,
  }) {
    final nextOrg = organization ?? this.organization;
    return Activity(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organization: verified != null && nextOrg != null
          ? nextOrg.copyWith(
              verificationStatus: verified
                  ? VerificationStatus.verified
                  : VerificationStatus.pending,
            )
          : nextOrg,
      title: title ?? this.title,
      category: category ?? this.category,
      org: org ?? _org,
      location: location ?? city ?? this.location,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      dateText: dateText ?? this.dateText,
      slots: slots ?? this.slots,
      registeredCount: registeredCount ?? this.registeredCount,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      verified: verified ?? _verified,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      registrationUrl: registrationUrl ?? this.registrationUrl,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      createdAtDate: createdAtDate ?? this.createdAtDate,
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

// Dữ liệu tổ chức mẫu dùng cho chế độ test offline (`AppState.seeded()`).
final mockOrganizations = <Organization>[
  const Organization(
    id: 'org-sgx',
    ownerId: 'u-org',
    name: 'Sài Gòn Xanh',
    description:
        'Nhóm tình nguyện trẻ vì môi trường, tập trung dọn dẹp kênh rạch và trồng cây xanh tại đô thị.',
    contact: 'org@vc.vn',
    verificationStatus: VerificationStatus.verified,
  ),
  const Organization(
    id: 'org-hust',
    ownerId: 'u-org2',
    name: 'CLB Sinh viên HUST',
    description:
        'Câu lạc bộ tình nguyện của sinh viên Đại học Bách khoa Hà Nội, chuyên các dự án giáo dục cộng đồng.',
    contact: 'hust@vc.vn',
    verificationStatus: VerificationStatus.verified,
  ),
  const Organization(
    id: 'org-hsv',
    ownerId: 'u-org3',
    name: 'Hội Sinh viên Hà Nội',
    description:
        'Kết nối sinh viên các trường đại học tại Hà Nội với các hoạt động thiện nguyện cộng đồng.',
    contact: 'hsv@vc.vn',
    verificationStatus: VerificationStatus.verified,
  ),
];

// Dữ liệu mẫu dùng cho chế độ test offline (`AppState.seeded()`).
final mockActivities = <Activity>[
  Activity(
    id: 'a1',
    organizationId: 'org-sgx',
    organization: mockOrganizations[0],
    title: 'Một buổi sáng, một bờ sông xanh',
    category: 'Môi trường',
    org: 'Sài Gòn Xanh',
    location: 'TP. Hồ Chí Minh',
    startTime: DateTime(2027, 6, 20, 7, 30),
    endTime: DateTime(2027, 6, 20, 11, 30),
    dateText: 'Chủ nhật, 21/06',
    slots: 40,
    registeredCount: 18,
    description:
        'Chủ nhật này, cùng Sài Gòn Xanh nhặt rác ven sông và trả lại lối đi sạch hơn cho mọi người.\n\n'
        'Rủ một người bạn đi cùng nhé! Một buổi sáng góp sức là cách đơn giản để bắt đầu chăm sóc dòng sông của thành phố.',
    ownerId: 'u-org',
    registrationUrl: 'https://forms.gle/saigonxanh',
    skills: ['Làm việc nhóm'],
    createdAtDate: DateTime(2026, 6, 10, 10, 0),
  ),
  Activity(
    id: 'a2',
    organizationId: 'org-hust',
    organization: mockOrganizations[1],
    title: 'Dạy kèm tiếng Anh cho em nhỏ',
    category: 'Giáo dục',
    org: 'CLB Sinh viên HUST',
    location: 'Hà Nội',
    startTime: DateTime(2027, 6, 19, 14, 0),
    endTime: DateTime(2027, 6, 19, 17, 0),
    dateText: 'Thứ bảy, 20/06',
    slots: 8,
    registeredCount: 5,
    description:
        'Đồng hành cùng các em nhỏ trong buổi học tiếng Anh cuối tuần.',
    ownerId: 'u-org2',
    registrationUrl: 'https://forms.gle/hustenglish',
    skills: ['Ngoại ngữ', 'Giảng dạy'],
    createdAtDate: DateTime(2026, 6, 10, 9, 0),
  ),
  Activity(
    id: 'a3',
    organizationId: 'org-hsv',
    organization: mockOrganizations[2],
    title: 'Gói bánh chưng tặng người neo đơn',
    category: 'Cộng đồng',
    org: 'Hội Sinh viên Hà Nội',
    location: 'Hà Nội',
    startTime: DateTime(2027, 6, 27, 8, 0),
    endTime: DateTime(2027, 6, 27, 16, 0),
    dateText: 'Chủ nhật, 28/06',
    slots: 20,
    registeredCount: 12,
    description: 'Cùng gói bánh và trao quà cho người neo đơn trong khu phố.',
    ownerId: 'u-org3',
    registrationUrl: 'https://forms.gle/banhchung',
    skills: ['Nấu ăn', 'Tổ chức sự kiện'],
    createdAtDate: DateTime(2026, 6, 10, 8, 0),
  ),
  Activity(
    id: 'a4',
    organizationId: 'org-sgx',
    organization: mockOrganizations[0],
    title: 'Trồng 200 cây xanh ven đê',
    category: 'Môi trường',
    org: 'Sài Gòn Xanh',
    location: 'TP. Hồ Chí Minh',
    startTime: DateTime(2027, 7, 4, 7, 0),
    endTime: DateTime(2027, 7, 4, 11, 30),
    dateText: 'Chủ nhật, 05/07',
    slots: 60,
    registeredCount: 0,
    description:
        'Hoạt động trồng cây và dọn vệ sinh ven đê. Cần tình nguyện viên có sức khỏe tốt.',
    ownerId: 'u-org',
    status: PostStatus.pending,
    registrationUrl: 'https://forms.gle/trongcay',
    skills: ['Sức bền'],
    createdAt: '09/06/2026',
    createdAtDate: DateTime(2026, 6, 9, 8, 0),
  ),
  Activity(
    id: 'a5',
    organizationId: 'org-hust',
    organization: mockOrganizations[1],
    title: 'Lớp học vẽ miễn phí cho trẻ em',
    category: 'Giáo dục',
    org: 'CLB Sinh viên HUST',
    location: 'Hà Nội',
    startTime: DateTime(2027, 7, 10, 9, 0),
    endTime: DateTime(2027, 7, 10, 11, 30),
    dateText: 'Thứ bảy, 11/07',
    slots: 6,
    registeredCount: 0,
    description: 'Hướng dẫn các em nhỏ vẽ tranh và trang trí lớp học.',
    ownerId: 'u-org2',
    status: PostStatus.rejected,
    rejectionReason:
        'Thiếu thông tin liên hệ và liên kết đăng ký không hợp lệ.',
    createdAt: '08/06/2026',
    createdAtDate: DateTime(2026, 6, 8, 8, 0),
  ),
];

/// Hàm thuần (không phụ thuộc UI) hỗ trợ lọc kết hợp theo danh mục, địa điểm,
/// thời gian và từ khóa.
List<Activity> filterActivities(
  List<Activity> all, {
  String category = 'Tất cả',
  String location = 'Tất cả',
  TimeFilter timeFilter = TimeFilter.all,
  String query = '',
  DateTime? now,
}) {
  final q = query.trim().toLowerCase();
  final ref = now ?? DateTime.now();

  bool matchesTime(Activity a) {
    switch (timeFilter) {
      case TimeFilter.all:
        return true;
      case TimeFilter.weekend:
        final isWeekendDay =
            a.startTime.weekday == DateTime.saturday ||
            a.startTime.weekday == DateTime.sunday;
        return isWeekendDay && !a.endTime.isBefore(ref);
      case TimeFilter.next7Days:
        final limit = ref.add(const Duration(days: 7));
        return !a.endTime.isBefore(ref) && !a.startTime.isAfter(limit);
      case TimeFilter.thisMonth:
        final monthStart = DateTime(ref.year, ref.month, 1);
        final monthEnd = DateTime(ref.year, ref.month + 1, 1);
        return !a.endTime.isBefore(monthStart) &&
            a.startTime.isBefore(monthEnd);
    }
  }

  return all.where((a) {
    final okCat = category == 'Tất cả' || a.category == category;
    final okLoc =
        location == 'Tất cả' ||
        location == 'Tất cả địa điểm' ||
        a.location.trim().toLowerCase() == location.trim().toLowerCase();
    final okTime = matchesTime(a);
    final haystack =
        '${a.title} ${a.org} ${a.location} ${a.description} ${a.skills.join(' ')}'
            .toLowerCase();
    final okQ = q.isEmpty || haystack.contains(q);
    return okCat && okLoc && okTime && okQ;
  }).toList();
}
