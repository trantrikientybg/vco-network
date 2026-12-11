import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/widgets/status_chip.dart';

const kTeamRoles = [
  'Trưởng nhóm',
  'Điều phối',
  'Tình nguyện viên',
  'Truyền thông',
  'Thành viên',
];

class AdminPage extends StatelessWidget {
  const AdminPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quản trị hệ thống')),
        body: const Center(
          child: Text('Bạn không có quyền truy cập trang quản trị.'),
        ),
      );
    }
    return DefaultTabController(
      length: 6,
      initialIndex: initialTab.clamp(0, 5).toInt(),
      child: Scaffold(
        backgroundColor: kPale,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: kInk,
          title: const Text('Bảng điều khiển quản trị'),
          actions: [
            if (state.isSupabaseMode)
              IconButton(
                key: const Key('admin-refresh'),
                tooltip: 'Tải lại dữ liệu từ Supabase',
                onPressed: state.isLoading ? null : state.refresh,
                icon: state.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            labelColor: kInk,
            unselectedLabelColor: kMute,
            indicatorColor: kInk,
            tabs: [
              Tab(
                icon: Icon(Icons.dashboard_outlined, size: 18),
                text: 'Tổng quan',
              ),
              Tab(
                icon: Icon(Icons.fact_check_outlined, size: 18),
                text: 'Kiểm duyệt',
              ),
              Tab(
                icon: Icon(Icons.article_outlined, size: 18),
                text: 'Bài đăng',
              ),
              Tab(icon: Icon(Icons.flag_outlined, size: 18), text: 'Báo cáo'),
              Tab(
                icon: Icon(Icons.verified_outlined, size: 18),
                text: 'Tổ chức',
              ),
              Tab(
                icon: Icon(Icons.groups_outlined, size: 18),
                text: 'Đội vận hành',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _OverviewTab(),
            _ModerationTab(),
            _PostsTab(),
            _ReportsTab(),
            _OrganizationsTab(),
            _TeamTab(),
          ],
        ),
      ),
    );
  }
}

class _TabScroll extends StatelessWidget {
  const _TabScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kInk,
          ),
        ),
        if (subtitle != null)
          Text(subtitle!, style: const TextStyle(fontSize: 11, color: kMute)),
      ],
    ),
  );
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pending = state.pendingActivities;
    return _TabScroll(
      children: [
        const _SectionTitle(
          'Tình hình hôm nay',
          subtitle: 'Số liệu tổng hợp từ dữ liệu đang có trong hệ thống.',
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatTile(
              label: 'Chờ duyệt',
              value: state.pendingCount,
              icon: Icons.hourglass_top,
              color: postStatusColor(PostStatus.pending),
            ),
            _StatTile(
              label: 'Đã công khai',
              value: state.publicCount,
              icon: Icons.public,
              color: postStatusColor(PostStatus.published),
            ),
            _StatTile(
              label: 'Bị từ chối',
              value: state.rejectedCount,
              icon: Icons.block,
              color: postStatusColor(PostStatus.rejected),
            ),
            _StatTile(
              label: 'Báo cáo mở',
              value: state.openReportCount,
              icon: Icons.flag_outlined,
              color: state.openReportCount > 0
                  ? const Color(0xFFB71C1C)
                  : kMute,
            ),
            _StatTile(
              label: 'Lượt thích',
              value: state.totalLikeCount,
              icon: Icons.thumb_up_alt_outlined,
              color: kInk,
            ),
            _StatTile(
              label: 'Lượt đề xuất',
              value: state.totalVoteCount,
              icon: Icons.lightbulb_outline,
              color: kInk,
            ),
            _StatTile(
              label: 'Tài khoản',
              value: state.users.length,
              icon: Icons.people_outline,
              color: kInk,
            ),
            _StatTile(
              label: 'Thành viên đội',
              value: state.teamMembers.length,
              icon: Icons.groups_outlined,
              color: kInk,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionTitle(
          'Hàng chờ kiểm duyệt (${pending.length})',
          subtitle: 'Ưu tiên xử lý các bài mới gửi trong 24 giờ.',
        ),
        if (pending.isEmpty)
          const _EmptyBox(
            icon: Icons.check_circle_outline,
            text: 'Không còn bài nào chờ duyệt.',
          )
        else
          for (final activity in pending.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AdminActivityCard(activity: activity, compact: true),
            ),
        const SizedBox(height: 8),
        const _SectionTitle('Nguyên tắc vận hành'),
        const _InfoBox(
          icon: Icons.shield_outlined,
          text:
              'Chỉ công khai bài đã được duyệt. Khi từ chối, luôn ghi lý do cụ thể để tổ chức có thể sửa và gửi lại. '
              'Không dùng điểm AI để kết luận về độ tin cậy của cá nhân.',
        ),
      ],
    );
  }
}

