import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/home/explore_page.dart';

/// Bọc màn hình trong AppScope + MaterialApp để test không cần mạng.
Widget _app(Widget home, {AppState? state}) {
  final appState = state ?? AppState.seeded();
  return AppScope(
    state: appState,
    child: MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: home)),
    ),
  );
}

void main() {
  group('filterActivities (unit)', () {
    test('Tất cả trả về toàn bộ', () {
      expect(filterActivities(mockActivities).length, mockActivities.length);
    });

    test('lọc theo danh mục', () {
      final r = filterActivities(mockActivities, category: 'Môi trường');
      expect(r, isNotEmpty);
      expect(r.every((a) => a.category == 'Môi trường'), isTrue);
    });

    test('tìm theo từ khóa, không phân biệt hoa thường', () {
      final r = filterActivities(mockActivities, query: 'SÀI GÒN');
      expect(r.map((a) => a.id), contains('a1'));
    });

    test('tìm được theo kỹ năng và địa điểm', () {
      expect(
        filterActivities(mockActivities, query: 'ngoại ngữ').map((a) => a.id),
        contains('a2'),
      );
      expect(filterActivities(mockActivities, query: 'đà nẵng'), isEmpty);
    });

    test('không có kết quả khi từ khóa không khớp', () {
      expect(
        filterActivities(mockActivities, query: 'xyz-không-tồn-tại'),
        isEmpty,
      );
    });

    test('lọc kết hợp theo địa điểm và thời gian', () {
      final ref = DateTime(2027, 6, 16, 10, 0); // Thứ Tư 16/06/2027
      final hanoi = filterActivities(mockActivities, location: 'Hà Nội');
      expect(hanoi.every((a) => a.location == 'Hà Nội'), isTrue);

      final sampleWithWeekdayAndPast = [
        ...mockActivities,
        Activity(
          id: 'weekday-1',
          title: 'Sự kiện Thứ Sáu',
          category: 'Cộng đồng',
          location: 'Hà Nội',
          startTime: DateTime(2027, 6, 18, 9, 0), // Thứ Sáu
          endTime: DateTime(2027, 6, 18, 12, 0),
          dateText: 'Thứ Sáu, 18/06',
          slots: 10,
          description: 'Mô tả',
        ),
        Activity(
          id: 'past-weekend',
          title: 'Sự kiện Thứ Bảy đã qua',
          category: 'Cộng đồng',
          location: 'Hà Nội',
          startTime: DateTime(2027, 6, 12, 9, 0), // Thứ Bảy tuần trước
          endTime: DateTime(2027, 6, 12, 12, 0),
          dateText: 'Thứ Bảy, 12/06',
          slots: 10,
          description: 'Mô tả',
        ),
      ];

      final weekend = filterActivities(
        sampleWithWeekdayAndPast,
        timeFilter: TimeFilter.weekend,
        now: ref,
      );
      // Lấy mọi sự kiện Thứ Bảy / Chủ Nhật sắp tới (19/06, 20/06, 27/06...)
      expect(weekend.map((a) => a.id), containsAll(['a1', 'a2', 'a3']));
      expect(weekend.map((a) => a.id), isNot(contains('weekday-1')));
      expect(weekend.map((a) => a.id), isNot(contains('past-weekend')));

      final next7 = filterActivities(
        mockActivities,
        location: 'Hà Nội',
        timeFilter: TimeFilter.next7Days,
        now: ref,
      );
      expect(next7.map((a) => a.id), equals(['a2']));

      final thisMonth = filterActivities(
        mockActivities,
        timeFilter: TimeFilter.thisMonth,
        now: ref,
      );
      expect(thisMonth.map((a) => a.id), containsAll(['a1', 'a2', 'a3']));
      expect(thisMonth.map((a) => a.id), isNot(contains('a4')));
    });

    test('effectiveStatus chuyển sang expired khi quá endTime và parse fromJson', () {
      final parsed = Activity.fromJson({
        'id': 'opp-1',
        'organization_id': 'org-1',
        'owner_id': 'u-1',
        'title': 'Sự kiện đã qua',
        'description': 'Mô tả',
        'location': 'Hà Nội',
        'start_time': '2020-01-01T08:00:00Z',
        'end_time': '2020-01-01T12:00:00Z',
        'date_text': '01/01/2020',
        'category': 'Cộng đồng',
        'registration_url': 'https://example.com',
        'slots': 10,
        'skills': ['Giao tiếp'],
        'status': 'published',
        'organizations': {
          'id': 'org-1',
          'name': 'Tổ chức mẫu',
          'description': 'Giới thiệu',
          'contact': 'contact@example.com',
          'verification_status': 'verified',
        },
      });
      expect(parsed.organization?.verificationStatus, VerificationStatus.verified);
      expect(parsed.org, 'Tổ chức mẫu');
      expect(parsed.verified, isTrue);
      expect(parsed.effectiveStatus, PostStatus.expired);
    });
  });

  group('Explore (widget)', () {
    testWidgets('chỉ hiển thị bài đã công khai và lọc bằng chip', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const ExplorePage()));
      await tester.pumpAndSettle();
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsOneWidget);
      expect(find.text('Dạy kèm tiếng Anh cho em nhỏ'), findsOneWidget);
      // a4 đang chờ duyệt nên không xuất hiện công khai.
      expect(find.text('Trồng 200 cây xanh ven đê'), findsNothing);

      await tester.tap(find.byKey(const Key('chip-Giáo dục')));
      await tester.pumpAndSettle();
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsNothing);
      expect(find.text('Dạy kèm tiếng Anh cho em nhỏ'), findsOneWidget);
    });

    testWidgets('tìm kiếm theo từ khóa', (tester) async {
      await tester.pumpWidget(_app(const ExplorePage()));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('explore-search')),
        'bánh chưng',
      );
      await tester.pumpAndSettle();
      expect(find.text('Gói bánh chưng tặng người neo đơn'), findsOneWidget);
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsNothing);
    });

    testWidgets('bấm bất kỳ đâu trên thẻ mở trang chi tiết và hiển thị registered/slots gọn', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const ExplorePage()));
      await tester.pumpAndSettle();

      expect(find.text('18/40'), findsOneWidget);
      expect(find.text('40 chỗ'), findsNothing);

      await tester.tap(find.text('Một buổi sáng, một bờ sông xanh'));
      await tester.pumpAndSettle();
      expect(find.text('Đã thích'), findsOneWidget);
      expect(find.text('Đề xuất'), findsOneWidget);
      expect(find.text('Đăng ký tham gia'), findsOneWidget);
    });
  });

  group('Activity detail (widget)', () {
    testWidgets('bật/tắt Thích đổi icon và cập nhật bộ đếm', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      final before = state.likeCount('a1');

      await tester.pumpWidget(
        _app(const ActivityDetailPage(id: 'a1'), state: state),
      );
      await tester.pumpAndSettle();

      String iconOf(String key) {
        final img = tester.widget<Image>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Image),
          ),
        );
        return (img.image as AssetImage).assetName;
      }

      expect(iconOf('like'), 'assets/Image/like.png');
      await tester.ensureVisible(find.byKey(const Key('like')));
      await tester.tap(find.byKey(const Key('like')));
      await tester.pump();
      expect(iconOf('like'), 'assets/Image/like_on.png');
      expect(state.likeCount('a1'), before + 1);

      await tester.tap(find.byKey(const Key('like')));
      await tester.pump();
      expect(iconOf('like'), 'assets/Image/like.png');
      expect(state.likeCount('a1'), before);
    });

    testWidgets('bật Đề xuất đổi sang bóng đèn vàng và tăng lượt', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      final before = state.voteCount('a1');

      await tester.pumpWidget(
        _app(const ActivityDetailPage(id: 'a1'), state: state),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('recommend')));
      await tester.tap(find.byKey(const Key('recommend')));
      await tester.pump();
      final img = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const Key('recommend')),
          matching: find.byType(Image),
        ),
      );
      expect((img.image as AssetImage).assetName, 'assets/Image/bulb_on.png');
      expect(state.voteCount('a1'), before + 1);
    });

    testWidgets('khách chưa đăng nhập được yêu cầu đăng nhập khi thích', (
      tester,
    ) async {
      final state = AppState.seeded();
      await tester.pumpWidget(
        _app(const ActivityDetailPage(id: 'a1'), state: state),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('like')));
      await tester.tap(find.byKey(const Key('like')));
      await tester.pumpAndSettle();
      expect(find.text('Đăng nhập'), findsWidgets);
      expect(state.likeCount('a1'), 12);
    });

    testWidgets('id không tồn tại thì báo không tìm thấy', (tester) async {
      await tester.pumpWidget(_app(const ActivityDetailPage(id: 'zzz')));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy hoạt động.'), findsOneWidget);
    });

    testWidgets('bấm tên tổ chức mở trang Hồ sơ tổ chức', (tester) async {
      await tester.pumpWidget(_app(const ActivityDetailPage(id: 'a1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('detail-org')));
      await tester.pumpAndSettle();

      expect(find.text('Sài Gòn Xanh'), findsWidgets);
      expect(
        find.byKey(const Key('org-verification-verified')),
        findsOneWidget,
      );
      expect(find.textContaining('org@vc.vn'), findsOneWidget);
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsOneWidget);
    });
  });
}
