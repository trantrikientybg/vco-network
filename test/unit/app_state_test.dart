import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/models/activity.dart';

void main() {
  group('Xác thực', () {
    test('đăng nhập đúng tài khoản demo', () {
      final state = AppState.seeded();
      final error = state.login(email: 'admin@vc.vn', password: '123456');
      expect(error, isNull);
      expect(state.currentUser?.role, UserRole.admin);
      expect(state.isAdmin, isTrue);
    });

    test('sai mật khẩu trả về lỗi và không tạo phiên', () {
      final state = AppState.seeded();
      final error = state.login(email: 'admin@vc.vn', password: 'sai-mat-khau');
      expect(error, isNotNull);
      expect(state.isLoggedIn, isFalse);
    });

    test('đăng xuất xóa phiên hiện tại', () {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.logout();
      expect(state.isLoggedIn, isFalse);
    });

    test('đăng ký tổ chức cần tên tổ chức và không cho tạo admin', () {
      final state = AppState.seeded();
      final missingOrg = state.register(
        name: 'Người mới',
        email: 'new@vc.vn',
        password: '123456',
        role: UserRole.organization,
      );
      expect(missingOrg, isNotNull);

      final admin = state.register(
        name: 'Admin tự phong',
        email: 'fakeadmin@vc.vn',
        password: '123456',
        role: UserRole.admin,
      );
      expect(admin, isNotNull);

      final ok = state.register(
        name: 'Người mới',
        email: 'new@vc.vn',
        password: '123456',
        role: UserRole.volunteer,
      );
      expect(ok, isNull);
      expect(state.isLoggedIn, isTrue);
    });

    test('không cho đăng ký trùng email', () {
      final state = AppState.seeded();
      final error = state.register(
        name: 'Trùng email',
        email: 'volunteer@vc.vn',
        password: '123456',
        role: UserRole.volunteer,
      );
      expect(error, 'Email này đã được sử dụng.');
    });
  });

  group('Lượt thích và bình chọn', () {
    test('mỗi người chỉ tính một lượt và có thể bỏ thích', () {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      final before = state.likeCount('a1');

      expect(state.toggleLike('a1'), isTrue);
      expect(state.likeCount('a1'), before + 1);
      expect(state.isLiked('a1'), isTrue);

      state.toggleLike('a1');
      expect(state.likeCount('a1'), before);
      expect(state.isLiked('a1'), isFalse);
    });

    test('hai người khác nhau tạo hai lượt', () {
      final state = AppState.seeded();
      final before = state.voteCount('a2');

      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.toggleVote('a2');
      state.logout();

      state.login(email: 'org@vc.vn', password: '123456');
      state.toggleVote('a2');

      expect(state.voteCount('a2'), before + 2);
    });

    test('khách chưa đăng nhập không thể thích hoặc lưu', () {
      final state = AppState.seeded();
      expect(state.toggleLike('a1'), isFalse);
      expect(state.toggleVote('a1'), isFalse);
      expect(state.toggleSave('a1'), isFalse);
      expect(state.likeCount('a1'), 12);
    });

    test('lưu hoạt động theo từng người dùng', () {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.toggleSave('a1');
      expect(state.isSaved('a1'), isTrue);
      expect(state.savedActivities.map((a) => a.id), contains('a1'));

      state.logout();
      state.login(email: 'org@vc.vn', password: '123456');
      expect(state.isSaved('a1'), isFalse);
    });
  });

  group('Kiểm duyệt bài đăng', () {
    test('bài mới của tổ chức vào hàng chờ, chưa xuất hiện công khai', () {
      final state = AppState.seeded();
      state.login(email: 'org@vc.vn', password: '123456');
      final activity = Activity(
        id: state.nextActivityId(),
        title: 'Hoạt động kiểm thử',
        category: 'Giáo dục',
        org: 'Sài Gòn Xanh',
        city: 'Hà Nội',
        dateText: 'Thứ bảy, 01/08',
        slots: 10,
        description: 'Mô tả đủ dài cho hoạt động kiểm thử gửi duyệt.',
        registrationUrl: 'https://forms.gle/test',
        ownerId: 'u-org',
      );

      state.saveActivity(activity);
      final saved = state.activityById(activity.id);
      expect(saved?.status, PostStatus.pending);
      expect(
        state.publishedActivities.any((a) => a.id == activity.id),
        isFalse,
      );
    });

    test('quản trị viên duyệt bài thì bài xuất hiện công khai', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      expect(state.publishedActivities.any((a) => a.id == 'a4'), isFalse);
      state.approveActivity('a4');
      expect(state.activityById('a4')?.status, PostStatus.published);
      expect(state.publishedActivities.any((a) => a.id == 'a4'), isTrue);
    });

    test('từ chối lưu lý do và có thể gửi duyệt lại', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      state.rejectActivity('a4', 'Thiếu thông tin liên hệ.');
      expect(state.activityById('a4')?.status, PostStatus.rejected);
      expect(
        state.activityById('a4')?.rejectionReason,
        'Thiếu thông tin liên hệ.',
      );

      state.submitForReview('a4');
      expect(state.activityById('a4')?.status, PostStatus.pending);
      expect(state.activityById('a4')?.rejectionReason, isNull);
    });

    test('không phải admin thì không thể duyệt hoặc đóng bài', () {
      final state = AppState.seeded();
      state.login(email: 'org@vc.vn', password: '123456');
      state.approveActivity('a4');
      state.closeActivity('a1');
      expect(state.activityById('a4')?.status, PostStatus.pending);
      expect(state.activityById('a1')?.status, PostStatus.published);
    });

    test('chỉ chủ bài hoặc admin mới quản lý được bài', () {
      final state = AppState.seeded();
      final activity = state.activityById('a1')!;

      state.login(email: 'volunteer@vc.vn', password: '123456');
      expect(state.canManage(activity), isFalse);

      state.login(email: 'org@vc.vn', password: '123456');
      expect(state.canManage(activity), isTrue);

      state.login(email: 'admin@vc.vn', password: '123456');
      expect(state.canManage(activity), isTrue);
    });

    test('admin có thể đóng và mở lại bài', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      state.closeActivity('a1');
      expect(state.activityById('a1')?.status, PostStatus.closed);
      state.reopenActivity('a1');
      expect(state.activityById('a1')?.status, PostStatus.published);
    });
  });

  group('Báo cáo vi phạm', () {
    test('người dùng gửi báo cáo một lần cho mỗi bài', () {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      final before = state.openReportCount;

      final first = state.addReport('a1', 'Nội dung có dấu hiệu spam.');
      expect(first, isNotNull);
      expect(state.openReportCount, before + 1);

      final duplicate = state.addReport('a1', 'Báo cáo lần hai.');
      expect(duplicate, isNull);
      expect(state.openReportCount, before + 1);
    });

    test('admin xử lý hoặc bỏ qua báo cáo', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      state.resolveReport('r1');
      expect(
        state.reports.firstWhere((r) => r.id == 'r1').status,
        ReportStatus.resolved,
      );

      state.dismissReport('r2');
      expect(
        state.reports.firstWhere((r) => r.id == 'r2').status,
        ReportStatus.dismissed,
      );
      expect(state.openReportCount, 0);
    });

    test('không phải admin không thể xử lý báo cáo', () {
      final state = AppState.seeded();
      state.login(email: 'volunteer@vc.vn', password: '123456');
      state.resolveReport('r1');
      expect(
        state.reports.firstWhere((r) => r.id == 'r1').status,
        ReportStatus.open,
      );
    });
  });

  group('Tổ chức và đội vận hành', () {
    test('xác minh tổ chức cập nhật toàn bộ bài đăng của tổ chức', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      state.setOrganizationVerified('Sài Gòn Xanh', false);
      expect(state.isOrganizationVerified('Sài Gòn Xanh'), isFalse);
      expect(
        state.activities
            .where((a) => a.org == 'Sài Gòn Xanh')
            .every((a) => !a.verified),
        isTrue,
      );
    });

    test('thêm, đổi vai trò và xóa thành viên đội', () {
      final state = AppState.seeded();
      state.login(email: 'admin@vc.vn', password: '123456');
      final before = state.teamMembers.length;

      state.addTeamMember(name: 'Người kiểm thử', role: 'Tình nguyện viên');
      expect(state.teamMembers.length, before + 1);
      final added = state.teamMembers.last;

      state.updateTeamMemberRole(added.id, 'Điều phối');
      expect(state.teamMembers.last.role, 'Điều phối');

      state.removeTeamMember(added.id);
      expect(state.teamMembers.length, before);
    });

    test('người không phải admin không thay đổi được đội', () {
      final state = AppState.seeded();
      state.login(email: 'org@vc.vn', password: '123456');
      final before = state.teamMembers.length;
      state.addTeamMember(name: 'Không được phép', role: 'Thành viên');
      expect(state.teamMembers.length, before);
    });
  });
}
