import 'package:flutter/material.dart';

import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';

Color postStatusColor(PostStatus status) => switch (status) {
  PostStatus.pending => const Color(0xFFB26A00),
  PostStatus.published => const Color(0xFF2C7A58),
  PostStatus.rejected => const Color(0xFFB71C1C),
  PostStatus.closed => kMute,
  PostStatus.expired => const Color(0xFF6B7280),
};

Color postStatusBackground(PostStatus status) => switch (status) {
  PostStatus.pending => const Color(0xFFFFF3E0),
  PostStatus.published => kPale,
  PostStatus.rejected => const Color(0xFFFFEBEE),
  PostStatus.closed => const Color(0xFFEEEEEE),
  PostStatus.expired => const Color(0xFFF3F4F6),
};

IconData postStatusIcon(PostStatus status) => switch (status) {
  PostStatus.pending => Icons.hourglass_top,
  PostStatus.published => Icons.public,
  PostStatus.rejected => Icons.block,
  PostStatus.closed => Icons.lock_outline,
  PostStatus.expired => Icons.event_busy_outlined,
};

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final PostStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: postStatusBackground(status),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: postStatusColor(status).withValues(alpha: 0.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(postStatusIcon(status), size: 12, color: postStatusColor(status)),
        const SizedBox(width: 4),
        Text(
          status.label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: postStatusColor(status),
          ),
        ),
      ],
    ),
  );
}
