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
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: kLine),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('team-card-${a.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: kPale,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      a.category,
                      style: const TextStyle(fontSize: 11, color: kInk),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 14,
                        color: Color(0xFF2C7A58),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        a.slotsSummary,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C7A58),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (!isPlanned)
                    Container(
                      key: Key('team-vote-badge-${a.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE0A800).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lightbulb,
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
                              fontSize: 11,
                              color: Color(0xFF8A6200),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (isPlanned) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (isLeaderPicked)
                      _ReasonBadge(
                        icon: Icons.verified_outlined,
                        label: 'Trưởng nhóm đã chọn',
                        color: const Color(0xFF2C7A58),
                        background: kPale,
                      ),
                    if (_isMajorityVoted)
                      _ReasonBadge(
                        icon: Icons.lightbulb,
                        label: 'Đạt $voteCount/$memberCount thành viên bình chọn',
                        color: const Color(0xFF8A6200),
                        background: const Color(0xFFFFF8E1),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                a.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      a.org,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: kMute),
                    ),
                  ),
                  if (a.verified)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.verified,
                        size: 14,
                        color: Color(0xFF2C7A58),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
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
                        style: const TextStyle(fontSize: 11, color: kMute),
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
                        style: const TextStyle(fontSize: 11, color: kMute),
                      ),
                    ],
                  ),
                  if (isPlanned && signedDate.isNotEmpty)
                    Text(
                      'Chốt ngày: $signedDate',
                      style: const TextStyle(fontSize: 11, color: kMute),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  TextButton.icon(
                    key: Key('detail-${a.id}'),
                    onPressed: () => _openDetail(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    icon: const Text(
                      'Xem chi tiết',
                      style: TextStyle(
                        color: kInk,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    label: const Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: kInk,
                    ),
                  ),
                  const Spacer(),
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
                        backgroundColor: kInk,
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
            ],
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
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
