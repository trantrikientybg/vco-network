import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart' show CoverImage;
import 'package:vco_network/screens/team/my_team.dart';
import 'package:vco_network/widgets/responsive_card_grid.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  Future<void> _openCreateTeam(BuildContext context) async {
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const _TeamFormPage()));
  }

  Future<void> _openEditTeam(BuildContext context, TeamData team) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _TeamFormPage(initial: team)),
    );
  }

  Future<void> _openSearchTeams(BuildContext context) async {
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const _TeamSearchPage()));
  }

  Future<void> _confirmLeaveTeam(BuildContext context, AppState state) async {
    final isLeader = state.isMyTeamLeader;
    final memberCount = state.myTeamMembers.length;
    final warningText = isLeader
        ? (memberCount <= 1
              ? 'Bạn là thành viên cuối cùng. Nếu rời đi, đội sẽ bị giải tán vĩnh viễn.'
              : 'Bạn là trưởng nhóm. Nếu rời đi, quyền trưởng nhóm sẽ tự động chuyển cho thành viên gia nhập sớm nhất và các phiếu bầu của bạn sẽ bị xóa.')
        : 'Bạn sẽ rời khỏi đội và các phiếu bầu đề xuất của bạn trong đội sẽ bị xóa.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rời khỏi đội?'),
        content: Text(warningText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const Key('confirm-leave-team'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB71C1C),
            ),
            child: Text(isLeader && memberCount <= 1 ? 'Giải tán đội' : 'Rời đội'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await state.leaveTeamAsync();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (isLeader && memberCount <= 1
                  ? 'Đã giải tán đội.'
                  : 'Bạn đã rời khỏi đội.'),
        ),
      ),
    );
  }

  Future<void> _confirmRemoveMember(
    BuildContext context,
    AppState state,
    TeamMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa thành viên?'),
        content: Text(
          '${member.name} sẽ bị xóa khỏi đội và các phiếu bầu của thành viên này cũng sẽ bị gỡ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB71C1C),
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await state.removeMemberFromMyTeamAsync(member.userId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Đã xóa ${member.name} khỏi đội.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final state = AppScope.of(context);

    // Trạng thái A1: Chưa đăng nhập
    if (!state.isLoggedIn) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: kLine),
                boxShadow: kCardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/Image/team_banner.jpg',
                      height: 165,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Lập đội đi tình nguyện cùng nhau',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: kTextDeep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tạo đội tình nguyện của riêng bạn hoặc tham gia đội cùng bạn bè để cùng bình chọn đề xuất và chốt lịch tham gia hoạt động.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: kMute, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    key: const Key('team-login'),
                    onPressed: () => Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const AuthPage()),
                    ),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Đăng nhập ngay'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 14,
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

    if (state.isLoadingTeam && state.myTeam == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final team = state.myTeam;

    // Trạng thái A2: Đã đăng nhập nhưng chưa có đội
    if (team == null) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 24 : 16,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Container(
              key: const Key('team-onboarding-card'),
              padding: EdgeInsets.all(wide ? 30 : 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: kLine),
                boxShadow: kCardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kBeCat,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.groups_2_outlined,
                      size: 32,
                      color: kXanhCoVit,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Bạn chưa tham gia đội tình nguyện nào',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: kTextDeep,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Chọn tạo đội mới hoặc tìm đội bằng tên, trường hoặc mã mời 6 ký tự.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: kMute, height: 1.45),
                  ),
                  const SizedBox(height: 24),
                  if (wide)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _OptionCard(
                              key: const Key('team-open-create'),
                              icon: Icons.group_add_outlined,
                              accentColor: kCamSanHo,
                              title: 'Tạo đội mới',
                              desc:
                                  'Lập đội tình nguyện mới, nhận mã mời 6 ký tự và trở thành trưởng nhóm.',
                              buttonLabel: 'Tạo đội ngay',
                              onTap: () => _openCreateTeam(context),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: _OptionCard(
                              key: const Key('team-open-search'),
                              icon: Icons.search_rounded,
                              accentColor: kXanhCoVit,
                              title: 'Tìm & Tham gia đội',
                              desc:
                                  'Tìm kiếm các đội đang hoạt động theo tên, trường học hoặc mã mời.',
                              buttonLabel: 'Tìm đội',
                              onTap: () => _openSearchTeams(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    _OptionCard(
                      key: const Key('team-open-create'),
                      icon: Icons.group_add_outlined,
                      accentColor: kCamSanHo,
                      title: 'Tạo đội mới',
                      desc:
                          'Lập đội tình nguyện mới, nhận mã mời 6 ký tự và trở thành trưởng nhóm.',
                      buttonLabel: 'Tạo đội ngay',
                      onTap: () => _openCreateTeam(context),
                    ),
                    const SizedBox(height: 14),
                    _OptionCard(
                      key: const Key('team-open-search'),
                      icon: Icons.search_rounded,
                      accentColor: kXanhCoVit,
                      title: 'Tìm & Tham gia đội',
                      desc:
                          'Tìm kiếm các đội đang hoạt động theo tên, trường học hoặc mã mời.',
                      buttonLabel: 'Tìm đội',
                      onTap: () => _openSearchTeams(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Trạng thái B: Đã có đội — nối 100% dữ liệu thật
    final members = state.myTeamMembers;
    final isLeader = state.isMyTeamLeader;
    final planned = state.plannedTeamActivities;
    final recommended = state.recommendedTeamActivities;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16, vertical: 22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1) Thẻ thông tin đội
              Container(
                padding: EdgeInsets.all(wide ? 22 : 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kLine),
                  color: Colors.white,
                  boxShadow: kCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoverImage(
                      height: 185,
                      category: 'team',
                      fallbackAsset: 'assets/Image/team_banner.jpg',
                      borderRadius: 16,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                team.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: kTextDeep,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              if (team.university.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.school_outlined,
                                      size: 15,
                                      color: kXanhCoVit,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        team.university,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: kMute,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (state.isSupabaseMode)
                          IconButton(
                            tooltip: 'Làm mới dữ liệu đội',
                            onPressed: state.isLoadingTeam
                                ? null
                                : state.refreshMyTeam,
                            icon: const Icon(Icons.refresh, color: kXanhCoVit),
                          ),
                      ],
                    ),
                    if (team.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        team.description,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: kMute,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (team.inviteCode.isNotEmpty)
                          ActionChip(
                            key: const Key('team-invite-code'),
                            avatar: const Icon(
                              Icons.copy_rounded,
                              size: 15,
                              color: kXanhCoVit,
                            ),
                            label: Text(
                              'Mã mời: ${team.inviteCode}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: kXanhCoVit,
                                fontSize: 12.5,
                              ),
                            ),
                            backgroundColor: kBeCat,
                            side: const BorderSide(color: kLine),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: team.inviteCode),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Đã sao chép mã mời ${team.inviteCode}.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        if (isLeader)
                          OutlinedButton.icon(
                            key: const Key('team-edit'),
                            onPressed: () => _openEditTeam(context, team),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Sửa thông tin đội'),
                          ),
                        OutlinedButton.icon(
                          key: const Key('team-leave'),
                          onPressed: () => _confirmLeaveTeam(context, state),
                          icon: const Icon(
                            Icons.exit_to_app,
                            size: 16,
                            color: Color(0xFFB71C1C),
                          ),
                          label: const Text(
                            'Rời đội',
                            style: TextStyle(color: Color(0xFFB71C1C)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFFCDD2)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // 2) Thành viên
              _SectionHeading(
                title: 'Thành viên',
                trailing: '${members.length} người',
              ),
              const SizedBox(height: 12),
              if (members.isEmpty)
                const Text(
                  'Chưa có thành viên nào.',
                  style: TextStyle(color: kMute),
                )
              else
                SizedBox(
                  height: 132,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final m = members[index];
                      final canRemove =
                          isLeader &&
                          !m.isLeader &&
                          m.userId != state.currentUser?.id;
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index < members.length - 1 ? 12 : 0,
                        ),
                        child: MemberCard(
                          member: m,
                          canRemove: canRemove,
                          onRemove: canRemove
                              ? () => _confirmRemoveMember(context, state, m)
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 28),

              // 3) Hoạt động dự định
              _SectionHeading(
                title: 'Hoạt động dự định',
                trailing: '${planned.length} hoạt động',
              ),
              const SizedBox(height: 12),
              if (planned.isEmpty)
                const _EmptySectionBox(
                  icon: Icons.event_note_outlined,
                  message:
                      'Chưa có hoạt động dự định. Đề xuất đạt trên 1/2 thành viên hoặc được trưởng nhóm chọn sẽ hiện tại đây.',
                )
              else
                ResponsiveCardGrid(
                  maxColumnsWide: 2,
                  mediumBreakpoint: 680,
                  wideBreakpoint: 720,
                  children: [
                    for (final entry in planned)
                      TeamActivityCard(
                        activity: entry.activity,
                        isPlanned: true,
                        isLeaderPicked: entry.isLeaderPicked,
                        voteCount: entry.voteCount,
                        memberCount: entry.memberCount,
                        signedDate: entry.plan?.formattedSignedDate ?? '',
                        isLeader: isLeader,
                        onNavigateTab: onNavigateTab,
                        onRemovePlan: entry.isLeaderPicked && isLeader
                            ? () async {
                                final err = await state.removeTeamPlanAsync(
                                  entry.activity.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ?? 'Đã gỡ hoạt động khỏi dự định.',
                                    ),
                                  ),
                                );
                              }
                            : null,
                      ),
                  ],
                ),
              const SizedBox(height: 26),

              // 4) Hoạt động đề xuất
              _SectionHeading(
                title: 'Hoạt động đề xuất',
                trailing: '${recommended.length} hoạt động',
              ),
              const SizedBox(height: 12),
              if (recommended.isEmpty)
                const _EmptySectionBox(
                  icon: Icons.lightbulb_outline,
                  message:
                      'Bấm biểu tượng bóng đèn ở màn Khám phá hoặc Chi tiết để đề xuất hoạt động cho đội.',
                )
              else
                ResponsiveCardGrid(
                  maxColumnsWide: 2,
                  mediumBreakpoint: 680,
                  wideBreakpoint: 720,
                  children: [
                    for (final entry in recommended)
                      TeamActivityCard(
                        activity: entry.activity,
                        isPlanned: false,
                        voteCount: entry.voteCount,
                        memberCount: entry.memberCount,
                        isLeader: isLeader,
                        onNavigateTab: onNavigateTab,
                        onAddPlan: isLeader
                            ? () async {
                                final err = await state.addTeamPlanAsync(
                                  entry.activity.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ??
                                          'Đã chốt "${entry.activity.title}" vào mục Dự định.',
                                    ),
                                  ),
                                );
                              }
                            : null,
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: kTextDeep,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kLine),
          ),
          child: Text(
            trailing,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: kMute,
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.desc,
    required this.buttonLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final String title, desc, buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: kKemAm,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: kLine),
    ),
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
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 26, color: accentColor),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: kTextDeep,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              style: const TextStyle(fontSize: 13, color: kMute, height: 1.45),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(backgroundColor: accentColor),
          child: Text(buttonLabel),
        ),
      ],
    ),
  );
}

