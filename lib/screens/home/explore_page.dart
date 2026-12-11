import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.onNavigateTab});
  final ValueChanged<int>? onNavigateTab;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _category = 'Tất cả';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleLike(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    AppScope.of(context).toggleLike(activity.id);
  }

  Future<void> _toggleVote(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    AppScope.of(context).toggleVote(activity.id);
  }

  Future<void> _toggleSave(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final state = AppScope.of(context);
    state.toggleSave(activity.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.isSaved(activity.id)
              ? 'Đã lưu hoạt động vào mục Đã lưu.'
              : 'Đã bỏ lưu hoạt động.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openPostEditor() async {
    if (!await ensurePermission(context, canPost: true) || !mounted) return;
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const PostEditorPage()));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final items = filterActivities(
      state.publishedActivities,
      category: _category,
      query: _search.text,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Bắt đầu từ một điều nhỏ nhất',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Những hoạt động đang mở đăng ký có thể dành cho bạn.',
                          style: TextStyle(fontSize: 12, color: kMute),
                        ),
                      ],
                    ),
                  ),
                  if (state.canPost())
                    FilledButton.icon(
                      key: const Key('explore-post'),
                      onPressed: _openPostEditor,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Đăng hoạt động'),
                      style: FilledButton.styleFrom(backgroundColor: kInk),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('explore-search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên, tổ chức, địa điểm, kỹ năng...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Xóa tìm kiếm',
                          onPressed: () => setState(_search.clear),
                          icon: const Icon(Icons.close),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (final c in kCategories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('chip-$c'),
                          label: Text(c),
                          selected: c == _category,
                          selectedColor: kInk,
                          labelStyle: TextStyle(
                            color: c == _category ? Colors.white : kInk,
                          ),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Chưa có hoạt động phù hợp.',
                      style: TextStyle(color: kMute),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final a in items)
                      SizedBox(
                        width: wide ? 340 : double.infinity,
                        child: ActivityCard(
                          activity: a,
                          saved: state.isSaved(a.id),
                          liked: state.isLiked(a.id),
                          voted: state.isVoted(a.id),
                          likeCount: state.likeCount(a.id),
                          voteCount: state.voteCount(a.id),
                          onSave: () => _toggleSave(a),
                          onLike: () => _toggleLike(a),
                          onVote: () => _toggleVote(a),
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

/// Ảnh bìa: tạm dùng gradient. Có ảnh thật thì thêm field imageUrl trong Activity rồi dùng Image.network.
class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    this.height = 150,
    this.saved = false,
    this.onSave,
  });
  final double height;
  final bool saved;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            colors: [Color(0xFF2F8F6B), Color(0xFF8FE22E)],
          ),
        ),
      ),
      if (onSave != null)
        Positioned(
          right: 10,
          top: 10,
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: IconButton(
              key: const Key('bookmark'),
              tooltip: 'Lưu hoạt động',
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                color: kInk,
              ),
              onPressed: onSave,
            ),
          ),
        ),
    ],
  );
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.saved,
    required this.onSave,
    this.liked = false,
    this.voted = false,
    this.likeCount = 0,
    this.voteCount = 0,
    this.onLike,
    this.onVote,
  });

  final Activity activity;
  final bool saved, liked, voted;
  final int likeCount, voteCount;
  final VoidCallback onSave;
  final VoidCallback? onLike, onVote;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoverImage(saved: saved, onSave: onSave),
          const SizedBox(height: 10),
          ActivityMeta(activity: a),
          const SizedBox(height: 8),
          Row(
            children: [
              _Reaction(
                key: Key('like-${a.id}'),
                icon: liked ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
                count: likeCount,
                color: liked ? kInk : kMute,
                onTap: onLike,
                tooltip: liked ? 'Bỏ thích' : 'Thích',
              ),
              const SizedBox(width: 14),
              _Reaction(
                key: Key('vote-${a.id}'),
                icon: voted ? Icons.lightbulb : Icons.lightbulb_outline,
                count: voteCount,
                color: voted ? const Color(0xFFE0A800) : kMute,
                onTap: onVote,
                tooltip: voted ? 'Bỏ đề xuất' : 'Đề xuất',
              ),
              const Spacer(),
              Text(
                '${a.slots} chỗ',
                style: const TextStyle(fontSize: 11, color: kMute),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            key: Key('detail-${a.id}'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    body: SafeArea(child: ActivityDetailPage(id: a.id)),
                  ),
                ),
              );
            },
            icon: const Text(
              'Xem chi tiết',
              style: TextStyle(color: kInk, fontWeight: FontWeight.w600),
            ),
            label: const Icon(Icons.arrow_forward, size: 16, color: kInk),
          ),
        ],
      ),
    );
  }
}

class _Reaction extends StatelessWidget {
  const _Reaction({
    super.key,
    required this.icon,
    required this.count,
    required this.color,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final int count;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Tag + số chỗ + tên + tổ chức + địa điểm/thời gian. Dùng chung cho thẻ và trang chi tiết.
class ActivityMeta extends StatelessWidget {
  const ActivityMeta({super.key, required this.activity, this.big = false});
  final Activity activity;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: kPale,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                a.category,
                style: const TextStyle(fontSize: 11, color: kInk),
              ),
            ),
            Text(
              'Cần ${a.slots} người',
              style: const TextStyle(fontSize: 11, color: Color(0xFF2C7A58)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          a.title,
          style: TextStyle(
            fontSize: big ? 22 : 16,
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
                child: Icon(Icons.verified, size: 14, color: Color(0xFF2C7A58)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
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
          ],
        ),
      ],
    );
  }
}
