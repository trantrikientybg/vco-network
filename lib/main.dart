import 'package:flutter/material.dart';
import 'home_page.dart';
import 'explore_page.dart';
import 'team_page.dart';
//import 'package:google_fonts/google_fonts.dart';

// ---------- Theme ----------
const kInk = Color(0xFF0F3D2E);
const kMint = Color(0xFF34E0A1);
const kLime = Color(0xFF8FE22E);
const kPale = Color(0xFFEEF5E1);
const kLine = Color(0xFFDBE5D6);
const kMute = Color(0xFF5D7268);
const kWide = 900.0; // >= 900px: layout web (nav ngang). Nhỏ hơn: layout mobile (tab dưới).

void main() => runApp(const VolunteerApp());

class VolunteerApp extends StatelessWidget {
  const VolunteerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Volunteer Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kInk,
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w700),
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const Shell(),
    );
  }
}

// ---------- Shell: Web = Navigation ngang, Mobile = Tab dưới ----------
const _tabs = [
  ('Trang chủ', Icons.home_outlined, 'assets/Image/home.png'),
  ('Khám phá', Icons.explore_outlined, 'assets/Image/clip.png'),
  ('Đội của bạn', Icons.groups_outlined, 'assets/Image/team.png'),
  ('Đã lưu', Icons.bookmark_outline, 'assets/Image/pin.png'),
  ('Tài khoản', Icons.person_outline, 'assets/Image/people.png'),
];

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;

    final pages = [
      HomePage(onNavigateTab: _onTabSelected),
      ExplorePage(onNavigateTab: _onTabSelected),
      TeamPage(onNavigateTab: _onTabSelected),
      const PlaceholderView(name: 'Đã lưu'),
      const PlaceholderView(name: 'Tài khoản'),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: kLine)),
          ),
          padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16),
          child: SafeArea(
            child: Row(
              children: [
                Image.asset('assets/Image/logo.png', height: 30),
                const SizedBox(width: 8),
                const Text(
                  'Volunteer Connect',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kInk),
                ),
                const Spacer(),
                if (wide) ...[
                  for (var i = 0; i < _tabs.length - 1; i++)
                    TextButton.icon(
                      onPressed: () => _onTabSelected(i),
                      icon: Image.asset(_tabs[i].$3, height: 22),
                      label: Text(
                        _tabs[i].$1,
                        style: TextStyle(
                          color: kInk,
                          fontWeight: i == _currentIndex ? FontWeight.w700 : FontWeight.w500,
                          decoration: i == _currentIndex ? TextDecoration.underline : null,
                        ),
                      ),
                    ),
                  const SizedBox(width: 12),
                ],
                IconButton(
                  onPressed: () {},
                  icon: Image.asset('assets/Image/bell.png', height: 22),
                  tooltip: 'Thông báo',
                ),
                if (wide)
                  OutlinedButton(
                    onPressed: () => _onTabSelected(3),
                    child: const Text('Đăng nhập'),
                  )
                else
                  const CircleAvatar(radius: 16, backgroundColor: Color(0xFF8A9390)),
              ],
            ),
          ),
        ),
      ),
      // IndexedStack giúp giữ nguyên trạng thái từng Tab khi chuyển đổi
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              destinations: [
                for (final t in _tabs) NavigationDestination(icon: Icon(t.$2), label: t.$1),
              ],
            ),
    );
  }
}

class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: Center(
        child: Text(
          '$name – đang phát triển',
          style: const TextStyle(color: kMute),
        ),
      ),
    );
  }
}
