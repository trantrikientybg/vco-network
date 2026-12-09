import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:volunteer_connect/models/activity.dart';
import 'package:volunteer_connect/pages/activity_detail_page.dart';
import 'package:volunteer_connect/pages/explore_page.dart';

/// Router riêng cho test: không dùng Shell/GoogleFonts nên không cần mạng.
Widget _app({String initial = '/explore'}) {
  final router = GoRouter(initialLocation: initial, routes: [
    GoRoute(path: '/explore', builder: (c, s) => const Scaffold(body: SingleChildScrollView(child: ExplorePage()))),
    GoRoute(
      path: '/explore/:id',
      builder: (c, s) => Scaffold(body: SingleChildScrollView(child: ActivityDetailPage(id: s.pathParameters['id']!))),
    ),
  ]);
  return MaterialApp.router(routerConfig: router);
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

    test('không có kết quả khi từ khóa không khớp', () {
      expect(filterActivities(mockActivities, query: 'xyz-không-tồn-tại'), isEmpty);
    });
  });

  group('Explore (widget)', () {
    testWidgets('hiện danh sách và lọc bằng chip', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsOneWidget);
      expect(find.text('Dạy kèm tiếng Anh cho em nhỏ'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chip-Giáo dục')));
      await tester.pumpAndSettle();
      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsNothing);
      expect(find.text('Dạy kèm tiếng Anh cho em nhỏ'), findsOneWidget);
    });

    testWidgets('bấm Xem chi tiết mở trang bài đăng', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('detail-a1')));
      await tester.tap(find.byKey(const Key('detail-a1')));
      await tester.pumpAndSettle();
      expect(find.text('Đã thích'), findsOneWidget);
      expect(find.text('Đề xuất'), findsOneWidget);
    });
  });

  group('Activity detail (widget)', () {
    testWidgets('bật/tắt Thích đổi icon', (tester) async {
      await tester.pumpWidget(_app(initial: '/explore/a1'));
      await tester.pumpAndSettle();

      String iconOf(String key) {
        final img = tester.widget<Image>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Image)));
        return (img.image as AssetImage).assetName;
      }

      expect(iconOf('like'), 'assets/like.png');
      await tester.tap(find.byKey(const Key('like')));
      await tester.pump();
      expect(iconOf('like'), 'assets/like_on.png');
      await tester.tap(find.byKey(const Key('like')));
      await tester.pump();
      expect(iconOf('like'), 'assets/like.png');
    });

    testWidgets('bật Đề xuất đổi sang bóng đèn vàng', (tester) async {
      await tester.pumpWidget(_app(initial: '/explore/a1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('recommend')));
      await tester.pump();
      final img = tester.widget<Image>(find.descendant(of: find.byKey(const Key('recommend')), matching: find.byType(Image)));
      expect((img.image as AssetImage).assetName, 'assets/bulb_on.png');
    });

    testWidgets('id không tồn tại thì báo không tìm thấy', (tester) async {
      await tester.pumpWidget(_app(initial: '/explore/zzz'));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy hoạt động.'), findsOneWidget);
    });
  });
}
