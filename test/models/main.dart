import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pages/activity_detail_page.dart';
import 'pages/explore_page.dart';

// ---------- Theme ----------
const kInk = Color(0xFF0F3D2E);
const kMint = Color(0xFF34E0A1);
const kLime = Color(0xFF8FE22E);
const kPale = Color(0xFFEEF5E1);
const kLine = Color(0xFFDBE5D6);
const kMute = Color(0xFF5D7268);
const kWide = 900.0; // >= 900px: layout web (nav ngang). Nhỏ hơn: layout mobile (tab dưới).

void main() => runApp(const VolunteerApp());

final _router = GoRouter(routes: [
  GoRoute(path: '/', builder: (c, s) => const Shell(index: 0, child: HomePage())),
  GoRoute(path: '/explore', builder: (c, s) => const Shell(index: 1, child: ExplorePage())),
  GoRoute(
    path: '/explore/:id',
    builder: (c, s) => Shell(index: 1, child: ActivityDetailPage(id: s.pathParameters['id']!)),
  ),
  GoRoute(path: '/teams', builder: (c, s) => const Shell(index: 2, child: Placeholder_('Đội của bạn'))),
  GoRoute(path: '/account', builder: (c, s) => const Shell(index: 3, child: Placeholder_('Tài khoản'))),
]);

class VolunteerApp extends StatelessWidget {
  const VolunteerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Volunteer Connect',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: kInk,
          textTheme: GoogleFonts.beVietnamProTextTheme(),
          scaffoldBackgroundColor: Colors.white,
        ),
      );
}

// ---------- Shell: web = thanh nav ngang, mobile = tab dưới ----------
const _tabs = [
  ('Trang chủ', Icons.home_outlined, '/'),
  ('Khám phá', Icons.explore_outlined, '/explore'),
  ('Đội của bạn', Icons.groups_outlined, '/teams'),
  ('Tài khoản', Icons.person_outline, '/account'),
];

class Shell extends StatelessWidget {
  const Shell({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= kWide;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kLine))),
          padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16),
          child: SafeArea(
            child: Row(children: [
              Image.asset('assets/logo.png', height: 30),
              const SizedBox(width: 8),
              const Text('Volunteer Connect', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kInk)),
              const Spacer(),
              if (wide) ...[
                for (var i = 0; i < _tabs.length - 1; i++)
                  TextButton(
                    onPressed: () => context.go(_tabs[i].$3),
                    child: Text(_tabs[i].$1,
                        style: TextStyle(
                            color: kInk,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            decoration: i == index ? TextDecoration.underline : null)),
                  ),
                const SizedBox(width: 12),
              ],
              IconButton(onPressed: () {}, icon: Image.asset('assets/bell.png', height: 22)),
              if (wide)
                OutlinedButton(onPressed: () => context.go('/account'), child: const Text('Đăng nhập'))
              else
                const CircleAvatar(radius: 16, backgroundColor: Color(0xFF8A9390)),
            ]),
          ),
        ),
      ),
      body: SingleChildScrollView(child: child),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => context.go(_tabs[i].$3),
              destinations: [
                for (final t in _tabs) NavigationDestination(icon: Icon(t.$2), label: t.$1),
              ],
            ),
    );
  }
}

class Placeholder_ extends StatelessWidget {
  const Placeholder_(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) => SizedBox(
      height: 400, child: Center(child: Text('$name – đang phát triển', style: const TextStyle(color: kMute))));
}

// ---------- Home ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= kWide;
    final actions = [
      ActionCard(
        color: kMint,
        icon: 'assets/clip.png',
        title: 'Đội tình nguyện của bạn',
        desc: 'Gia nhập đội tình nguyện để kết nối cùng những người có chung sở thích.',
        onTap: () => context.go('/teams'),
      ),
      ActionCard(
        color: kLime,
        icon: 'assets/people.png',
        title: 'Khám phá hoạt động',
        desc: 'Khám phá hoạt động tình nguyện phù hợp với bạn.',
        onTap: () => context.go('/explore'),
      ),
    ];
    return Column(children: [
      Container(
        width: double.infinity,
        color: kPale,
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: wide ? 56 : 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(children: [
              if (wide)
                const Text('Tìm đúng cơ hội – Kết nối đúng người',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: kInk, height: 1.2)),
              if (wide) const SizedBox(height: 8),
              const Text('Lan tỏa giá trị cộng đồng.', style: TextStyle(fontSize: 15, color: kMute)),
              const SizedBox(height: 24),
              const SearchCard(),
              const SizedBox(height: 24),
              wide
                  ? Row(children: [
                      Expanded(child: actions[0]),
                      const SizedBox(width: 20),
                      Expanded(child: actions[1]),
                    ])
                  : Column(children: [actions[0], const SizedBox(height: 14), actions[1]]),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: const PostCta(),
        ),
      ),
      const FooterBar(),
    ]);
  }
}

class SearchCard extends StatefulWidget {
  const SearchCard({super.key});
  @override
  State<SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<SearchCard> {
  final _q = TextEditingController();
  String _city = 'Tất cả địa điểm';
  static const _cities = ['Tất cả địa điểm', 'Hà Nội', 'TP. Hồ Chí Minh'];

  void _search() => context.go('/explore'); // TODO: truyền q + city sang trang Khám phá

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= kWide;
    final field = TextField(
      controller: _q,
      onSubmitted: (_) => _search(),
      decoration: const InputDecoration(
          hintText: 'Bạn muốn tham gia hoạt động gì?', prefixIcon: Icon(Icons.search), border: InputBorder.none),
    );
    final city = Row(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/pin.png', height: 18),
      const SizedBox(width: 6),
      DropdownButton<String>(
        value: _city,
        underline: const SizedBox(),
        items: [for (final c in _cities) DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))],
        onChanged: (v) => setState(() => _city = v!),
      ),
    ]);
    final button = FilledButton(
      onPressed: _search,
      style: FilledButton.styleFrom(
        backgroundColor: kMint,
        foregroundColor: kInk,
        side: const BorderSide(color: kInk, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Text('Tìm hoạt động', style: TextStyle(fontWeight: FontWeight.w600)),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: kLine)),
      child: wide
          ? Row(children: [Expanded(child: field), const VerticalDivider(), city, const SizedBox(width: 12), button])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              field,
              const Divider(height: 1),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [city, button]),
            ]),
    );
  }
}

class ActionCard extends StatelessWidget {
  const ActionCard({super.key, required this.color, required this.icon, required this.title, required this.desc, required this.onTap});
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
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Image.asset(icon, width: 34)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kInk)),
                const SizedBox(height: 3),
                Text(desc, style: const TextStyle(fontSize: 11, color: kInk, height: 1.3)),
              ]),
            ),
          ]),
        ),
      );
}

class PostCta extends StatelessWidget {
  const PostCta({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: kPale, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Bạn có một hoạt động ý nghĩa?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kInk)),
          const SizedBox(height: 6),
          const Text('Kết nối với những tình nguyện viên nhiệt huyết. Cùng lan tỏa tác động tích cực.',
              style: TextStyle(fontSize: 12, color: kMute, height: 1.5)),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () {}, // TODO: mở form đăng hoạt động
            style: OutlinedButton.styleFrom(
                foregroundColor: kInk, backgroundColor: Colors.white, side: const BorderSide(color: kInk, width: 1.5)),
            child: const Text('Đăng hoạt động'),
          ),
        ]),
      );
}

class FooterBar extends StatelessWidget {
  const FooterBar({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: kInk,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: const Text('Liên hệ - Volunteer Connect', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
      );
}
