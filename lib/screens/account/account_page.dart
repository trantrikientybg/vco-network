import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/admin/admin_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/organization/organization_form_page.dart';
import 'package:vco_network/widgets/responsive_card_grid.dart';
import 'package:vco_network/widgets/status_chip.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  Future<void> _openEditor(BuildContext context, {Activity? initial}) async {
    if (!await ensurePermission(context, canPost: true) || !context.mounted) {
      return;
    }
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PostEditorPage(initial: initial)),
    );
  }

  Future<void> _delete(
    BuildContext context,
    AppState state,
    Activity activity,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa bài đăng?'),
        content: Text('Bài "${activity.title}" sẽ bị xóa khỏi hệ thống.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB71C1C),
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final error = await state.deleteActivityAsync(activity.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Đã xóa bài đăng.')),
      );
    }
  }

  Future<void> _closeActivity(
    BuildContext context,
    AppState state,
    Activity activity,
  ) async {
    final error = await state.closeActivityAsync(activity.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Đã đóng bài đăng.')),
    );
  }

  Future<void> _openOrganizationForm(
    BuildContext context,
    Organization? initial,
  ) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OrganizationFormPage(initial: initial),
      ),
    );
  }

  void _openDetail(BuildContext context, Activity activity) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SafeArea(child: ActivityDetailPage(id: activity.id)),
        ),
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    AppState state,
    AppUser user,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ProfileDialog(state: state, user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final wide = MediaQuery.sizeOf(context).width >= kWide;

    if (user == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: kLine),
                boxShadow: kCardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: kBeCat,
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 34,
                      color: kXanhCoVit,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Chào mừng đến Volunteer Connect',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: kTextDeep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập để lưu hoạt động, bình chọn, gửi bài và quản lý hồ sơ của bạn.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: kMute, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const Key('account-login'),
                    onPressed: () => Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const AuthPage()),
                    ),
                    child: const Text('Đăng nhập'),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) =>
                            const AuthPage(startInRegisterMode: true),
                      ),
                    ),
                    child: const Text('Tạo tài khoản mới'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final myActivities = state.myActivities;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(wide ? 24 : 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kLine),
                  boxShadow: kCardShadow,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: kXanhCoVit,
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: kTextDeep,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.email,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: kMute,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _RoleBadge(role: user.role),
                              if (user.organization != null)
                                _Tag(
                                  icon: Icons.apartment_outlined,
                                  text: user.organization!,
                                ),
                              if (user.university != null)
                                _Tag(
                                  icon: Icons.school_outlined,
                                  text: user.university!,
                                ),
                            ],
                          ),
                          if (user.bio.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              user.bio,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kMute,
                                height: 1.5,
                              ),
                            ),
                          ],
                          if (user.skills.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final skill in user.skills)
                                  Chip(
                                    label: Text(
                                      skill,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: kXanhCoVit,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: kBeCat,
                                    side: const BorderSide(color: kLine),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (wide)
                      OutlinedButton.icon(
                        key: const Key('account-edit-profile'),
                        onPressed: () => _editProfile(context, state, user),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Sửa hồ sơ'),
                      ),
                  ],
                ),
              ),
              if (!wide) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('account-edit-profile'),
                    onPressed: () => _editProfile(context, state, user),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Sửa hồ sơ'),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ResponsiveCardGrid(
                spacing: 12,
                maxColumnsWide: 4,
                mediumBreakpoint: 520,
                wideBreakpoint: 820,
                children: [
                  _StatCard(
                    label: 'Đã thích',
                    value: state.myLikeCount,
                    icon: Icons.thumb_up_alt_outlined,
                  ),
                  _StatCard(
                    label: 'Đã đề xuất',
                    value: state.myVoteCount,
                    icon: Icons.lightbulb_outline,
                  ),
                  _StatCard(
                    label: 'Đã lưu',
                    value: state.savedActivities.length,
                    icon: Icons.bookmark_border,
                  ),
                  _StatCard(
                    label: 'Bài đăng của tôi',
                    value: myActivities.length,
                    icon: Icons.article_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (state.isAdmin) ...[
                _AdminPanel(state: state),
                const SizedBox(height: 20),
              ],
              if (user.role == UserRole.organization) ...[
                _OrganizationVerificationCard(
                  organization: state.myOrganization,
                  onAction: () => _openOrganizationForm(
                    context,
                    state.myOrganization,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              if (state.canPost()) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bài đăng của tôi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                    FilledButton.icon(
                      key: const Key('account-new-post'),
                      onPressed: () => _openEditor(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Đăng hoạt động'),
                      style: FilledButton.styleFrom(backgroundColor: kInk),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (myActivities.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kLine),
                    ),
                    child: const Text(
                      'Bạn chưa có bài đăng nào. Gửi hoạt động đầu tiên để tiếp cận tình nguyện viên.',
                      style: TextStyle(fontSize: 12, color: kMute),
                    ),
                  )
                else
                  for (final activity in myActivities)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _MyActivityRow(
                        activity: activity,
                        state: state,
                        onView: () => _openDetail(context, activity),
                        onEdit: () => _openEditor(context, initial: activity),
                        onClose: () => _closeActivity(context, state, activity),
                        onDelete: () => _delete(context, state, activity),
                        onResubmit: () async {
                          final error = await state.submitForReviewAsync(
                            activity.id,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                error ?? 'Đã gửi lại bài để kiểm duyệt.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              ],
              const SizedBox(height: 16),
              const Divider(color: kLine),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.settings_outlined, color: kInk),
                title: const Text(
                  'Cài đặt tài khoản',
                  style: TextStyle(fontSize: 14, color: kInk),
                ),
                subtitle: const Text(
                  'Bảo mật, quyền riêng tư và thông báo',
                  style: TextStyle(fontSize: 11, color: kMute),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Phần cài đặt chi tiết sẽ được bổ sung cùng backend.',
                    ),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout, color: Color(0xFFB71C1C)),
                title: const Text(
                  'Đăng xuất',
                  style: TextStyle(fontSize: 14, color: Color(0xFFB71C1C)),
                ),
                onTap: () async {
                  await state.logoutAsync();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã đăng xuất.')),
                  );
                },
              ),
              const SizedBox(height: 12),
              if (onNavigateTab != null)
                TextButton.icon(
                  onPressed: () => onNavigateTab!(1),
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: const Text('Tiếp tục khám phá hoạt động'),
                  style: TextButton.styleFrom(foregroundColor: kInk),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminPanel extends StatelessWidget {
  const _AdminPanel({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: kInk,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Wrap(
      spacing: 16,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.admin_panel_settings_outlined, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Chế độ quản trị',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Text(
          '${state.pendingCount} bài chờ duyệt · ${state.openReportCount} báo cáo mở',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        FilledButton(
          key: const Key('account-admin'),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AdminPage())),
          style: FilledButton.styleFrom(
            backgroundColor: kCamSanHo,
            foregroundColor: Colors.white,
          ),
          child: const Text('Mở bảng điều khiển'),
        ),
      ],
    ),
  );
}

class _OrganizationVerificationCard extends StatelessWidget {
  const _OrganizationVerificationCard({
    required this.organization,
    required this.onAction,
  });

  final Organization? organization;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final org = organization;
    final (badgeLabel, badgeColor, badgeBg, badgeIcon) = org == null
        ? (
            'Chưa tạo hồ sơ',
            const Color(0xFFB26A00),
            const Color(0xFFFFF3E0),
            Icons.info_outline,
          )
        : switch (org.verificationStatus) {
            VerificationStatus.verified => (
              'Đã xác minh',
              const Color(0xFF2C7A58),
              kPale,
              Icons.verified,
            ),
            VerificationStatus.pending => (
              'Đang chờ xác minh',
              const Color(0xFFB26A00),
              const Color(0xFFFFF3E0),
              Icons.hourglass_top,
            ),
            VerificationStatus.rejected => (
              'Bị từ chối',
              const Color(0xFFB71C1C),
              const Color(0xFFFFEBEE),
              Icons.gpp_bad_outlined,
            ),
          };

    return Container(
      key: const Key('account-org-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.apartment_outlined, color: kInk, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Hồ sơ tổ chức & Xác minh',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
              ),
              Container(
                key: Key(
                  'account-org-status-${org?.verificationStatus.name ?? 'none'}',
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 13, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (org == null)
            const Text(
              'Bạn chưa tạo hồ sơ tổ chức. Hãy tạo hồ sơ và cung cấp thông tin đối chiếu để có thể đăng hoạt động và nhận tích xanh xác minh.',
              style: TextStyle(fontSize: 12, color: kMute, height: 1.5),
            )
          else ...[
            Text(
              org.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
            ),
            if (org.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                org.description,
                style: const TextStyle(fontSize: 12, color: kMute, height: 1.4),
              ),
            ],
            if (org.contact.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Liên hệ đối chiếu: ${org.contact}',
                style: const TextStyle(fontSize: 11, color: kInk),
              ),
            ],
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('account-org-action'),
            onPressed: onAction,
            icon: Icon(
              org == null ? Icons.add_business_outlined : Icons.edit_outlined,
              size: 16,
            ),
            label: Text(
              org == null
                  ? 'Tạo hồ sơ tổ chức'
                  : 'Cập nhật thông tin xác minh',
            ),
            style: FilledButton.styleFrom(backgroundColor: kInk),
          ),
        ],
      ),
    );
  }
}

