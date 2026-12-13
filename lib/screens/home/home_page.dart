import 'package:flutter/material.dart';

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/screens/activity/post_editor_page.dart';
import 'package:vco_network/screens/admin/admin_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';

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

    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Banner Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFAF6EE), Color(0xFFF3ECE1)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 32 : 16,
              vertical: wide ? 48 : 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  children: [
                    // Heading title
                    if (user == null)
                      _buildHeroTitle(
                        mainText: 'Tìm đúng cơ hội - Kết nối đúng người ',
                        wide: wide,
                      )
                    else
                      _buildHeroTitle(
                        mainText: 'Chào ${user.name}, hãy cùng lan tỏa thật nhiều điều tốt đẹp',
                        wide: wide,
                      ),
                    const SizedBox(height: 10),
                    const Text(
                      'Cùng chung tay giữ gìn và đóng góp cho xã hội ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7A72),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Search Pill Card
                    SearchCard(
                      onSearch: (query, location) {
                        if (onSearchActivities != null) {
                          onSearchActivities!(query: query, location: location);
                        } else {
                          onNavigateTab(1);
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    // Action Cards Grid
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
          // Bottom CTA Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: PostCta(onPressed: () => _openPostEditor(context)),
            ),
          ),
          const FooterBar(),
        ],
      ),
    );
  }

  Widget _buildHeroTitle({
    required String mainText,
    required bool wide,
  }) {
    final double fontSize = wide ? 38 : 24;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: mainText,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1C3A33),
                  height: 1.2,
                ),
              ),
              WidgetSpan(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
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
      style: const TextStyle(fontSize: 14, color: Color(0xFF1C3A33)),
      decoration: const InputDecoration(
        hintText: 'Bạn muốn tham gia hoạt động gì? Hãy khám phá nhé.',
        hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 14),
      ),
    );

    final city = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 20),
        const SizedBox(width: 4),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            key: const Key('home-location-dropdown'),
            value: selectedCity,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
            items: [
              for (final c in cities)
                DropdownMenuItem(
                  value: c,
                  child: Text(
                    c,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF334155),
                      fontWeight: FontWeight.w500,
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
        backgroundColor: kXanhNhe,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      label: const Icon(Icons.search_rounded, size: 18),
      icon: const Text(
        'Tìm hoạt động',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );

    return Container(
      padding: EdgeInsets.all(wide ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0xFFEFE8DD), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: wide
          ? Row(
              children: [
                const SizedBox(width: 8),
                Expanded(child: field),
                Container(
                  height: 24,
                  width: 1,
                  color: const Color(0xFFE2E8F0),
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
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
      height: 185,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF15564E), Color(0xFF1F6E66), Color(0xFF2E8B7F)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F6E66),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Graphic Illustration overlay
          Positioned(
            right: -10,
            bottom: -10,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset('assets/Image/people.png', height: 160),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Đội tình nguyện của bạn',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Gia nhập đội tình nguyện để kết nối cùng những người có chung sở thích.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xE6FFFFFF),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: const Text(
                        'Nhiều đội đang chờ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1F6E66),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Text(
                        'Vào đội ngay',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      label: const Icon(Icons.arrow_forward_rounded, size: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
      height: 185,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFF9B036), Color(0xFFEEA73B), Color(0xFFFCD485)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AEEA73B),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Graphic Illustration overlay
          Positioned(
            right: -10,
            bottom: -10,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset('assets/Image/explore.png', height: 160),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Khám phá hoạt động',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Color(0xFF2C1D08),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Khám phá hoạt động tình nguyện phù hợp với bạn.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF4A3E2C),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.6)),
                      ),
                      child: const Text(
                        'Nhiều hoạt động mới',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5C3800),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF2C1D08),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Text(
                        'Khám phá ngay',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      label: const Icon(Icons.arrow_forward_rounded, size: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
      height: 185,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: kBeCat,
        border: Border.all(color: const Color(0xFFE8E0D5), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quản trị hệ thống',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(0xFF1C3A33),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$pendingCount bài chờ duyệt · $openReportCount báo cáo mở.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7A72),
                    height: 1.4,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: ElevatedButton.icon(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kXanhCoVit,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                icon: const Text(
                  'Vào quản trị',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                label: const Icon(Icons.arrow_forward_rounded, size: 16),
              ),
            ),
          ],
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
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3ECE1), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bạn có một hoạt động ý nghĩa?',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 19,
                    color: Color(0xFF1C3A33),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Kết nối với những tình nguyện viên nhiệt huyết. Cùng lan tỏa tác động tích cực.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF6B7A72),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('home-post'),
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: kXanhCoVit,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  icon: const Text(
                    'Đăng hoạt động',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  label: const Icon(Icons.add_rounded, size: 18),
                ),
              ],
            ),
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
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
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
              style: TextStyle(
                color: Color(0xE6FFFFFF),
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
}