class _ModerationTab extends StatelessWidget {
  const _ModerationTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pending = state.pendingActivities;
    return _TabScroll(
      children: [
        _SectionTitle(
          'Kiểm duyệt bài đăng (${pending.length})',
          subtitle:
              'Kiểm tra nội dung, liên kết đăng ký, thời gian và thông tin tổ chức trước khi công khai.',
        ),
        if (pending.isEmpty)
          const _EmptyBox(
            icon: Icons.task_alt,
            text: 'Tất cả bài gửi đã được xử lý.',
          )
        else
          for (final activity in pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AdminActivityCard(activity: activity),
            ),
      ],
    );
  }
}

class _PostsTab extends StatefulWidget {
  const _PostsTab();

  @override
  State<_PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends State<_PostsTab> {
  final _search = TextEditingController();
  String _status = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    var items = filterActivities(state.activities, query: _search.text);
    if (_status != 'all') {
      items = items
          .where((a) => a.effectiveStatus.name == _status)
          .toList(growable: false);
    }
    return _TabScroll(
      children: [
        const _SectionTitle(
          'Quản lý bài đăng',
          subtitle:
              'Tìm kiếm, chỉnh sửa, đóng hoặc mở lại bài đăng trong toàn hệ thống.',
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('admin-post-search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên, tổ chức, địa điểm...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String>(
              key: const Key('admin-post-status'),
              value: _status,
              items: [
                const DropdownMenuItem(value: 'all', child: Text('Tất cả')),
                for (final status in PostStatus.values)
                  DropdownMenuItem(
                    value: status.name,
                    child: Text(status.label),
                  ),
              ],
              onChanged: (value) => setState(() => _status = value ?? 'all'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const _EmptyBox(
            icon: Icons.search_off,
            text: 'Không tìm thấy bài đăng phù hợp.',
          )
        else
          for (final activity in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AdminActivityCard(activity: activity),
            ),
      ],
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final open = state.reports
        .where((r) => r.status == ReportStatus.open)
        .toList();
    final closed = state.reports
        .where((r) => r.status != ReportStatus.open)
        .toList();
    return _TabScroll(
      children: [
        _SectionTitle(
          'Báo cáo vi phạm (${open.length})',
          subtitle:
              'Xử lý báo cáo của người dùng về nội dung sai lệch hoặc có dấu hiệu spam.',
        ),
        if (open.isEmpty)
          const _EmptyBox(
            icon: Icons.flag_outlined,
            text: 'Không có báo cáo nào đang mở.',
          )
        else
          for (final report in open)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReportCard(report: report),
            ),
        if (closed.isNotEmpty) ...[
          const SizedBox(height: 16),
          const _SectionTitle('Đã xử lý gần đây'),
          for (final report in closed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReportCard(report: report),
            ),
        ],
      ],
    );
  }
}

class _OrganizationsTab extends StatelessWidget {
  const _OrganizationsTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final organizations = state.organizationList;

    return _TabScroll(
      children: [
        const _SectionTitle(
          'Xác minh tổ chức',
          subtitle:
              'Đối chiếu mô tả và thông tin liên hệ trước khi chuyển trạng thái xác minh (Chờ xác minh / Đã xác minh / Từ chối).',
        ),
        if (organizations.isEmpty)
          const _EmptyBox(
            icon: Icons.apartment_outlined,
            text: 'Chưa có tổ chức nào.',
          )
        else
          for (final org in organizations)
            _OrganizationRow(
              organization: org,
              activityCount: state.activities
                  .where((a) => a.organizationId == org.id || a.org == org.name)
                  .length,
              pendingCount: state.pendingActivities
                  .where((a) => a.organizationId == org.id || a.org == org.name)
                  .length,
              onStatusChanged: (nextStatus) async {
                final error = await state
                    .setOrganizationVerificationStatusAsync(org.id, nextStatus);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      error ??
                          'Đã cập nhật "${org.name}" thành "${nextStatus.label}".',
                    ),
                  ),
                );
              },
            ),
      ],
    );
  }
}

