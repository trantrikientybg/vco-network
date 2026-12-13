import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/admin/admin_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart' show ActivityCard;
import 'package:vco_network/widgets/responsive_card_grid.dart';

// ---------- Home Page ----------
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onNavigateTab,
    this.onSearchActivities,
  });

  final ValueChanged<int> onNavigateTab;
  final void Function({String? query, String? location})? onSearchActivities;

  Future<void> _openPostEditor(BuildContext context) async {
    if (!await ensurePermission(context, canPost: true) || !context.mounted) {
      return;
    }
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const PostEditorPage()));
  }

  void _openAdmin(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AdminPage()));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final state = AppScope.of(context);
    final user = state.currentUser;
    final featured = state.publishedActivities.take(3).toList(growable: false);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Banner Section (căn giữa cân đối)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kKemAm, kBeCat],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border(bottom: BorderSide(color: kLine)),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 24 : 16,
              vertical: wide ? 44 : 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: kLine),
                        boxShadow: kSoftShadow,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: kCamSanHo,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Điểm hẹn của những điều tốt đẹp',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: kXanhCoVit,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Text(
                        user == null
                            ? 'Tìm đúng cơ hội – Kết nối đúng người'
                            : 'Chào ${user.name}, cùng lan tỏa điều tốt đẹp',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: wide ? 40 : 26,
                          fontWeight: FontWeight.w800,
                          color: kTextDeep,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: const Text(
                        'Khám phá các hoạt động tình nguyện uy tín, đồng hành cùng đội nhóm và tạo tác động tích cực cho cộng đồng.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: kMute,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    // Search Pill Card (căn giữa)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 860),
                      child: SearchCard(
                        onSearch: (query, location) {
                          if (onSearchActivities != null) {
                            onSearchActivities!(
                              query: query,
                              location: location,
                            );
                          } else {
                            onNavigateTab(1);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Ảnh minh họa cộng đồng (Nano Banana)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: kCardShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(21),
                          child: AspectRatio(
                            aspectRatio: wide ? 21 / 8 : 16 / 9,
                            child: Image.asset(
                              'assets/Image/hero_community.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Action Cards Grid
                    if (wide)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: TeamActionCard(
                                onTap: () => onNavigateTab(2),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: ExploreActionCard(
                                onTap: () => onNavigateTab(1),
                              ),
                            ),
                            if (state.isAdmin) ...[
                              const SizedBox(width: 20),
                              Expanded(
                                child: AdminActionCard(
                                  pendingCount: state.pendingCount,
                                  openReportCount: state.openReportCount,
                                  onTap: () => _openAdmin(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      Column(
                        children: [
                          TeamActionCard(onTap: () => onNavigateTab(2)),
                          const SizedBox(height: 16),
                          ExploreActionCard(onTap: () => onNavigateTab(1)),
                          if (state.isAdmin) ...[
                            const SizedBox(height: 16),
                            AdminActionCard(
                              pendingCount: state.pendingCount,
                              openReportCount: state.openReportCount,
                              onTap: () => _openAdmin(context),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Hoạt động nổi bật (căn giữa cân đối)
          if (featured.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 24 : 16,
                vertical: 32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                  child: Column(
                    children: [
                      const Text(
                        'Hoạt động nổi bật',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: kTextDeep,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Những cơ hội đang thu hút nhiều tình nguyện viên quan tâm.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: kMute),
                      ),
                      const SizedBox(height: 20),
                      ResponsiveCardGrid(
                        children: [
                          for (final a in featured)
                            ActivityCard(
                              activity: a,
                              saved: state.isSaved(a.id),
                              liked: state.isLiked(a.id),
                              voted: state.isVoted(a.id),
                              likeCount: state.likeCount(a.id),
                              onSave: () async {
                                if (!await ensureSignedIn(context) ||
                                    !context.mounted) {
                                  return;
                                }
                                await state.toggleSaveAsync(a.id);
                              },
                              onLike: () async {
                                if (!await ensureSignedIn(context) ||
                                    !context.mounted) {
                                  return;
                                }
                                await state.toggleLikeAsync(a.id);
                              },
                              onVote: () async {
                                if (!await ensureSignedIn(context) ||
                                    !context.mounted) {
                                  return;
                                }
                                final err = await state.toggleTeamVoteAsync(a.id);
                                if (err != null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(err)),
                                  );
                                }
                              },
                              onNavigateTab: onNavigateTab,
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: () => onNavigateTab(1),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: const Text('Xem tất cả hoạt động'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Bottom CTA Section
          Padding(
            padding: EdgeInsets.fromLTRB(
              wide ? 24 : 16,
              featured.isNotEmpty ? 4 : 28,
              wide ? 24 : 16,
              32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: PostCta(onPressed: () => _openPostEditor(context)),
              ),
            ),
          ),
          const FooterBar(),
        ],
      ),
    );
  }
}

// ---------- Search Card ----------
class SearchCard extends StatefulWidget {
  const SearchCard({super.key, required this.onSearch});

  final void Function(String query, String location) onSearch;

  @override
  State<SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<SearchCard> {
  final _q = TextEditingController();
  String _city = 'Tất cả địa điểm';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    final loc = _city == 'Tất cả địa điểm' ? 'Tất cả' : _city;
    widget.onSearch(_q.text.trim(), loc);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final state = AppScope.of(context);
    final dynamicLocations = state.availableLocations
        .where((l) => l != 'Tất cả')
        .toList();
    final cities = [
      'Tất cả địa điểm',
      if (dynamicLocations.isEmpty) ...['Hà Nội', 'TP. Hồ Chí Minh'],
      ...dynamicLocations,
    ];
    final selectedCity = cities.contains(_city) ? _city : 'Tất cả địa điểm';

    final field = TextField(
      key: const Key('home-search-input'),
      controller: _q,
      onSubmitted: (_) => _triggerSearch(),
      style: const TextStyle(fontSize: 14, color: kTextDeep),
      decoration: const InputDecoration(
        hintText: 'Bạn muốn tham gia hoạt động gì? Hãy khám phá nhé.',
        hintStyle: TextStyle(color: kMute, fontSize: 14),
        prefixIcon: Icon(Icons.search_rounded, color: kXanhCoVit),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        contentPadding: EdgeInsets.symmetric(vertical: 14),
      ),
    );

    final city = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_outlined, color: kXanhCoVit, size: 19),
        const SizedBox(width: 4),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            key: const Key('home-location-dropdown'),
            value: selectedCity,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: kMute,
            ),
            items: [
              for (final c in cities)
                DropdownMenuItem(
                  value: c,
                  child: Text(
                    c,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: kTextDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => _city = v);
              }
            },
          ),
        ),
      ],
    );

    final button = FilledButton.icon(
      key: const Key('home-search-submit'),
      onPressed: _triggerSearch,
      style: FilledButton.styleFrom(
        backgroundColor: kXanhCoVit,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 0,
      ),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.search_rounded, size: 18),
      label: const Text(
        'Tìm hoạt động',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );

    return Container(
      padding: EdgeInsets.all(wide ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(wide ? 40 : 24),
        border: Border.all(color: kLine, width: 1.5),
        boxShadow: kCardShadow,
      ),
      child: wide
          ? Row(
              children: [
                const SizedBox(width: 8),
                Expanded(child: field),
                Container(
                  height: 24,
                  width: 1,
                  color: kLine,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                city,
                const SizedBox(width: 12),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field,
                const Divider(height: 1, color: kLine),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [city, button],
                ),
              ],
            ),
    );
  }
}

// ---------- Left Action Card: Đội tình nguyện ----------
class TeamActionCard extends StatelessWidget {
  const TeamActionCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 186),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF15564E), kXanhCoVit, Color(0xFF2B877B)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x221F6E66),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: const Text(
                            'Cùng nhau hành động',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Đội tình nguyện của bạn',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 19,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Gia nhập đội tình nguyện để kết nối, đề xuất ý tưởng và bình chọn lịch đi cùng nhau.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xE6FFFFFF),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kXanhCoVit,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text(
                      'Vào đội ngay',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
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

// ---------- Right Action Card: Khám phá hoạt động ----------
class ExploreActionCard extends StatelessWidget {
  const ExploreActionCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 186),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFF6A531), kVangNghe, Color(0xFFF8CB72)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22EEA73B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.explore_rounded,
                            color: Color(0xFF3E2605),
                            size: 22,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                          child: const Text(
                            'Nhiều hoạt động mới',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4A2E04),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Khám phá hoạt động',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 19,
                        color: Color(0xFF2C1D08),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Lọc theo lĩnh vực, địa điểm và thời gian rảnh để chọn hoạt động phù hợp nhất với bạn.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF4A3516),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2C1D08),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text(
                      'Khám phá ngay',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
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

// ---------- Admin Action Card ----------
class AdminActionCard extends StatelessWidget {
  const AdminActionCard({
    super.key,
    required this.pendingCount,
    required this.openReportCount,
    required this.onTap,
  });

  final int pendingCount;
  final int openReportCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 186),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white,
        border: Border.all(color: kLine, width: 1.5),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kBeCat,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: kXanhCoVit,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Quản trị hệ thống',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 19,
                        color: kTextDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$pendingCount bài chờ duyệt · $openReportCount báo cáo mở.',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: kMute,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: onTap,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Vào quản trị'),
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

// ---------- Post CTA Card ----------
class PostCta extends StatelessWidget {
  const PostCta({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kLine, width: 1.5),
        boxShadow: kCardShadow,
      ),
      padding: EdgeInsets.all(wide ? 28 : 22),
      child: wide
          ? Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kCamSanHo.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.campaign_outlined,
                    size: 30,
                    color: kCamSanHo,
                  ),
                ),
                const SizedBox(width: 20),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bạn có một hoạt động ý nghĩa?',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: kTextDeep,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Kết nối với những tình nguyện viên nhiệt huyết. Cùng lan tỏa tác động tích cực.',
                        style: TextStyle(
                          fontSize: 14,
                          color: kMute,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                FilledButton.icon(
                  key: const Key('home-post'),
                  onPressed: onPressed,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Đăng hoạt động'),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kCamSanHo.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.campaign_outlined,
                    size: 26,
                    color: kCamSanHo,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bạn có một hoạt động ý nghĩa?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 19,
                    color: kTextDeep,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Kết nối với những tình nguyện viên nhiệt huyết. Cùng lan tỏa tác động tích cực.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: kMute,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('home-post'),
                  onPressed: onPressed,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Đăng hoạt động'),
                ),
              ],
            ),
    );
  }
}

// ---------- Footer Bar ----------
class FooterBar extends StatelessWidget {
  const FooterBar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: kXanhCoVit,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
        child: const Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Text(
              'Volunteer Connect',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            Text(
              'Lan tỏa giá trị cộng đồng',
              style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
