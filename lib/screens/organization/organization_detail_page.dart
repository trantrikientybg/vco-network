import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/models/organization.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart' show ActivityCard;
import 'package:vco_network/widgets/responsive_card_grid.dart';

/// Trang hồ sơ tổ chức: hiển thị thông tin, trạng thái xác minh và danh sách
/// các hoạt động công khai của tổ chức đó.
class OrganizationDetailPage extends StatefulWidget {
  const OrganizationDetailPage({
    super.key,
    required this.organizationId,
    this.initialOrganization,
    this.fallbackOrgName,
  });

  final String organizationId;
  final Organization? initialOrganization;
  final String? fallbackOrgName;

  @override
  State<OrganizationDetailPage> createState() => _OrganizationDetailPageState();
}

class _OrganizationDetailPageState extends State<OrganizationDetailPage> {
  Organization? _organization;
  List<Activity> _activities = const [];
  bool _loading = true;
  String? _error;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _organization = widget.initialOrganization;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final state = AppScope.of(context);
      final result = await state.fetchOrganizationDetail(
        widget.organizationId,
        fallbackOrganization: widget.initialOrganization,
        fallbackOrgName: widget.fallbackOrgName,
      );
      if (!mounted) return;
      setState(() {
        _organization = result.organization;
        _activities = result.activities;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Không thể tải hồ sơ tổ chức. Vui lòng thử lại.';
        _loading = false;
      });
    }
  }

  Future<void> _toggleSave(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final state = AppScope.of(context);
    final err = await state.toggleSaveAsync(activity.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ??
              (state.isSaved(activity.id)
                  ? 'Đã lưu hoạt động vào mục Đã lưu.'
                  : 'Đã bỏ lưu hoạt động.'),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _toggleLike(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final error = await AppScope.of(context).toggleLikeAsync(activity.id);
    if (error != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _toggleVote(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final error = await AppScope.of(context).toggleTeamVoteAsync(activity.id);
    if (error != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final org = _organization;

    return Scaffold(
      backgroundColor: kKemAm,
      appBar: AppBar(
        title: Text(org?.name ?? widget.fallbackOrgName ?? 'Hồ sơ tổ chức'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, style: const TextStyle(color: kMute)),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            )
          : org == null
          ? const Center(
              child: Text(
                'Không tìm thấy thông tin tổ chức.',
                style: TextStyle(color: kMute),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 24 : 16,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(wide ? 26 : 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: kLine),
                          boxShadow: kCardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: kBeCat,
                                  child: const Icon(
                                    Icons.apartment_outlined,
                                    color: kXanhCoVit,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        org.name,
                                        style: const TextStyle(
                                          fontSize: 23,
                                          fontWeight: FontWeight.w800,
                                          color: kTextDeep,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _VerificationBadge(
                                        status: org.verificationStatus,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (org.description.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                org.description,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: kTextDeep,
                                  height: 1.55,
                                ),
                              ),
                            ],
                            if (org.contact.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.contact_mail_outlined,
                                    size: 16,
                                    color: kMute,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: SelectableText(
                                      'Liên hệ: ${org.contact}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: kMute,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'Hoạt động công khai (${_activities.length})',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: kTextDeep,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_activities.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kLine),
                          ),
                          child: const Center(
                            child: Text(
                              'Tổ chức hiện chưa có hoạt động công khai nào.',
                              style: TextStyle(color: kMute),
                            ),
                          ),
                        )
                      else
                        ResponsiveCardGrid(
                          children: [
                            for (final a in _activities)
                              ActivityCard(
                                activity: a,
                                saved: state.isSaved(a.id),
                                liked: state.isLiked(a.id),
                                voted: state.isVoted(a.id),
                                likeCount: state.likeCount(a.id),
                                onSave: () => _toggleSave(a),
                                onLike: () => _toggleLike(a),
                                onVote: () => _toggleVote(a),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, bg, icon) = switch (status) {
      VerificationStatus.verified => (
        const Color(0xFF2C7A58),
        kBeCat,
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
      key: Key('org-verification-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
