import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart' show ActivityCard;

class SavedPage extends StatelessWidget {
  const SavedPage({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  Future<void> _toggleLike(BuildContext context, Activity activity) async {
    if (!await ensureSignedIn(context) || !context.mounted) return;
    final error = await AppScope.of(context).toggleLikeAsync(activity.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _toggleVote(BuildContext context, Activity activity) async {
    if (!await ensureSignedIn(context) || !context.mounted) return;
    final error = await AppScope.of(context).toggleTeamVoteAsync(activity.id);
    if (error != null && context.mounted) {
      final isNoTeam = error == kNeedTeamToVoteMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          action: isNoTeam && onNavigateTab != null
              ? SnackBarAction(
                  label: 'Đội của bạn',
                  onPressed: () => onNavigateTab!(2),
                )
              : null,
        ),
      );
    }
  }

  Future<void> _removeSaved(BuildContext context, Activity activity) async {
    if (!await ensureSignedIn(context) || !context.mounted) return;
    final error = await AppScope.of(context).toggleSaveAsync(activity.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWide;

    if (!state.isLoggedIn) {
      return _EmptyState(
        icon: Icons.bookmark_border,
        title: 'Đăng nhập để lưu hoạt động',
        message: 'Các hoạt động bạn quan tâm sẽ được giữ lại ở đây.',
        actionLabel: 'Đăng nhập',
        onAction: () => Navigator.of(
          context,
        ).push<bool>(MaterialPageRoute(builder: (_) => const AuthPage())),
      );
    }

    final items = state.savedActivities;
    if (items.isEmpty) {
      return _EmptyState(
        icon: Icons.bookmark_border,
        title: 'Chưa có hoạt động nào được lưu',
        message: 'Nhấn biểu tượng dấu trang trên thẻ hoạt động để lưu lại.',
        actionLabel: 'Khám phá hoạt động',
        onAction: () => onNavigateTab?.call(1),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Đã lưu (${items.length})',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Những hoạt động bạn đã đánh dấu để xem lại.',
                style: TextStyle(fontSize: 12, color: kMute),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final a in items)
                    SizedBox(
                      width: wide ? 340 : double.infinity,
                      child: ActivityCard(
                        activity: a,
                        saved: true,
                        liked: state.isLiked(a.id),
                        voted: state.isVoted(a.id),
                        likeCount: state.likeCount(a.id),
                        onSave: () => _removeSaved(context, a),
                        onLike: () => _toggleLike(context, a),
                        onVote: () => _toggleVote(context, a),
                        onNavigateTab: onNavigateTab,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title, message, actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: kMute),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: kMute),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(backgroundColor: kInk),
            child: Text(actionLabel),
          ),
        ],
      ),
    ),
  );
}