class _EmptySectionBox extends StatelessWidget {
  const _EmptySectionBox({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: kLine),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: kBeCat,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: kXanhCoVit),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 13, color: kMute, height: 1.45),
          ),
        ),
      ],
    ),
  );
}

class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.member,
    this.canRemove = false,
    this.onRemove,
  });

  final TeamMember member;
  final bool canRemove;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 158,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: member.isLeader
                  ? kXanhCoVit.withValues(alpha: 0.45)
                  : kLine,
              width: member.isLeader ? 1.4 : 1,
            ),
            color: Colors.white,
            boxShadow: kSoftShadow,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: member.isLeader ? kXanhCoVit : kBeCat,
                child: Text(
                  member.initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: member.isLeader ? Colors.white : kXanhCoVit,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                member.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: kTextDeep,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: member.isLeader ? kXanhCoVit : kKemAm,
                  borderRadius: BorderRadius.circular(14),
                  border: member.isLeader ? null : Border.all(color: kLine),
                ),
                child: Text(
                  member.displayRole,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: member.isLeader ? Colors.white : kMute,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (canRemove && onRemove != null)
          Positioned(
            right: 4,
            top: 4,
            child: IconButton(
              key: Key('remove-member-${member.userId}'),
              tooltip: 'Xóa thành viên',
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
              iconSize: 16,
              onPressed: onRemove,
              icon: const Icon(Icons.close, color: Color(0xFFB71C1C)),
            ),
          ),
      ],
    );
  }
}

