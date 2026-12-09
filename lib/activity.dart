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
  });

  final String id, title, category, org, city, dateText, description;
  final int slots;
  final bool verified;
}

const kCategories = ['Tất cả', 'Môi trường', 'Giáo dục', 'Cộng đồng'];

// Dữ liệu mẫu. Khi có backend: thay bằng gọi API / Firestore.
const mockActivities = <Activity>[
  Activity(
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
  ),
  Activity(
    id: 'a2',
    title: 'Dạy kèm tiếng Anh cho em nhỏ',
    category: 'Giáo dục',
    org: 'CLB Sinh viên HUST',
    city: 'Hà Nội',
    dateText: 'Thứ bảy, 20/06',
    slots: 8,
    description: 'Đồng hành cùng các em nhỏ trong buổi học tiếng Anh cuối tuần.',
  ),
  Activity(
    id: 'a3',
    title: 'Gói bánh chưng tặng người neo đơn',
    category: 'Cộng đồng',
    org: 'Hội Sinh viên Hà Nội',
    city: 'Hà Nội',
    dateText: 'Chủ nhật, 28/06',
    slots: 20,
    description: 'Cùng gói bánh và trao quà cho người neo đơn trong khu phố.',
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
    final okQ = q.isEmpty || '${a.title} ${a.org}'.toLowerCase().contains(q);
    return okCat && okQ;
  }).toList();
}
