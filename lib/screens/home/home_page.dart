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
    final actions = [
      ActionCard(
        color: kMint,
        icon: 'assets/Image/people.png',
        title: 'Đội tình nguyện của bạn',
        desc:
            'Gia nhập đội tình nguyện để kết nối cùng những người có chung sở thích.',
        onTap: () =>
            onNavigateTab(2), // Chuyển sang Tab 'Đội của bạn' (index 2)
      ),
      ActionCard(
        color: kLime,
        icon: 'assets/Image/clip.png',
        title: 'Khám phá hoạt động',
        desc: 'Khám phá hoạt động tình nguyện phù hợp với bạn.',
        onTap: () => onNavigateTab(1), // Chuyển sang Tab 'Khám phá' (index 1)
      ),
      if (state.isAdmin)
        ActionCard(
          color: kPale,
          icon: 'assets/Image/team.png',
          title: 'Quản trị hệ thống',
          desc:
              '${state.pendingCount} bài chờ duyệt · ${state.openReportCount} báo cáo mở.',
          onTap: () => _openAdmin(context),
        ),
    ];

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: kPale,
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 32 : 16,
              vertical: wide ? 56 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    if (wide) ...[
                      Text(
                        user == null
                            ? 'Tìm đúng cơ hội – Kết nối đúng người'
                            : 'Chào ${user.name}, cùng lan tỏa điều tốt đẹp',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      'Lan tỏa giá trị cộng đồng.',
                      style: const TextStyle(fontSize: 15, color: kMute),
                    ),
                    const SizedBox(height: 24),
                    SearchCard(
                      onSearch: (query, location) {
                        if (onSearchActivities != null) {
                          onSearchActivities!(query: query, location: location);
                        } else {
                          onNavigateTab(1);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    if (wide)
                      Row(
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 20),
                            Expanded(child: actions[i]),
                          ],
                        ],
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            actions[i],
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: PostCta(onPressed: () => _openPostEditor(context)),
            ),
          ),
          const FooterBar(),
        ],
      ),
    );
  }
}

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
    _q.dispose(); // Sửa lỗi rò rỉ bộ nhớ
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
      decoration: const InputDecoration(
        hintText: 'Bạn muốn tham gia hoạt động gì?',
        prefixIcon: Icon(Icons.search),
        border: InputBorder.none,
      ),
    );

    final city = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/Image/pin.png', height: 18),
        const SizedBox(width: 6),
        DropdownButton<String>(
          key: const Key('home-location-dropdown'),
          value: selectedCity,
          underline: const SizedBox(),
          items: [
            for (final c in cities)
              DropdownMenuItem(
                value: c,
                child: Text(c, style: const TextStyle(fontSize: 13)),
              ),
          ],
          onChanged: (v) {
            if (v != null) {
              setState(() => _city = v);
            }
          },
        ),
      ],
    );

    final button = FilledButton(
      key: const Key('home-search-submit'),
      onPressed: _triggerSearch,
      style: FilledButton.styleFrom(
        backgroundColor: kMint,
        foregroundColor: kInk,
        side: const BorderSide(color: kInk, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Text(
        'Tìm hoạt động',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
      ),
      child: wide
          ? Row(
              children: [
                Expanded(child: field),
                const VerticalDivider(),
                city,
                const SizedBox(width: 12),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field,
                const Divider(height: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [city, button],
                ),
              ],
            ),
    );
  }
}

class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final Color color;
  final String icon, title, desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kInk, width: 2),
        boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Image.asset(icon, width: 34)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: kInk,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class PostCta extends StatelessWidget {
  const PostCta({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: kPale,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bạn có một hoạt động ý nghĩa?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: kInk,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Kết nối với những tình nguyện viên nhiệt huyết. Cùng lan tỏa tác động tích cực.',
          style: TextStyle(fontSize: 12, color: kMute, height: 1.5),
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          key: const Key('home-post'),
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: kInk,
            backgroundColor: Colors.white,
            side: const BorderSide(color: kInk, width: 1.5),
          ),
          child: const Text('Đăng hoạt động'),
        ),
      ],
    ),
  );
}

class FooterBar extends StatelessWidget {
  const FooterBar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: kInk,
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    child: const Text(
      'Liên hệ - Volunteer Connect',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      ),
    ),
  );
}
