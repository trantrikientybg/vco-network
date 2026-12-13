import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vco_network/core/config/supabase_config.dart';
import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/screens/account/account_page.dart';
import 'package:vco_network/screens/activity/saved_page.dart';
import 'package:vco_network/screens/admin/admin_page.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart';
import 'package:vco_network/screens/home/home_page.dart';
import 'package:vco_network/screens/team/team_page.dart';

export 'package:vco_network/core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}

  var useSupabase = false;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
    useSupabase = true;
  }

  runApp(VolunteerApp(useSupabase: useSupabase));
}

class VolunteerApp extends StatefulWidget {
  const VolunteerApp({super.key, this.initialState, this.useSupabase = false});

  /// Cho phép test bơm sẵn state mà không cần dữ liệu mạng.
  final AppState? initialState;
  final bool useSupabase;

  @override
  State<VolunteerApp> createState() => _VolunteerAppState();
}

class _VolunteerAppState extends State<VolunteerApp> {
  late final AppState _state = _createState();

  AppState _createState() {
    if (widget.initialState != null) return widget.initialState!;
    if (widget.useSupabase) {
      final state = AppState.supabase();
      state.initialize();
      return state;
    }
    return AppState.seeded();
  }

  @override
  void dispose() {
    if (widget.initialState == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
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
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),
        home: const Shell(),
      ),
    );
  }
}

// ---------- Shell: Web = Navigation ngang, Mobile = Tab dưới ----------
const _tabs = [
  ('Trang chủ', Icons.home_outlined, 'assets/Image/home.png'),
  ('Khám phá', Icons.explore_outlined, 'assets/Image/explore.png'),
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
  String? _exploreQuery;
  String? _exploreLocation;
  int _exploreFilterVersion = 0;

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  void _onSearchFromHome({String? query, String? location}) {
    setState(() {
      _exploreQuery = query;
      _exploreLocation = location;
      _exploreFilterVersion++;
      _currentIndex = 1;
    });
  }

  Future<void> _openAuth() async {
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AuthPage()));
  }

  void _openAdmin({int initialTab = 0}) {
    final state = AppScope.of(context);
    if (!state.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chức năng này chỉ dành cho quản trị viên.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AdminPage(initialTab: initialTab)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final user = state.currentUser;

    final pages = [
      HomePage(
        onNavigateTab: _onTabSelected,
        onSearchActivities: _onSearchFromHome,
      ),
      ExplorePage(
        onNavigateTab: _onTabSelected,
        initialQuery: _exploreQuery,
        initialLocation: _exploreLocation,
        filterVersion: _exploreFilterVersion,
      ),
      TeamPage(onNavigateTab: _onTabSelected),
      SavedPage(onNavigateTab: _onTabSelected),
      AccountPage(onNavigateTab: _onTabSelected),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFEFE8DD), width: 1)),
          ),
          padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16),
          child: SafeArea(
            child: Row(
              children: [
                Image.asset('assets/Image/logo.png', height: 32),
                const SizedBox(width: 10),
                const Text(
                  'Volunteer Connect',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF1C3A33),
                    letterSpacing: -0.2,
                  ),
                ),
                const Spacer(),
                if (wide) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _tabs.length - 1; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _onTabSelected(i),
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: i == _currentIndex
                                  ? kXanhNhe.withOpacity(0.5)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border : Border.all(
                                color: i == _currentIndex
                                    ? kXanhCoVit
                                    : Colors.transparent
                              )
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  _tabs[i].$3,
                                  height: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _tabs[i].$1,
                                  style: TextStyle(
                                    fontWeight: i == _currentIndex
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(width: 16),
                ],
                IconButton(
                  onPressed: () => state.isAdmin
                      ? _openAdmin(initialTab: 3)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.isAdmin
                                  ? 'Bạn có báo cáo mới cần xử lý.'
                                  : 'Chưa có thông báo mới.',
                            ),
                          ),
                        ),
                  icon: Badge(
                    isLabelVisible: state.isAdmin && state.openReportCount > 0,
                    label: Text('${state.openReportCount}'),
                    child: Image.asset('assets/Image/bell.png', height: 22),
                  ),
                  tooltip: 'Thông báo',
                ),
                if (state.isAdmin)
                  IconButton(
                    key: const Key('header-admin'),
                    onPressed: () => _openAdmin(),
                    icon: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: kXanhCoVit,
                    ),
                    tooltip: 'Quản trị hệ thống',
                  ),
                if (user == null)
                  wide
                      ? OutlinedButton(
                          key: const Key('header-login'),
                          onPressed: _openAuth,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kXanhCoVit,
                            side: const BorderSide(color: kXanhCoVit, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Đăng nhập'),
                        )
                      : IconButton(
                          key: const Key('header-login-icon'),
                          onPressed: _openAuth,
                          icon: const Icon(Icons.login, color: kXanhCoVit),
                          tooltip: 'Đăng nhập',
                        )
                else
                  PopupMenuButton<String>(
                    key: const Key('header-user-menu'),
                    tooltip: 'Tài khoản của ${user.name}',
                    onSelected: (value) {
                      switch (value) {
                        case 'account':
                          _onTabSelected(4);
                          break;
                        case 'admin':
                          _openAdmin();
                          break;
                        case 'logout':
                          state.logout();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Đã đăng xuất.')),
                          );
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text(
                          '${user.name} · ${user.role.label}',
                          style: const TextStyle(fontSize: 12, color: kMute),
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'account',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.person_outline),
                          title: Text('Tài khoản của tôi'),
                        ),
                      ),
                      if (state.isAdmin)
                        const PopupMenuItem(
                          value: 'admin',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.admin_panel_settings_outlined),
                            title: Text('Quản trị hệ thống'),
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'logout',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.logout),
                          title: Text('Đăng xuất'),
                        ),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: kXanhCoVit,
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (wide) ...[
                            const SizedBox(width: 8),
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF718096),
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      // IndexedStack giúp giữ nguyên trạng thái từng Tab khi chuyển đổi
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.$2), label: t.$1),
              ],
            ),
    );
  }
}

/// Giữ tương thích với các màn hình cũ chưa dùng dữ liệu thật.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 400,
    child: Center(
      child: Text(
        '$name – đang phát triển',
        style: const TextStyle(color: kMute),
      ),
    ),
  );
}
