import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/organization/organization_detail_page.dart';
import 'package:vco_network/widgets/responsive_card_grid.dart';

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

  void _resetFilters() {
    setState(() {
      _category = 'Tất cả';
      _location = 'Tất cả';
      _timeFilter = TimeFilter.all;
      _search.clear();
    });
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
  void dispose() {
    _search.dispose();
    super.dispose();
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

    final hasActiveFilters =
        selectedCategory != 'Tất cả' ||
        selectedLocation != 'Tất cả' ||
        _timeFilter != TimeFilter.all ||
        _search.text.trim().isNotEmpty;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16, vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tiêu đề & bộ lọc căn giữa cân đối, gọn gàng
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 24 : 16,
                  vertical: wide ? 18 : 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: kLine),
                  boxShadow: kSoftShadow,
                ),
                child: Column(
                  children: [
                    Text(
                      'Bắt đầu từ một điều nhỏ nhất',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: wide ? 24 : 21,
                        fontWeight: FontWeight.w800,
                        color: kTextDeep,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Những hoạt động đang mở đăng ký có thể dành cho bạn.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: kMute),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: TextField(
                        key: const Key('explore-search'),
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          hintText:
                              'Tìm theo tên, tổ chức, địa điểm, kỹ năng...',
                          hintStyle: const TextStyle(color: kMute, fontSize: 13.5),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: kXanhCoVit,
                          ),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Xóa tìm kiếm',
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          filled: true,
                          fillColor: kKemAm,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(color: kLine),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(color: kLine),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(
                              color: kXanhCoVit,
                              width: 1.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: ChoiceChip(
                                key: Key('chip-$c'),
                                visualDensity: VisualDensity.compact,
                                label: Text(c),
                                selected: c == selectedCategory,
                                selectedColor: kXanhCoVit,
                                backgroundColor: kKemAm,
                                side: BorderSide(
                                  color: c == selectedCategory
                                      ? kXanhCoVit
                                      : kLine,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                labelStyle: TextStyle(
                                  color: c == selectedCategory
                                      ? Colors.white
                                      : kTextDeep,
                                  fontWeight: c == selectedCategory
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 12,
                                ),
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _category = c),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: kKemAm,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: kLine),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset('assets/Image/pin.png', height: 14),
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
                                        loc == 'Tất cả'
                                            ? 'Tất cả địa điểm'
                                            : loc,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: kTextDeep,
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
                        for (final tf in TimeFilter.values)
                          ChoiceChip(
                            key: Key('time-${tf.name}'),
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              tf.label,
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            selected: tf == _timeFilter,
                            selectedColor: kBeCat,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: tf == _timeFilter ? kXanhCoVit : kLine,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            labelStyle: TextStyle(
                              color: tf == _timeFilter ? kXanhCoVit : kMute,
                              fontWeight: tf == _timeFilter
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _timeFilter = tf),
                          ),
                        if (hasActiveFilters)
                          TextButton.icon(
                            onPressed: _resetFilters,
                            icon: const Icon(Icons.restart_alt, size: 16),
                            label: const Text('Đặt lại'),
                          ),
                        if (state.isSupabaseMode)
                          IconButton(
                            tooltip: 'Tải lại danh sách',
                            onPressed: state.isLoading ? null : state.refresh,
                            icon: const Icon(Icons.refresh, color: kXanhCoVit),
                          ),
                        if (state.canPost())
                          FilledButton.icon(
                            key: const Key('explore-post'),
                            onPressed: _openPostEditor,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Đăng hoạt động'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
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
                            fontSize: 12.5,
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
              const SizedBox(height: 16),
              if (state.isLoading && state.activities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kLine),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 40,
                        color: kMute,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Chưa có hoạt động phù hợp.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: kTextDeep,
                        ),
                      ),
                      if (hasActiveFilters) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _resetFilters,
                          child: const Text('Xem tất cả hoạt động'),
                        ),
                      ],
                    ],
                  ),
                )
              else
                ResponsiveCardGrid(
                  children: [
                    for (final a in items)
                      ActivityCard(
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
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ảnh bìa: ưu tiên `Image.network` khi có `imageUrl` hợp lệ, fallback về minh họa theo lĩnh vực.
class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    this.height = 165,
    this.saved = false,
    this.onSave,
    this.imageUrl,
    this.category,
    this.fallbackAsset,
    this.borderRadius = 14,
  });

  final double height;
  final bool saved;
  final VoidCallback? onSave;
  final String? imageUrl;
  final String? category;
  final String? fallbackAsset;
  final double borderRadius;

  bool get _hasValidImageUrl {
    final raw = imageUrl?.trim() ?? '';
    if (raw.isEmpty) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  String get _resolvedFallback =>
      fallbackAsset ?? categoryCoverAsset(category ?? '');

  Widget _assetFallback() => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius),
    child: Image.asset(
      _resolvedFallback,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: const LinearGradient(
            colors: [kXanhCoVit, Color(0xFF2E8B7F)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (_hasValidImageUrl)
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.network(
            imageUrl!.trim(),
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _assetFallback(),
          ),
        )
      else
        _assetFallback(),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: 44,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(borderRadius),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.14),
                ],
              ),
            ),
          ),
        ),
      ),
      if (onSave != null)
        Positioned(
          right: 10,
          top: 10,
          child: Material(
            color: Colors.white.withValues(alpha: 0.94),
            elevation: 2,
            shadowColor: const Color(0x2616332D),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              key: const Key('bookmark'),
              tooltip: saved ? 'Bỏ lưu hoạt động' : 'Lưu hoạt động',
              constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
              padding: const EdgeInsets.all(9),
              icon: Icon(
                saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: saved ? kCamSanHo : kXanhCoVit,
                size: 21,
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: kLine),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('card-${a.id}'),
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openDetail(context),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverImage(
                  height: 145,
                  saved: saved,
                  onSave: onSave,
                  imageUrl: a.imageUrl,
                  category: a.category,
                ),
                const SizedBox(height: 12),
                ActivityMeta(
                  activity: a,
                  onOrgTap: () => _openOrganization(context),
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: kLine),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _Reaction(
                      key: Key('like-${a.id}'),
                      icon: liked
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_alt_outlined,
                      count: likeCount,
                      showCount: true,
                      color: liked ? kXanhCoVit : kMute,
                      backgroundColor: liked
                          ? kXanhCoVit.withValues(alpha: 0.10)
                          : Colors.transparent,
                      onTap: onLike,
                      tooltip: liked ? 'Bỏ thích' : 'Thích',
                    ),
                    const SizedBox(width: 6),
                    _Reaction(
                      key: Key('vote-${a.id}'),
                      icon: voted
                          ? Icons.lightbulb_rounded
                          : Icons.lightbulb_outline_rounded,
                      showCount: false,
                      color: voted ? kCamDam : kMute,
                      backgroundColor: voted
                          ? kVangNghe.withValues(alpha: 0.20)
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
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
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
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: color),
                if (showCount) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 13,
                      color: color,
                      fontWeight: FontWeight.w700,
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
              fontSize: 12.5,
              color: onOrgTap != null ? kXanhCoVit : kMute,
              fontWeight: onOrgTap != null ? FontWeight.w600 : FontWeight.w500,
              decoration: onOrgTap != null ? TextDecoration.underline : null,
            ),
          ),
        ),
        if (a.verified)
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(Icons.verified, size: 14, color: kXanhCoVit),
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: kXanhCoVit.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 14,
                    color: kXanhCoVit,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    a.slotsSummary,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: kXanhCoVit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          a.title,
          maxLines: big ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: big ? 24 : 16.5,
            fontWeight: FontWeight.w700,
            color: kTextDeep,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 5),
        if (onOrgTap != null)
          InkWell(
            key: orgTapKey,
            onTap: onOrgTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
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
          ],
        ),
      ],
    );
  }
}