class _TeamTab extends StatelessWidget {
  const _TeamTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return _TabScroll(
      children: [
        Row(
          children: [
            Expanded(
              child: _SectionTitle(
                'Đội vận hành (${state.teamMembers.length})',
                subtitle:
                    'Phân vai cho các thành viên hỗ trợ kiểm duyệt và vận hành cộng đồng.',
              ),
            ),
            FilledButton.icon(
              key: const Key('team-add'),
              onPressed: () => _showAddMember(context, state),
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('Thêm thành viên'),
              style: FilledButton.styleFrom(backgroundColor: kInk),
            ),
          ],
        ),
        for (final member in state.teamMembers)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kLine),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: kMint,
                  child: Text(
                    member.initials,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kInk,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      if (member.email.isNotEmpty)
                        Text(
                          member.email,
                          style: const TextStyle(fontSize: 11, color: kMute),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    initialValue: kTeamRoles.contains(member.role)
                        ? member.role
                        : kTeamRoles.last,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Vai trò',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final role in kTeamRoles)
                        DropdownMenuItem(
                          value: role,
                          child: Text(
                            role,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        state.updateTeamMemberRole(member.id, value);
                      }
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'Xóa thành viên',
                  onPressed: () => _confirmRemove(context, state, member),
                  icon: const Icon(
                    Icons.person_remove_outlined,
                    color: Color(0xFFB71C1C),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showAddMember(BuildContext context, AppState state) async {
    final draft = await showDialog<({String name, String email, String role})>(
      context: context,
      builder: (_) => const _AddMemberDialog(),
    );
    if (draft == null || !context.mounted) return;
    state.addTeamMember(name: draft.name, role: draft.role, email: draft.email);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã thêm thành viên vào đội vận hành.')),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    AppState state,
    TeamMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa thành viên?'),
        content: Text('${member.name} sẽ không còn trong đội vận hành.'),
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
      state.removeTeamMember(member.id);
    }
  }
}

class _AdminActivityCard extends StatelessWidget {
  const _AdminActivityCard({required this.activity, this.compact = false});

  final Activity activity;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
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
                    fontSize: 15,
                    color: kInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: activity.effectiveStatus),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${activity.org} · ${activity.category} · ${activity.city} · ${activity.dateText}',
            style: const TextStyle(fontSize: 11, color: kMute),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                activity.verified ? Icons.verified : Icons.gpp_bad_outlined,
                size: 14,
                color: activity.verified
                    ? const Color(0xFF2C7A58)
                    : const Color(0xFFB26A00),
              ),
              const SizedBox(width: 4),
              Text(
                activity.verified
                    ? 'Tổ chức đã xác minh'
                    : 'Tổ chức chưa xác minh',
                style: const TextStyle(fontSize: 10, color: kMute),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.thumb_up_alt_outlined, size: 13, color: kMute),
              const SizedBox(width: 3),
              Text(
                '${state.likeCount(activity.id)}',
                style: const TextStyle(fontSize: 10, color: kMute),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.lightbulb_outline, size: 13, color: kMute),
              const SizedBox(width: 3),
              Text(
                '${state.voteCount(activity.id)}',
                style: const TextStyle(fontSize: 10, color: kMute),
              ),
            ],
          ),
          if (activity.status == PostStatus.rejected &&
              activity.rejectionReason != null) ...[
            const SizedBox(height: 6),
            Text(
              'Lý do từ chối: ${activity.rejectionReason}',
              style: const TextStyle(fontSize: 11, color: Color(0xFFB71C1C)),
            ),
          ],
          if (!compact) ...[
            const SizedBox(height: 6),
            Text(
              'Liên kết đăng ký: ${activity.registrationUrl}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: kMute),
            ),
            const SizedBox(height: 4),
            Text(
              'Ngày gửi: ${activity.createdAt}',
              style: const TextStyle(fontSize: 10, color: kMute),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => _openDetail(context, activity),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Xem'),
              ),
              TextButton.icon(
                onPressed: () => _edit(context, activity),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Sửa'),
              ),
              if (activity.status == PostStatus.pending) ...[
                FilledButton.icon(
                  key: Key('approve-${activity.id}'),
                  onPressed: () => _approve(context, state, activity),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Duyệt'),
                  style: FilledButton.styleFrom(backgroundColor: kInk),
                ),
                OutlinedButton.icon(
                  key: Key('reject-${activity.id}'),
                  onPressed: () => _reject(context, state, activity),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Từ chối'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB71C1C),
                  ),
                ),
              ],
              if (activity.status == PostStatus.published)
                OutlinedButton.icon(
                  key: Key('close-${activity.id}'),
                  onPressed: () async {
                    final error = await state.closeActivityAsync(activity.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error ?? 'Đã đóng bài đăng.')),
                    );
                  },
                  icon: const Icon(Icons.lock_outline, size: 16),
                  label: const Text('Đóng bài'),
                ),
              if (activity.status == PostStatus.closed ||
                  activity.status == PostStatus.rejected)
                OutlinedButton.icon(
                  key: Key('reopen-${activity.id}'),
                  onPressed: () async {
                    final error = await state.reopenActivityAsync(activity.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error ?? 'Đã công khai lại bài đăng.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.public, size: 16),
                  label: const Text('Mở lại'),
                ),
              TextButton.icon(
                onPressed: () => _delete(context, state, activity),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: Color(0xFFB71C1C),
                ),
                label: const Text(
                  'Xóa',
                  style: TextStyle(color: Color(0xFFB71C1C)),
                ),
              ),
            ],
          ),
        ],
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

  Future<void> _edit(BuildContext context, Activity activity) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PostEditorPage(initial: activity)),
    );
  }

  Future<void> _approve(
    BuildContext context,
    AppState state,
    Activity activity,
  ) async {
    final error = await state.approveActivityAsync(activity.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Đã duyệt "${activity.title}".')),
    );
  }

  Future<void> _reject(
    BuildContext context,
    AppState state,
    Activity activity,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason != null && context.mounted) {
      final error = await state.rejectActivityAsync(activity.id, reason);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Đã từ chối "${activity.title}".')),
      );
    }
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
        content: Text('Bài "${activity.title}" sẽ bị xóa vĩnh viễn.'),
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
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Từ chối bài đăng'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lý do từ chối sẽ được gửi đến tổ chức để họ sửa và gửi lại.',
          style: TextStyle(fontSize: 12, color: kMute),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('reject-reason'),
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Lý do cụ thể *',
            border: const OutlineInputBorder(),
            errorText: _error,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Hủy'),
      ),
      FilledButton(
        key: const Key('reject-confirm'),
        onPressed: () {
          final value = _reason.text.trim();
          if (value.length < 5) {
            setState(() => _error = 'Vui lòng nhập lý do ít nhất 5 ký tự.');
            return;
          }
          final profanity = ContentFilter.validate(
            value,
            fieldLabel: 'Lý do từ chối',
          );
          if (profanity != null) {
            setState(() => _error = profanity);
            return;
          }
          Navigator.of(context).pop(value);
        },
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB71C1C)),
        child: const Text('Từ chối'),
      ),
    ],
  );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final activity = state.activityById(report.activityId);
    final isOpen = report.status == ReportStatus.open;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isOpen ? Icons.flag : Icons.check_circle_outline,
                size: 16,
                color: isOpen ? const Color(0xFFB71C1C) : kMute,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  activity?.title ??
                      report.activityTitle ??
                      'Bài đăng không còn tồn tại',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
              ),
              Text(
                report.status.label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isOpen ? const Color(0xFFB71C1C) : kMute,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Người báo cáo: ${report.reporterName} · ${_formatDateTime(report.createdAt)}',
            style: const TextStyle(fontSize: 10, color: kMute),
          ),
          const SizedBox(height: 4),
          Text(
            'Lý do: ${report.reason}',
            style: const TextStyle(fontSize: 12, color: kInk),
          ),
          if (isOpen) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (activity != null)
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          body: SafeArea(
                            child: ActivityDetailPage(id: activity.id),
                          ),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Xem bài'),
                  ),
                TextButton.icon(
                  key: Key('resolve-${report.id}'),
                  onPressed: () async {
                    final error = await state.updateReportStatusAsync(
                      report.id,
                      ReportStatus.resolved,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          error ?? 'Đã đánh dấu báo cáo là đã xử lý.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.task_alt, size: 16),
                  label: const Text('Đã xử lý'),
                ),
                TextButton.icon(
                  key: Key('dismiss-${report.id}'),
                  onPressed: () async {
                    final error = await state.updateReportStatusAsync(
                      report.id,
                      ReportStatus.dismissed,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error ?? 'Đã bỏ qua báo cáo.')),
                    );
                  },
                  icon: const Icon(Icons.undo, size: 16),
                  label: const Text('Bỏ qua'),
                ),
                if (activity != null && activity.status == PostStatus.published)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final closeErr = await state.closeActivityAsync(
                        activity.id,
                      );
                      final reportErr = await state.updateReportStatusAsync(
                        report.id,
                        ReportStatus.resolved,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            closeErr ??
                                reportErr ??
                                'Đã đóng bài và xử lý báo cáo.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.lock_outline, size: 16),
                    label: const Text('Đóng bài & xử lý'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB71C1C),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _formatDateTime(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _OrganizationRow extends StatelessWidget {
  const _OrganizationRow({
    required this.organization,
    required this.activityCount,
    required this.pendingCount,
    required this.onStatusChanged,
  });

  final Organization organization;
  final int activityCount, pendingCount;
  final ValueChanged<VerificationStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final status = organization.verificationStatus;
    final (color, bg, icon) = switch (status) {
      VerificationStatus.verified => (
        const Color(0xFF2C7A58),
        kPale,
        Icons.verified,
      ),
      VerificationStatus.pending => (
        const Color(0xFFB26A00),
        const Color(0xFFFFF3E0),
        Icons.hourglass_top,
      ),
      VerificationStatus.rejected => (
        const Color(0xFFB71C1C),
        const Color(0xFFFFEBEE),
        Icons.gpp_bad_outlined,
      ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              CircleAvatar(
                backgroundColor: bg,
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            organization.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: kInk,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: color.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            status.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$activityCount bài đăng · $pendingCount chờ duyệt',
                      style: const TextStyle(fontSize: 11, color: kMute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (organization.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              organization.description,
              style: const TextStyle(fontSize: 12, color: kInk, height: 1.4),
            ),
          ],
          if (organization.contact.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kPale,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                'Liên hệ đối chiếu: ${organization.contact}',
                style: const TextStyle(fontSize: 11, color: kInk),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SegmentedButton<VerificationStatus>(
            key: Key('verify-${organization.name}'),
            segments: [
              ButtonSegment(
                value: VerificationStatus.pending,
                label: Text(
                  'Chờ xác minh',
                  key: Key('verify-pending-${organization.name}'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              ButtonSegment(
                value: VerificationStatus.verified,
                label: Text(
                  'Đã xác minh',
                  key: Key('verify-verified-${organization.name}'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              ButtonSegment(
                value: VerificationStatus.rejected,
                label: Text(
                  'Từ chối',
                  key: Key('verify-rejected-${organization.name}'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
            selected: {status},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty && selection.first != status) {
                onStatusChanged(selection.first);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 160,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: kLine),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: kMute),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: kLine),
    ),
    child: Row(
      children: [
        Icon(icon, color: kMute),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 12, color: kMute)),
        ),
      ],
    ),
  );
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: kPale,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: kInk),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11, color: kInk, height: 1.5),
          ),
        ),
      ],
    ),
  );
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog();

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _role = kTeamRoles.last;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Thêm thành viên đội'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('team-name'),
          controller: _name,
          decoration: InputDecoration(
            labelText: 'Họ và tên',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('team-email'),
          controller: _email,
          decoration: const InputDecoration(
            labelText: 'Email (không bắt buộc)',
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _role,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Vai trò'),
          items: [
            for (final r in kTeamRoles)
              DropdownMenuItem(value: r, child: Text(r)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _role = value);
          },
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Hủy'),
      ),
      FilledButton(
        key: const Key('team-add-confirm'),
        onPressed: () {
          final name = _name.text.trim();
          if (name.isEmpty) {
            setState(() => _error = 'Vui lòng nhập họ tên.');
            return;
          }
          final profanity = ContentFilter.validate(name, fieldLabel: 'Họ tên');
          if (profanity != null) {
            setState(() => _error = profanity);
            return;
          }
          Navigator.of(
            context,
          ).pop((name: name, email: _email.text.trim(), role: _role));
        },
        style: FilledButton.styleFrom(backgroundColor: kInk),
        child: const Text('Thêm'),
      ),
    ],
  );
}
