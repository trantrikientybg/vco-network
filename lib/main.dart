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
        theme: buildAppTheme(),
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
            border: Border(bottom: BorderSide(color: kLine, width: 1)),
          ),
          padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => _onTabSelected(0),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset('assets/Image/logo.png', height: 30),
                                const SizedBox(width: 8),
                                const Flexible(
                                  child: Text(
                                    'Volunteer Connect',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                      color: kTextDeep,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (wide) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < _tabs.length - 1; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            _HeaderNavItem(
                              label: _tabs[i].$1,
                              assetPath: _tabs[i].$3,
                              selected: i == _currentIndex,
                              onTap: () => _onTabSelected(i),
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
                              const SnackBar(
                                content: Text('Chưa có thông báo mới.'),
                              ),
                            ),
                      icon: Badge(
                        isLabelVisible:
                            state.isAdmin && state.openReportCount > 0,
                        backgroundColor: kCamSanHo,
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
                    const SizedBox(width: 4),
                    if (user == null)
                      wide
                          ? OutlinedButton(
                              key: const Key('header-login'),
                              onPressed: _openAuth,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: kXanhCoVit,
                                side: const BorderSide(
                                  color: kXanhCoVit,
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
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
                              style: const TextStyle(
                                fontSize: 12,
                                color: kMute,
                              ),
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
                                leading: Icon(
                                  Icons.admin_panel_settings_outlined,
                                ),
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kKemAm,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: kLine),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: kXanhCoVit,
                                child: Text(
                                  user.initials,
                                  style: const TextStyle(
                                    fontSize: 11,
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
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: kTextDeep,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: kMute,
                                  size: 18,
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
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: wide
          ? null
          : Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: kLine)),
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: _onTabSelected,
                destinations: [
                  for (final t in _tabs)
                    NavigationDestination(icon: Icon(t.$2), label: t.$1),
                ],
              ),
            ),
    );
  }
}

class _HeaderNavItem extends StatelessWidget {
  const _HeaderNavItem({
    required this.label,
    required this.assetPath,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String assetPath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? kXanhCoVit.withValues(alpha: 0.10)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? kXanhCoVit.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(assetPath, height: 18),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? kXanhCoVit : kTextDeep,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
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
        name,
        style: const TextStyle(fontSize: 18, color: kMute),
      ),
    ),
  );
}