// ---------------- Form Tạo / Sửa Đội -----------------

class _TeamFormPage extends StatefulWidget {
  const _TeamFormPage({this.initial});

  final TeamData? initial;

  @override
  State<_TeamFormPage> createState() => _TeamFormPageState();
}

class _TeamFormPageState extends State<_TeamFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _university;
  late final TextEditingController _description;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _university = TextEditingController(text: widget.initial?.university ?? '');
    _description = TextEditingController(
      text: widget.initial?.description ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _university.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final state = AppScope.of(context);
    final error = widget.initial == null
        ? await state.createTeamAsync(
            name: _name.text,
            university: _university.text,
            description: _description.text,
          )
        : await state.updateTeamAsync(
            name: _name.text,
            university: _university.text,
            description: _description.text,
          );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.initial == null
              ? 'Đã tạo đội thành công!'
              : 'Đã cập nhật thông tin đội.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    final wide = MediaQuery.sizeOf(context).width >= kWide;

    return Scaffold(
      backgroundColor: kKemAm,
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa thông tin đội' : 'Tạo đội tình nguyện mới'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: kLine),
                boxShadow: kCardShadow,
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('team-form-name'),
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Tên đội *',
                        prefixIcon: Icon(Icons.groups_outlined),
                        errorMaxLines: 2,
                        errorStyle: TextStyle(
                          color: Color(0xFFB71C1C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      validator: (v) {
                        if ((v ?? '').trim().length < 2) {
                          return 'Vui lòng nhập tên đội (ít nhất 2 ký tự).';
                        }
                        return ContentFilter.validate(v, fieldLabel: 'Tên đội');
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('team-form-university'),
                      controller: _university,
                      decoration: const InputDecoration(
                        labelText: 'Trường đại học / Đơn vị (tùy chọn)',
                        prefixIcon: Icon(Icons.school_outlined),
                        errorMaxLines: 2,
                        errorStyle: TextStyle(
                          color: Color(0xFFB71C1C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      validator: (v) => ContentFilter.validate(
                        v,
                        fieldLabel: 'Trường đại học / Đơn vị',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('team-form-description'),
                      controller: _description,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả / Mục tiêu đội (tùy chọn)',
                        alignLabelWithHint: true,
                        errorMaxLines: 2,
                        errorStyle: TextStyle(
                          color: Color(0xFFB71C1C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      validator: (v) =>
                          ContentFilter.validate(v, fieldLabel: 'Mô tả đội'),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pop(false),
                          child: const Text('Hủy'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          key: const Key('team-form-submit'),
                          onPressed: _submitting ? null : _submit,
                          icon: _submitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check, size: 18),
                          label: Text(isEdit ? 'Lưu thay đổi' : 'Tạo đội'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Màn Tìm & Tham gia Đội -----------------

class _TeamSearchPage extends StatefulWidget {
  const _TeamSearchPage();

  @override
  State<_TeamSearchPage> createState() => _TeamSearchPageState();
}

class _TeamSearchPageState extends State<_TeamSearchPage> {
  final _search = TextEditingController();
  List<TeamData> _teams = const [];
  bool _loading = true;
  bool _joining = false;
  String? _error;
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      _loadTeams();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadTeams() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await AppScope.of(
        context,
      ).searchTeamsAsync(query: _search.text);
      if (!mounted) return;
      setState(() {
        _teams = list;
        _loading = false;
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == '42501'
            ? 'Chưa được cấp quyền đọc bảng đội trên Supabase (${e.message}). Hãy kiểm tra GRANT/RLS.'
            : 'Lỗi tải danh sách đội (${e.code ?? 'DB'}): ${e.message}';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Không thể tải danh sách đội. Vui lòng thử lại.';
        _loading = false;
      });
    }
  }

  Future<void> _confirmJoin(TeamData team) async {
    if (_joining) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tham gia đội?'),
        content: Text('Bạn muốn tham gia đội "${team.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const Key('confirm-join-team'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Tham gia'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _joining = true);
    final error = await AppScope.of(context).joinTeamAsync(team.id);
    if (!mounted) return;
    setState(() => _joining = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Chào mừng bạn gia nhập "${team.name}"!')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;

    return Scaffold(
      backgroundColor: kKemAm,
      appBar: AppBar(title: const Text('Tìm & Tham gia đội')),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              children: [
                TextField(
                  key: const Key('team-search-input'),
                  controller: _search,
                  onSubmitted: (_) => _loadTeams(),
                  onChanged: (_) => _loadTeams(),
                  decoration: InputDecoration(
                    hintText:
                        'Tìm theo tên đội, trường học hoặc mã mời 6 ký tự...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _search.clear();
                              _loadTeams();
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, style: const TextStyle(color: kMute)),
                              const SizedBox(height: 10),
                              FilledButton(
                                onPressed: _loadTeams,
                                child: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        )
                      : _teams.isEmpty
                      ? const Center(
                          child: Text(
                            'Không tìm thấy đội phù hợp.',
                            style: TextStyle(color: kMute),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _teams.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final t = _teams[index];
                            return Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: kLine),
                                boxShadow: kSoftShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t.name,
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                                color: kTextDeep,
                                              ),
                                            ),
                                            if (t.university.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Text(
                                                t.university,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: kMute,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kBeCat,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Text(
                                          'Mã: ${t.inviteCode}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: kXanhCoVit,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (t.description.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      t.description,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: kMute,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.people_outline_rounded,
                                        size: 16,
                                        color: kMute,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${t.memberCount} thành viên',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: kMute,
                                        ),
                                      ),
                                      const Spacer(),
                                      FilledButton(
                                        key: Key('join-team-${t.id}'),
                                        onPressed: _joining
                                            ? null
                                            : () => _confirmJoin(t),
                                        child: const Text('Tham gia đội'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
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
