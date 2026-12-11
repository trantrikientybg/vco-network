import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/models/activity.dart';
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

    testWidgets('bấm Xem chi tiết mở trang bài đăng', (tester) async {
      await tester.pumpWidget(_app(const ExplorePage()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('detail-a1')));
      await tester.tap(find.byKey(const Key('detail-a1')));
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
  });
}
