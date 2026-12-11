import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/account/account_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/activity/saved_page.dart';
import 'package:vco_network/screens/admin/admin_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/team/team_page.dart';

/// Mở một trang qua Navigator để kiểm tra luồng điều hướng thật.
Widget _pusher(AppState state, Widget page) => AppScope(
  state: state,
  child: MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            key: const Key('open-page'),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => page)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ),
);

Widget _direct(AppState state, Widget page) => AppScope(
  state: state,
  child: MaterialApp(home: Scaffold(body: page)),
);

void main() {
  group('Đăng nhập (widget)', () {
    testWidgets('chọn tài khoản demo và đăng nhập thành công', (tester) async {
      final state = AppState.seeded();
      await tester.pumpWidget(_pusher(state, const AuthPage()));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('demo-admin')));
      await tester.pump();
      expect(find.text('admin@vc.vn'), findsOneWidget);

      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();
      expect(state.isAdmin, isTrue);
      expect(find.text('open'), findsOneWidget); // đã quay lại màn hình trước
    });

    testWidgets('sai mật khẩu hiển thị lỗi', (tester) async {
      final state = AppState.seeded();
      await tester.pumpWidget(_pusher(state, const AuthPage()));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'volunteer@vc.vn',
      );
      await tester.enterText(
        find.byKey(const Key('auth-password')),
        'sai-mat-khau',
      );
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth-error')), findsOneWidget);
      expect(state.isLoggedIn, isFalse);
    });

    testWidgets('đăng ký tài khoản tình nguyện viên mới', (tester) async {
      final state = AppState.seeded();
      await tester.pumpWidget(_pusher(state, const AuthPage()));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('auth-toggle-mode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('auth-name')), 'Bạn Mới');
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'banmoi@vc.vn',
      );
      await tester.enterText(find.byKey(const Key('auth-password')), '123456');
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();

      expect(state.currentUser?.name, 'Bạn Mới');
      expect(state.currentUser?.role, UserRole.volunteer);
    });
  });

  group('Đăng hoạt động (widget)', () {
    testWidgets('tổ chức gửi bài mới vào hàng chờ duyệt', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'org@vc.vn', password: '123456');

      await tester.pumpWidget(_pusher(state, const PostEditorPage()));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('post-title')),
        'Chiến dịch thử nghiệm',
      );
      await tester.enterText(
        find.byKey(const Key('post-description')),
        'Đây là mô tả đủ dài cho hoạt động kiểm thử gửi duyệt.',
      );
      await tester.enterText(
        find.byKey(const Key('post-date')),
        'Thứ bảy, 01/08',
      );
      await tester.enterText(
        find.byKey(const Key('post-url')),
        'https://forms.gle/kimthu',
      );

      await tester.tap(find.byKey(const Key('post-submit')));
      await tester.pumpAndSettle();

      final saved = state.activities
          .where((a) => a.title == 'Chiến dịch thử nghiệm')
          .single;
      expect(saved.status, PostStatus.pending);
      expect(saved.org, 'Sài Gòn Xanh');
      expect(state.publishedActivities.any((a) => a.id == saved.id), isFalse);
    });

    testWidgets('chặn liên kết đăng ký không hợp lệ', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'org@vc.vn', password: '123456');

      await tester.pumpWidget(_direct(state, const PostEditorPage()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('post-title')),
        'Hoạt động hợp lệ',
      );
      await tester.enterText(
        find.byKey(const Key('post-description')),
        'Mô tả đủ dài cho hoạt động kiểm thử liên kết.',
      );
      await tester.enterText(
        find.byKey(const Key('post-date')),
        'Thứ bảy, 01/08',
      );
      await tester.enterText(
        find.byKey(const Key('post-url')),
        'khong-phai-url',
      );

      await tester.tap(find.byKey(const Key('post-submit')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Nhập liên kết hợp lệ'), findsOneWidget);
      expect(
        state.activities.where((a) => a.title == 'Hoạt động hợp lệ'),
        isEmpty,
      );
    });
  });

  group('Quản trị (widget)', () {
    testWidgets('duyệt bài đang chờ', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');

      await tester.pumpWidget(_pusher(state, const AdminPage()));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kiểm duyệt'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('approve-a4')));
      await tester.tap(find.byKey(const Key('approve-a4')));
      await tester.pumpAndSettle();

      expect(state.activityById('a4')?.status, PostStatus.published);
    });

    testWidgets('từ chối bài và lưu lý do', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');

      await tester.pumpWidget(_pusher(state, const AdminPage(initialTab: 1)));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('reject-a4')));
      await tester.tap(find.byKey(const Key('reject-a4')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('reject-reason')),
        'Thiếu thông tin liên hệ của tổ chức.',
      );
      await tester.tap(find.byKey(const Key('reject-confirm')));
      await tester.pumpAndSettle();

      expect(state.activityById('a4')?.status, PostStatus.rejected);
      expect(state.activityById('a4')?.rejectionReason, contains('liên hệ'));
    });

    testWidgets('xử lý báo cáo vi phạm', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      expect(state.openReportCount, 2);

      await tester.pumpWidget(_pusher(state, const AdminPage(initialTab: 3)));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('resolve-r1')));
      await tester.tap(find.byKey(const Key('resolve-r1')));
      await tester.pumpAndSettle();

      expect(
        state.reports.firstWhere((r) => r.id == 'r1').status,
        ReportStatus.resolved,
      );
      expect(state.openReportCount, 1);
    });

    testWidgets('xác minh tổ chức 3 trạng thái (pending/verified/rejected)', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');

      await tester.pumpWidget(_pusher(state, const AdminPage(initialTab: 4)));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      final rejectBtn = find.byKey(const Key('verify-rejected-Sài Gòn Xanh'));
      await tester.ensureVisible(rejectBtn);
      await tester.tap(rejectBtn);
      await tester.pumpAndSettle();
      expect(state.isOrganizationVerified('Sài Gòn Xanh'), isFalse);
      expect(
        state.organizationList
            .firstWhere((o) => o.name == 'Sài Gòn Xanh')
            .verificationStatus,
        VerificationStatus.rejected,
      );
    });

    testWidgets('thêm thành viên đội vận hành', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      final before = state.teamMembers.length;

      await tester.pumpWidget(_pusher(state, const AdminPage(initialTab: 5)));
      await tester.tap(find.byKey(const Key('open-page')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('team-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('team-name')),
        'Thành Viên Mới',
      );
      await tester.tap(find.byKey(const Key('team-add-confirm')));
      await tester.pumpAndSettle();

      expect(state.teamMembers.length, before + 1);
      expect(state.teamMembers.last.name, 'Thành Viên Mới');
    });
  });

  group('Trang cá nhân và đã lưu (widget)', () {
    testWidgets('hiển thị hồ sơ và thống kê của tình nguyện viên', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.toggleSave('a1');
      state.toggleLike('a1');

      await tester.pumpWidget(_direct(state, const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.text('Minh Anh'), findsOneWidget);
      expect(find.text('Đã thích'), findsOneWidget);
      expect(find.text('Đã lưu'), findsOneWidget);
    });

    testWidgets('trang Đã lưu hiển thị hoạt động đã đánh dấu', (tester) async {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.toggleSave('a1');

      await tester.pumpWidget(_direct(state, const SavedPage()));
      await tester.pumpAndSettle();

      expect(find.text('Một buổi sáng, một bờ sông xanh'), findsOneWidget);
      expect(find.text('Đã lưu (1)'), findsOneWidget);
    });

    testWidgets('tài khoản tổ chức mới tạo được hồ sơ tổ chức ở trạng thái chờ xác minh', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.register(
        name: 'Tổ chức mới',
        email: 'neworg@vc.vn',
        password: '123456',
        role: UserRole.organization,
        organization: 'CLB Ánh Dương',
      );

      await tester.pumpWidget(_direct(state, const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('account-org-card')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('account-org-action')));
      await tester.tap(find.byKey(const Key('account-org-action')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('org-form-description')),
        'Tổ chức thiện nguyện hỗ trợ trẻ em vùng cao và bảo vệ môi trường.',
      );
      await tester.enterText(
        find.byKey(const Key('org-form-contact')),
        'Email: neworg@vc.vn | Fanpage: fb.com/anhduong | SĐT: 0901234567',
      );
      await tester.tap(find.byKey(const Key('org-form-submit')));
      await tester.pumpAndSettle();

      expect(state.myOrganization, isNotNull);
      expect(state.myOrganization?.name, 'CLB Ánh Dương');
      expect(
        state.myOrganization?.verificationStatus,
        VerificationStatus.pending,
      );
    });
  });

  group('Đội của bạn (widget)', () {
    testWidgets('user chưa có đội thấy 2 lựa chọn và tạo được đội mới', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.register(
        name: 'Người Lập Đội',
        email: 'leadernew@vc.vn',
        password: '123456',
        role: UserRole.volunteer,
      );

      await tester.pumpWidget(_direct(state, const TeamPage()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('team-onboarding-card')), findsOneWidget);
      await tester.tap(find.text('Tạo đội ngay'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('team-form-name')),
        'Đội Xanh Hà Nội',
      );
      await tester.enterText(
        find.byKey(const Key('team-form-university')),
        'Đại học Bách khoa Hà Nội',
      );
      await tester.tap(find.byKey(const Key('team-form-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Đội Xanh Hà Nội'), findsOneWidget);
      expect(find.byKey(const Key('team-invite-code')), findsOneWidget);
      expect(find.text('1 người'), findsOneWidget);
    });

    testWidgets('trưởng nhóm thấy Dự định, Đề xuất kèm bóng đèn và chốt dự định', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');

      await tester.pumpWidget(_direct(state, const TeamPage()));
      await tester.pumpAndSettle();

      expect(find.text('VITS - ĐHBKHN'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
      expect(find.byKey(const Key('team-vote-badge-a2')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('add-plan-a2')));
      await tester.tap(find.byKey(const Key('add-plan-a2')));
      await tester.pumpAndSettle();

      expect(state.isTeamPlan('a2'), isTrue);
      expect(find.byKey(const Key('team-vote-badge-a2')), findsNothing);
    });

    testWidgets('chặn tạo đội và báo lỗi đỏ * khi tên/mô tả chứa từ tục tĩu', (
      tester,
    ) async {
      final state = AppState.seeded();
      state.register(
        name: 'Sinh viên A',
        email: 'sva@vc.vn',
        password: '123456',
        role: UserRole.volunteer,
      );

      await tester.pumpWidget(_direct(state, const TeamPage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tạo đội ngay'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('team-form-name')),
        'Đội chó rách',
      );
      await tester.enterText(
        find.byKey(const Key('team-form-description')),
        'Mục tiêu súc vật',
      );
      await tester.tap(find.byKey(const Key('team-form-submit')));
      await tester.pumpAndSettle();

      expect(find.textContaining('thuần phong mỹ tục'), findsWidgets);
      expect(state.myTeam, isNull);
    });
  });
}
