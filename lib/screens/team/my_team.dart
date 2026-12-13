import 'package:flutter/material.dart';

import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';

// ---------------- Team Activity Cards -----------------

class TeamActivityCard extends StatelessWidget {
  const TeamActivityCard({
    super.key,
    required this.activity,
    required this.isPlanned,
    this.isLeaderPicked = false,
    this.voteCount = 0,
    this.memberCount = 0,
    this.signedDate = '',
    this.isLeader = false,
    this.onAddPlan,
    this.onRemovePlan,
    this.onNavigateTab,
  });

  final Activity activity;
  final bool isPlanned;
  final bool isLeaderPicked;
  final int voteCount;
  final int memberCount;
  final String signedDate;
  final bool isLeader;
  final VoidCallback? onAddPlan;
  final VoidCallback? onRemovePlan;
  final ValueChanged<int>? onNavigateTab;

  bool get _isMajorityVoted => memberCount > 0 && voteCount * 2 > memberCount;

  void _openDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: ActivityDetailPage(
              id: activity.id,
              onNavigateTab: onNavigateTab,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isPlanned ? kXanhCoVit.withValues(alpha: 0.32) : kLine,
            width: isPlanned ? 1.4 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('team-card-${a.id}'),
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openDetail(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kBeCat,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        a.category,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: kXanhCoVit,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kXanhCoVit.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            size: 13.5,
                            color: kXanhCoVit,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            a.slotsSummary,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: kXanhCoVit,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (!isPlanned)
                      Container(
                        key: Key('team-vote-badge-${a.id}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: kVangNghe.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lightbulb_rounded,
                              size: 14,
                              color: Color(0xFFD99B00),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              memberCount > 0
                                  ? '$voteCount/$memberCount'
                                  : '$voteCount',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                                color: Color(0xFF7A5200),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (isPlanned && (isLeaderPicked || _isMajorityVoted)) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (isLeaderPicked)
                        const _ReasonBadge(
                          icon: Icons.verified_outlined,
                          label: 'Trưởng nhóm đã chọn',
                          color: kXanhCoVit,
                          background: kBeCat,
                        ),
                      if (_isMajorityVoted)
                        _ReasonBadge(
                          icon: Icons.lightbulb_rounded,
                          label:
                              'Đạt $voteCount/$memberCount thành viên bình chọn',
                          color: const Color(0xFF7A5200),
                          background: const Color(0xFFFFF8E1),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  a.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: kTextDeep,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        a.org,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: kMute,
                        ),
                      ),
                    ),
                    if (a.verified)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.verified, size: 14, color: kXanhCoVit),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/Image/pin.png', height: 14),
                        const SizedBox(width: 4),
                        Text(
                          a.city,
                          style: const TextStyle(fontSize: 11.5, color: kMute),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/Image/time.png', height: 14),
                        const SizedBox(width: 4),
                        Text(
                          a.dateText,
                          style: const TextStyle(fontSize: 11.5, color: kMute),
                        ),
                      ],
                    ),
                    if (isPlanned && signedDate.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kKemAm,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kLine),
                        ),
                        child: Text(
                          'Chốt ngày: $signedDate',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: kMute,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: kLine),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TextButton.icon(
                        key: Key('detail-${a.id}'),
                        onPressed: () => _openDetail(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: kXanhCoVit,
                        ),
                        label: const Text(
                          'Xem chi tiết',
                          style: TextStyle(
                            color: kXanhCoVit,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (!isPlanned && isLeader && onAddPlan != null)
                        FilledButton.icon(
                          key: Key('add-plan-${a.id}'),
                          onPressed: onAddPlan,
                          icon: const Icon(Icons.event_available, size: 15),
                          label: const Text(
                            'Chốt dự định',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: kXanhCoVit,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      if (isPlanned &&
                          isLeader &&
                          isLeaderPicked &&
                          onRemovePlan != null)
                        TextButton.icon(
                          key: Key('remove-plan-${a.id}'),
                          onPressed: onRemovePlan,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 15,
                            color: Color(0xFFB71C1C),
                          ),
                          label: const Text(
                            'Gỡ dự định',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFB71C1C),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReasonBadge extends StatelessWidget {
  const _ReasonBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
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
