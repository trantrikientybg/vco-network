import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/main.dart';
import 'package:vco_network/screens/home/explore_page.dart';
import 'package:vco_network/screens/team/team_page.dart';

void main() {
  group('UI Redesign & Centered Avenir Layout', () {
    testWidgets('Theme sử dụng font PlusJakartaSans với fallback Avenir', (
      tester,
    ) async {
      await tester.pumpWidget(VolunteerApp(initialState: AppState.seeded()));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme?.scaffoldBackgroundColor, kKemAm);
      expect(
        materialApp.theme?.textTheme.bodyMedium?.fontFamily,
        kFontFamily,
      );
      expect(
        materialApp.theme?.textTheme.bodyMedium?.fontFamilyFallback,
        contains('Avenir'),
      );
    });

    testWidgets('HomePage hiển thị đầy đủ trên màn hình rộng và di động không tràn', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(VolunteerApp(initialState: AppState.seeded()));
      await tester.pumpAndSettle();

      expect(find.text('Tìm đúng cơ hội – Kết nối đúng người'), findsOneWidget);
      expect(find.text('Hoạt động nổi bật'), findsOneWidget);
      expect(find.text('Đội tình nguyện của bạn'), findsOneWidget);
      expect(find.text('Khám phá hoạt động'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();
      expect(find.text('Hoạt động nổi bật'), findsOneWidget);
    });

    testWidgets('ExplorePage căn giữa layout và hiển thị ảnh bìa theo lĩnh vực', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        AppScope(
          state: AppState.seeded(),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(body: ExplorePage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final wraps = tester.widgetList<Wrap>(find.byType(Wrap));
      expect(
        wraps.any((w) => w.alignment == WrapAlignment.center),
        isTrue,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/Image/cover_environment.jpg',
        ),
        findsOneWidget,
      );
    });

    testWidgets('TeamPage hiển thị banner đội tùy chỉnh không tràn trên mobile', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');

      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(body: TeamPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('VITS - ĐHBKHN'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/Image/team_banner.jpg',
        ),
        findsOneWidget,
      );
    });
  });
}
