import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart'
    show ActivityMeta, CoverImage;
import 'package:vco_network/screens/home/home_page.dart' show FooterBar;
import 'package:vco_network/screens/organization/organization_detail_page.dart';
import 'package:vco_network/widgets/status_chip.dart';

// ---------- Activity Page ----------

class ActivityDetailPage extends StatefulWidget {
  const ActivityDetailPage({super.key, required this.id, this.onNavigateTab});
  final String id;
  final ValueChanged<int>? onNavigateTab;
  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  Future<void> _toggleLike(AppState state) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final error = await state.toggleLikeAsync(widget.id);
    if (error != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _toggleVote(AppState state) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final error = await state.toggleTeamVoteAsync(widget.id);
    if (error != null && mounted) {
      final isNoTeam = error == kNeedTeamToVoteMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          action: isNoTeam && widget.onNavigateTab != null
              ? SnackBarAction(
                  label: 'Đội của bạn',
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onNavigateTab!(2);
                  },
                )
              : null,
        ),
      );
    }
  }

  Future<void> _toggleTeamPlan(AppState state, Activity activity) async {
    final alreadyPlanned = state.isTeamPlan(activity.id);
    final error = alreadyPlanned
        ? await state.removeTeamPlanAsync(activity.id)
        : await state.addTeamPlanAsync(activity.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (alreadyPlanned
                  ? 'Đã bỏ hoạt động khỏi mục Dự định của đội.'
                  : 'Đã chốt hoạt động vào mục Dự định của đội.'),
        ),
      ),
    );
  }

  Future<void> _toggleSave(AppState state) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final error = await state.toggleSaveAsync(widget.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (state.isSaved(widget.id)
                  ? 'Đã lưu hoạt động.'
                  : 'Đã bỏ lưu hoạt động.'),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _report(AppState state, Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    if (state.hasReported(activity.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn đã báo cáo hoạt động này rồi.')),
      );
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );
    if (reason != null && mounted) {
      final error = await state.submitReportAsync(activity.id, reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error ?? 'Đã gửi báo cáo. Cảm ơn bạn đã phản hồi.',
          ),
        ),
      );
    }
  }

  Future<void> _openRegistration(Activity activity) async {
    final rawUrl = activity.registrationUrl.trim();
    if (rawUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bài đăng chưa có liên kết đăng ký.')),
      );
      return;
    }
    final uri = Uri.tryParse(rawUrl);
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
      } catch (_) {
        // Fallback sang hộp thoại hiển thị link + nút sao chép.
      }
    }
    if (!mounted) return;
    _showRegistrationFallbackDialog(rawUrl);
  }

  void _showRegistrationFallbackDialog(String url) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng ký tham gia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hoạt động sử dụng biểu mẫu đăng ký của tổ chức. Mở hoặc sao chép liên kết dưới đây để tiếp tục.',
              style: TextStyle(fontSize: 12, color: kMute, height: 1.5),
            ),
            const SizedBox(height: 10),
            SelectableText(
              url,
              style: const TextStyle(fontSize: 13, color: kInk),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: url));
              if (!mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              messenger.showSnackBar(
                const SnackBar(content: Text('Đã sao chép liên kết đăng ký.')),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Sao chép liên kết'),
            style: FilledButton.styleFrom(backgroundColor: kInk),
          ),
        ],
      ),
    );
  }

  void _openOrganization(Activity activity) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrganizationDetailPage(
          organizationId: activity.organizationId,
          initialOrganization: activity.organization,
          fallbackOrgName: activity.org,
        ),
      ),
    );
  }

  Future<void> _edit(Activity activity) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PostEditorPage(initial: activity)),
    );
  }

  Future<void> _delete(AppState state, Activity activity) async {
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
    if (confirmed == true && mounted) {
      final error = await state.deleteActivityAsync(activity.id);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      Navigator.of(context).pop();
    }
  }

  Future<void> _reject(AppState state, Activity activity) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason != null && mounted) {
      final error = await state.rejectActivityAsync(activity.id, reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Đã từ chối bài đăng.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final activity = state.activityById(widget.id);
    if (activity == null) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text('Không tìm thấy hoạt động.')),
      );
    }
    final a = activity;
    final displayStatus = a.effectiveStatus;
    final canManage = state.canManage(a);
    final isOwner = state.isLoggedIn && state.currentUser!.id == a.ownerId;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: kKemAm,
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 24 : 16,
              vertical: wide ? 32 : 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Container(
                  padding: EdgeInsets.all(wide ? 28 : 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: kLine),
                    boxShadow: kCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: const Text('Quay lại'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ActivityMeta(
                              activity: a,
                              big: true,
                              orgTapKey: const Key('detail-org'),
                              onOrgTap: () => _openOrganization(a),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: displayStatus),
                        ],
                      ),
                      if (displayStatus != PostStatus.published) ...[
                        const SizedBox(height: 12),
                        _StatusBanner(activity: a, status: displayStatus),
                      ],
                      const SizedBox(height: 18),
                      CoverImage(
                        height: wide ? 300 : 210,
                        saved: state.isSaved(a.id),
                        onSave: () => _toggleSave(state),
                        imageUrl: a.imageUrl,
                        category: a.category,
                        borderRadius: 18,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        a.description,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.65,
                          color: kTextDeep,
                        ),
                      ),
                      if (a.skills.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final skill in a.skills)
                              Chip(
                                label: Text(
                                  skill,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: kXanhCoVit,
                                  ),
                                ),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: kBeCat,
                                side: const BorderSide(color: kLine),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                    const Divider(color: kLine),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ReactionButton(
                          key: const Key('like'),
                          label: 'Đã thích',
                          active: state.isLiked(a.id),
                          count: state.likeCount(a.id),
                          showCount: true,
                          offIcon: 'assets/Image/like.png',
                          onIcon: 'assets/Image/like_on.png',
                          onTap: () => _toggleLike(state),
                        ),
                        ReactionButton(
                          key: const Key('recommend'),
                          label: 'Đề xuất',
                          active: state.isVoted(a.id),
                          showCount: false,
                          offIcon: 'assets/Image/bulb.png',
                          onIcon: 'assets/Image/bulb_on.png',
                          onTap: () => _toggleVote(state),
                        ),
                        if (state.isMyTeamLeader)
                          OutlinedButton.icon(
                            key: const Key('detail-team-plan'),
                            onPressed: () => _toggleTeamPlan(state, a),
                            icon: Icon(
                              state.isTeamPlan(a.id)
                                  ? Icons.event_busy_outlined
                                  : Icons.event_available_outlined,
                              size: 16,
                            ),
                            label: Text(
                              state.isTeamPlan(a.id)
                                  ? 'Bỏ dự định đội'
                                  : 'Chốt dự định cho đội',
                              style: const TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kInk,
                              side: const BorderSide(color: kInk),
                            ),
                          ),
                        TextButton.icon(
                          key: const Key('report'),
                          onPressed: () => _report(state, a),
                          icon: const Icon(
                            Icons.flag_outlined,
                            size: 18,
                            color: kMute,
                          ),
                          label: const Text(
                            'Báo cáo',
                            style: TextStyle(fontSize: 12, color: kMute),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (a.registrationUrl.isNotEmpty)
                      Text(
                        'Đăng ký tại: ${a.registrationUrl}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: kMute),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('register'),
                        onPressed: displayStatus == PostStatus.published
                            ? () => _openRegistration(a)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: kInk,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          displayStatus == PostStatus.published
                              ? 'Đăng ký tham gia'
                              : displayStatus == PostStatus.expired
                              ? 'Hoạt động đã hết hạn'
                              : 'Hoạt động chưa mở đăng ký',
                        ),
                      ),
                    ),
                    if (canManage || state.isAdmin) ...[
                      const SizedBox(height: 20),
                      const Divider(color: kLine),
                      const SizedBox(height: 8),
                      Text(
                        state.isAdmin && !isOwner
                            ? 'Công cụ quản trị'
                            : 'Quản lý bài đăng',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('detail-edit'),
                            onPressed: () => _edit(a),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Chỉnh sửa'),
                          ),
                          if (state.isAdmin &&
                              a.status == PostStatus.pending) ...[
                            FilledButton.icon(
                              key: const Key('detail-approve'),
                              onPressed: () async {
                                final error = await state.approveActivityAsync(
                                  a.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error ?? 'Đã duyệt bài đăng.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Duyệt'),
                              style: FilledButton.styleFrom(
                                backgroundColor: kInk,
                              ),
                            ),
                            OutlinedButton.icon(
                              key: const Key('detail-reject'),
                              onPressed: () => _reject(state, a),
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Từ chối'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFB71C1C),
                              ),
                            ),
                          ],
                          if (a.status == PostStatus.rejected ||
                              a.status == PostStatus.closed)
                            OutlinedButton.icon(
                              onPressed: () async {
                                final error = await state.submitForReviewAsync(
                                  a.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error ?? 'Đã gửi duyệt lại bài đăng.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.send_outlined, size: 16),
                              label: const Text('Gửi duyệt lại'),
                            ),
                          if ((state.isAdmin || canManage) &&
                              a.status == PostStatus.published)
                            OutlinedButton.icon(
                              onPressed: () async {
                                final error = await state.closeActivityAsync(
                                  a.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error ?? 'Đã đóng bài đăng.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.lock_outline, size: 16),
                              label: const Text('Đóng bài'),
                            ),
                          if (state.isAdmin &&
                              (a.status == PostStatus.closed ||
                                  a.status == PostStatus.rejected))
                            OutlinedButton.icon(
                              onPressed: () async {
                                final error = await state.reopenActivityAsync(
                                  a.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error ?? 'Đã công khai lại bài đăng.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.public, size: 16),
                              label: const Text('Mở lại'),
                            ),
                          if (state.canDelete(a))
                            TextButton.icon(
                              key: const Key('detail-delete'),
                              onPressed: () => _delete(state, a),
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
                  ],
                ),
              ),
            ),
          ),
        ),
        const FooterBar(),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.activity, required this.status});

  final Activity activity;
  final PostStatus status;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: postStatusBackground(status),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: postStatusColor(status).withValues(alpha: 0.3),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          postStatusIcon(status),
          size: 16,
          color: postStatusColor(status),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            status == PostStatus.rejected
                ? 'Bài đăng bị từ chối: ${activity.rejectionReason ?? 'Không đạt yêu cầu kiểm duyệt.'}'
                : status == PostStatus.pending
                ? 'Bài đăng đang chờ quản trị viên kiểm duyệt.'
                : status == PostStatus.expired
                ? 'Hoạt động này đã kết thúc và hết hạn đăng ký.'
                : 'Bài đăng đã đóng và không nhận đăng ký mới.',
            style: TextStyle(
              fontSize: 11,
              color: postStatusColor(status),
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Nút icon + chữ, đổi icon khi bật/tắt (thumb outline <-> thumb xanh, bóng đèn trắng <-> vàng).
class ReactionButton extends StatelessWidget {
  const ReactionButton({
    super.key,
    required this.label,
    required this.active,
    required this.offIcon,
    required this.onIcon,
    required this.onTap,
    this.count = 0,
    this.showCount = true,
  });
  final String label, offIcon, onIcon;
  final bool active;
  final int count;
  final bool showCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(active ? onIcon : offIcon, height: 24),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: active ? kInk : kMute,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            if (showCount) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: active ? kInk : kPale,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : kInk,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Báo cáo bài đăng'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cho chúng tôi biết vấn đề bạn gặp phải. Báo cáo sẽ được quản trị viên xem xét.',
          style: TextStyle(fontSize: 12, color: kMute, height: 1.5),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('report-reason'),
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Lý do báo cáo *',
            border: const OutlineInputBorder(),
            errorText: _error,
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              color: Color(0xFFB71C1C),
              fontWeight: FontWeight.w600,
            ),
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
        key: const Key('report-submit'),
        onPressed: () {
          final value = _reason.text.trim();
          if (value.length < 5) {
            setState(() => _error = 'Vui lòng mô tả ít nhất 5 ký tự.');
            return;
          }
          final profanity = ContentFilter.validate(
            value,
            fieldLabel: 'Lý do báo cáo',
          );
          if (profanity != null) {
            setState(() => _error = profanity);
            return;
          }
          Navigator.of(context).pop(value);
        },
        style: FilledButton.styleFrom(backgroundColor: kInk),
        child: const Text('Gửi báo cáo'),
      ),
    ],
  );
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
          'Lý do sẽ được gửi đến tổ chức để họ sửa và gửi lại.',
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
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              color: Color(0xFFB71C1C),
              fontWeight: FontWeight.w600,
            ),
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