class _MyActivityRow extends StatelessWidget {
  const _MyActivityRow({
    required this.activity,
    required this.state,
    required this.onView,
    required this.onEdit,
    required this.onClose,
    required this.onDelete,
    required this.onResubmit,
  });

  final Activity activity;
  final AppState state;
  final VoidCallback onView, onEdit, onClose, onDelete, onResubmit;

  @override
  Widget build(BuildContext context) {
    final displayStatus = activity.effectiveStatus;
    final canEdit =
        state.isAdmin ||
        activity.status == PostStatus.pending ||
        activity.status == PostStatus.rejected;
    final canClose = displayStatus == PostStatus.published;
    final canDelete = state.canDelete(activity);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  activity.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: displayStatus),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${activity.category} · ${activity.city} · ${activity.dateText}',
            style: const TextStyle(fontSize: 11, color: kMute),
          ),
          if (activity.status == PostStatus.rejected &&
              activity.rejectionReason != null) ...[
            const SizedBox(height: 6),
            Text(
              'Lý do: ${activity.rejectionReason}',
              style: const TextStyle(fontSize: 11, color: Color(0xFFB71C1C)),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${state.likeCount(activity.id)} thích · ${state.voteCount(activity.id)} đề xuất',
                style: const TextStyle(fontSize: 11, color: kMute),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: onView, child: const Text('Xem')),
              if (canEdit)
                TextButton(onPressed: onEdit, child: const Text('Chỉnh sửa')),
              if (canClose)
                TextButton(onPressed: onClose, child: const Text('Đóng bài')),
              if (activity.status == PostStatus.rejected ||
                  activity.status == PostStatus.closed)
                TextButton(
                  onPressed: onResubmit,
                  child: const Text('Gửi duyệt lại'),
                ),
              if (canDelete)
                TextButton(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFB71C1C),
                  ),
                  child: const Text('Xóa'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: kLine),
      boxShadow: kSoftShadow,
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: kBeCat,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: kXanhCoVit),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: kTextDeep,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: kMute),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final color = switch (role) {
      UserRole.admin => const Color(0xFFB71C1C),
      UserRole.organization => const Color(0xFF1565C0),
      UserRole.volunteer => const Color(0xFF2C7A58),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        role.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: kMute),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 11, color: kMute)),
    ],
  );
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog({required this.state, required this.user});

  final AppState state;
  final AppUser user;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _organization;
  late final TextEditingController _university;
  late final TextEditingController _bio;
  late final TextEditingController _skills;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user.name);
    _organization = TextEditingController(text: widget.user.organization ?? '');
    _university = TextEditingController(text: widget.user.university ?? '');
    _bio = TextEditingController(text: widget.user.bio);
    _skills = TextEditingController(text: widget.user.skills.join(', '));
  }

  @override
  void dispose() {
    _name.dispose();
    _organization.dispose();
    _university.dispose();
    _bio.dispose();
    _skills.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.user.role;
    return AlertDialog(
      title: const Text('Sửa hồ sơ'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('profile-name'),
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  errorMaxLines: 2,
                  errorStyle: TextStyle(
                    color: Color(0xFFB71C1C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                validator: (v) =>
                    ContentFilter.validate(v, fieldLabel: 'Họ và tên'),
              ),
              if (role == UserRole.organization) ...[
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile-organization'),
                  controller: _organization,
                  decoration: const InputDecoration(
                    labelText: 'Tên tổ chức',
                    errorMaxLines: 2,
                    errorStyle: TextStyle(
                      color: Color(0xFFB71C1C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  validator: (v) =>
                      ContentFilter.validate(v, fieldLabel: 'Tên tổ chức'),
                ),
              ],
              if (role == UserRole.volunteer) ...[
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile-university'),
                  controller: _university,
                  decoration: const InputDecoration(
                    labelText: 'Trường / đơn vị',
                    errorMaxLines: 2,
                    errorStyle: TextStyle(
                      color: Color(0xFFB71C1C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  validator: (v) =>
                      ContentFilter.validate(v, fieldLabel: 'Trường / đơn vị'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile-skills'),
                  controller: _skills,
                  decoration: const InputDecoration(
                    labelText: 'Kỹ năng (phân tách bằng dấu phẩy)',
                    errorMaxLines: 2,
                    errorStyle: TextStyle(
                      color: Color(0xFFB71C1C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  validator: (v) =>
                      ContentFilter.validate(v, fieldLabel: 'Kỹ năng'),
                ),
              ],
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('profile-bio'),
                controller: _bio,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Giới thiệu ngắn',
                  errorMaxLines: 2,
                  errorStyle: TextStyle(
                    color: Color(0xFFB71C1C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                validator: (v) =>
                    ContentFilter.validate(v, fieldLabel: 'Giới thiệu ngắn'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          key: const Key('profile-save'),
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final error = await widget.state.updateProfileAsync(
              name: _name.text.trim().isEmpty
                  ? widget.user.name
                  : _name.text.trim(),
              organization: role == UserRole.organization
                  ? _organization.text.trim()
                  : null,
              university: role == UserRole.volunteer
                  ? _university.text.trim()
                  : null,
              bio: _bio.text.trim(),
              skills: role == UserRole.volunteer
                  ? _skills.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList(growable: false)
                  : null,
            );
            if (!context.mounted) return;
            Navigator.of(context).pop();
            if (error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error)));
            }
          },
          style: FilledButton.styleFrom(backgroundColor: kInk),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
