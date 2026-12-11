import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/organization/organization_detail_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.onNavigateTab,
    this.initialQuery,
    this.initialLocation,
    this.filterVersion = 0,
  });

  final ValueChanged<int>? onNavigateTab;
  final String? initialQuery;
  final String? initialLocation;
  final int filterVersion;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _category = 'Tất cả';
  String _location = 'Tất cả';
  TimeFilter _timeFilter = TimeFilter.all;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyExternalFilters();
  }

  @override
  void didUpdateWidget(covariant ExplorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterVersion != oldWidget.filterVersion) {
      setState(_applyExternalFilters);
    }
  }

  void _applyExternalFilters() {
    if (widget.initialQuery != null) {
      _search.text = widget.initialQuery!;
    }
    if (widget.initialLocation != null && widget.initialLocation!.isNotEmpty) {
      _location = widget.initialLocation == 'Tất cả địa điểm'
          ? 'Tất cả'
          : widget.initialLocation!;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
      final isNoTeam = error == kNeedTeamToVoteMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          action: isNoTeam && widget.onNavigateTab != null
              ? SnackBarAction(
                  label: 'Đội của bạn',
                  onPressed: () => widget.onNavigateTab!(2),
                )
              : null,
        ),
      );
    }
  }

  Future<void> _toggleSave(Activity activity) async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final state = AppScope.of(context);
    final error = await state.toggleSaveAsync(activity.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (state.isSaved(activity.id)
                  ? 'Đã lưu hoạt động vào mục Đã lưu.'
                  : 'Đã bỏ lưu hoạt động.'),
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
    final categories = state.categories.isNotEmpty
        ? state.categories
        : kCategories;
    final selectedCategory = categories.contains(_category)
        ? _category
        : 'Tất cả';
    final locations = state.availableLocations;
    final selectedLocation = locations.contains(_location)
        ? _location
        : 'Tất cả';

    final items = filterActivities(
      state.publishedActivities,
      category: selectedCategory,
      location: selectedLocation,
      timeFilter: _timeFilter,
      query: _search.text,
    );

    return SingleChildScrollView(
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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                  if (state.isSupabaseMode)
                    IconButton(
                      tooltip: 'Tải lại danh sách',
                      onPressed: state.isLoading ? null : state.refresh,
                      icon: const Icon(Icons.refresh, color: kInk),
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
                    for (final c in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('chip-$c'),
                          label: Text(c),
                          selected: c == selectedCategory,
                          selectedColor: kInk,
                          labelStyle: TextStyle(
                            color: c == selectedCategory ? Colors.white : kInk,
                          ),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kLine),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/Image/pin.png', height: 16),
                        const SizedBox(width: 6),
                        DropdownButton<String>(
                          key: const Key('explore-location'),
                          value: selectedLocation,
                          underline: const SizedBox(),
                          isDense: true,
                          items: [
                            for (final loc in locations)
                              DropdownMenuItem(
                                value: loc,
                                child: Text(
                                  loc == 'Tất cả' ? 'Tất cả địa điểm' : loc,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: kInk,
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _location = value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tf in TimeFilter.values)
                        ChoiceChip(
                          key: Key('time-${tf.name}'),
                          label: Text(
                            tf.label,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: tf == _timeFilter,
                          selectedColor: kPale,
                          side: BorderSide(
                            color: tf == _timeFilter ? kInk : kLine,
                          ),
                          labelStyle: TextStyle(
                            color: kInk,
                            fontWeight: tf == _timeFilter
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _timeFilter = tf),
                        ),
                    ],
                  ),
                ],
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFB71C1C),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFFB71C1C),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: state.refresh,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (state.isLoading && state.activities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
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
                          onSave: () => _toggleSave(a),
                          onLike: () => _toggleLike(a),
                          onVote: () => _toggleVote(a),
                          onNavigateTab: widget.onNavigateTab,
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

/// Ảnh bìa: ưu tiên `Image.network` khi có `imageUrl` hợp lệ, fallback về gradient nếu lỗi.
class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    this.height = 150,
    this.saved = false,
    this.onSave,
    this.imageUrl,
  });

  final double height;
  final bool saved;
  final VoidCallback? onSave;
  final String? imageUrl;

  bool get _hasValidImageUrl {
    final raw = imageUrl?.trim() ?? '';
    if (raw.isEmpty) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _gradientFallback() => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: const LinearGradient(
        colors: [Color(0xFF2F8F6B), Color(0xFF8FE22E)],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (_hasValidImageUrl)
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imageUrl!.trim(),
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _gradientFallback(),
          ),
        )
      else
        _gradientFallback(),
      if (onSave != null)
        Positioned(
          right: 8,
          top: 8,
          child: Material(
            color: Colors.white,
            elevation: 1,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              key: const Key('bookmark'),
              tooltip: saved ? 'Bỏ lưu hoạt động' : 'Lưu hoạt động',
              constraints: const BoxConstraints(minWidth: 46, minHeight: 46),
              padding: const EdgeInsets.all(10),
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                color: kInk,
                size: 22,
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
    this.onNavigateTab,
  });

  final Activity activity;
  final bool saved, liked, voted;
  final int likeCount, voteCount;
  final VoidCallback onSave;
  final VoidCallback? onLike, onVote;
  final ValueChanged<int>? onNavigateTab;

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

  void _openOrganization(BuildContext context) {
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
        key: Key('card-${a.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CoverImage(saved: saved, onSave: onSave, imageUrl: a.imageUrl),
              const SizedBox(height: 10),
              ActivityMeta(
                activity: a,
                onOrgTap: () => _openOrganization(context),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _Reaction(
                    key: Key('like-${a.id}'),
                    icon: liked
                        ? Icons.thumb_up_alt
                        : Icons.thumb_up_alt_outlined,
                    count: likeCount,
                    showCount: true,
                    color: liked ? kInk : kMute,
                    backgroundColor: liked ? kPale : Colors.transparent,
                    onTap: onLike,
                    tooltip: liked ? 'Bỏ thích' : 'Thích',
                  ),
                  const SizedBox(width: 6),
                  _Reaction(
                    key: Key('vote-${a.id}'),
                    icon: voted ? Icons.lightbulb : Icons.lightbulb_outline,
                    showCount: false,
                    color: voted ? const Color(0xFFD99B00) : kMute,
                    backgroundColor: voted
                        ? const Color(0xFFFFF8E1)
                        : Colors.transparent,
                    onTap: onVote,
                    tooltip: voted
                        ? 'Bỏ đề xuất cho đội'
                        : 'Đề xuất cho đội',
                  ),
                  const Spacer(),
                  TextButton.icon(
                    key: Key('detail-${a.id}'),
                    onPressed: () => _openDetail(context),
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reaction extends StatelessWidget {
  const _Reaction({
    super.key,
    required this.icon,
    this.count = 0,
    this.showCount = true,
    required this.color,
    this.backgroundColor = Colors.transparent,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final int count;
  final bool showCount;
  final Color color;
  final Color backgroundColor;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 46, minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: color),
                if (showCount) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 13,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tag + số lượng (registeredCount/slots) + tên + tổ chức + địa điểm/thời gian.
/// Dùng chung cho thẻ và trang chi tiết.
class ActivityMeta extends StatelessWidget {
  const ActivityMeta({
    super.key,
    required this.activity,
    this.big = false,
    this.onOrgTap,
    this.orgTapKey,
  });

  final Activity activity;
  final bool big;
  final VoidCallback? onOrgTap;
  final Key? orgTapKey;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    final orgRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            a.org,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: onOrgTap != null ? kInk : kMute,
              fontWeight: onOrgTap != null ? FontWeight.w600 : FontWeight.w400,
              decoration: onOrgTap != null ? TextDecoration.underline : null,
            ),
          ),
        ),
        if (a.verified)
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(Icons.verified, size: 14, color: Color(0xFF2C7A58)),
          ),
      ],
    );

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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.people_outline,
                  size: 14,
                  color: Color(0xFF2C7A58),
                ),
                const SizedBox(width: 4),
                Text(
                  a.slotsSummary,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C7A58),
                  ),
                ),
              ],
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
        if (onOrgTap != null)
          InkWell(
            key: orgTapKey,
            onTap: onOrgTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: orgRow,
            ),
          )
        else
          orgRow,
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
