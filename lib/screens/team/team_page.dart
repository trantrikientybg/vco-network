import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'package:vco_network/core/state/app_state.dart';
import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/core/utils/content_filter.dart';
import 'package:vco_network/screens/auth/auth_page.dart';
import 'package:vco_network/screens/home/explore_page.dart' show CoverImage;
import 'package:vco_network/screens/team/my_team.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  Future<void> _openCreateTeam(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const _TeamFormPage()),
    );
  }

  Future<void> _openEditTeam(BuildContext context, TeamData team) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _TeamFormPage(initial: team)),
    );
  }

  Future<void> _openSearchTeams(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const _TeamSearchPage()),
    );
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
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: kPale,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: kPale,
                    child: Icon(Icons.groups_outlined, size: 34, color: kInk),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Lập đội đi tình nguyện cùng nhau',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tạo đội tình nguyện của riêng bạn hoặc tham gia đội cùng bạn bè để cùng bình chọn đề xuất và chốt lịch tham gia hoạt động.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMute, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('team-login'),
                    onPressed: () => Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const AuthPage()),
                    ),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Đăng nhập ngay'),
                    style: FilledButton.styleFrom(
                      backgroundColor: kInk,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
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
            horizontal: wide ? 32 : 16,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Container(
              key: const Key('team-onboarding-card'),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: kPale,
                        child: Icon(
                          Icons.groups_2_outlined,
                          size: 28,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bạn chưa tham gia đội tình nguyện nào',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: kInk,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Chọn tạo đội mới hoặc tìm đội bằng tên, trường hoặc mã mời 6 ký tự.',
                              style: TextStyle(
                                fontSize: 12,
                                color: kMute,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (wide)
                    Row(
                      children: [
                        Expanded(
                          child: _OptionCard(
                            key: const Key('team-open-create'),
                            icon: Icons.group_add_outlined,
                            color: kMint,
                            title: 'Tạo đội mới',
                            desc:
                                'Lập đội tình nguyện mới, nhận mã mời 6 ký tự và trở thành trưởng nhóm.',
                            buttonLabel: 'Tạo đội ngay',
                            onTap: () => _openCreateTeam(context),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _OptionCard(
                            key: const Key('team-open-search'),
                            icon: Icons.search,
                            color: kPale,
                            title: 'Tìm & Tham gia đội',
                            desc:
                                'Tìm kiếm các đội đang hoạt động theo tên, trường học hoặc mã mời.',
                            buttonLabel: 'Tìm đội',
                            onTap: () => _openSearchTeams(context),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _OptionCard(
                      key: const Key('team-open-create'),
                      icon: Icons.group_add_outlined,
                      color: kMint,
                      title: 'Tạo đội mới',
                      desc:
                          'Lập đội tình nguyện mới, nhận mã mời 6 ký tự và trở thành trưởng nhóm.',
                      buttonLabel: 'Tạo đội ngay',
                      onTap: () => _openCreateTeam(context),
                    ),
                    const SizedBox(height: 14),
                    _OptionCard(
                      key: const Key('team-open-search'),
                      icon: Icons.search,
                      color: kPale,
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
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1) Thẻ thông tin đội
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kLine),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoverImage(height: 160),
                    const SizedBox(height: 16),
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
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: kInk,
                                ),
                              ),
                              if (team.university.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  team.university,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: kMute,
                                  ),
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
                            icon: const Icon(Icons.refresh, color: kInk),
                          ),
                      ],
                    ),
                    if (team.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        team.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: kMute,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (team.inviteCode.isNotEmpty)
                          ActionChip(
                            key: const Key('team-invite-code'),
                            avatar: const Icon(
                              Icons.copy,
                              size: 15,
                              color: kInk,
                            ),
                            label: Text(
                              'Mã mời: ${team.inviteCode}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: kInk,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: kPale,
                            side: const BorderSide(color: kLine),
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
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kInk,
                            ),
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
              const SizedBox(height: 24),

              // 2) Thành viên
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Thành viên',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                  Text(
                    '${members.length} người',
                    style: const TextStyle(fontSize: 12, color: kMute),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (members.isEmpty)
                const Text(
                  'Chưa có thành viên nào.',
                  style: TextStyle(color: kMute),
                )
              else
                SizedBox(
                  height: 118,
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
              const SizedBox(height: 24),

              // 3) Hoạt động dự định
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hoạt động dự định',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                  Text(
                    '${planned.length} hoạt động',
                    style: const TextStyle(fontSize: 12, color: kMute),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (planned.isEmpty)
                const _EmptySectionBox(
                  icon: Icons.event_note_outlined,
                  message:
                      'Chưa có hoạt động dự định. Đề xuất đạt trên 1/2 thành viên hoặc được trưởng nhóm chọn sẽ hiện tại đây.',
                )
              else
                for (final entry in planned)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TeamActivityCard(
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
                  ),
              const SizedBox(height: 16),

              // 4) Hoạt động đề xuất
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hoạt động đề xuất',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                  Text(
                    '${recommended.length} hoạt động',
                    style: const TextStyle(fontSize: 12, color: kMute),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recommended.isEmpty)
                const _EmptySectionBox(
                  icon: Icons.lightbulb_outline,
                  message:
                      'Bấm biểu tượng bóng đèn ở màn Khám phá hoặc Chi tiết để đề xuất hoạt động cho đội.',
                )
              else
                for (final entry in recommended)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TeamActivityCard(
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
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
    required this.buttonLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title, desc, buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: kLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: kInk),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kInk,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          desc,
          style: const TextStyle(fontSize: 12, color: kInk, height: 1.4),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(backgroundColor: kInk),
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
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: kPale.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: kLine),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: kMute),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 12, color: kMute, height: 1.5),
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
          width: 146,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: member.isLeader ? kInk : kLine),
            color: kPale,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: member.isLeader ? kInk : kMint,
                child: Text(
                  member.initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: member.isLeader ? Colors.white : kInk,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                member.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: kInk,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: member.isLeader ? kInk : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  member.displayRole,
                  style: TextStyle(
                    fontSize: 10,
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
            right: 2,
            top: 2,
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        title: Text(isEdit ? 'Sửa thông tin đội' : 'Tạo đội tình nguyện mới'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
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
                      border: OutlineInputBorder(),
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
                      border: OutlineInputBorder(),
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
                      border: OutlineInputBorder(),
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
                        style: FilledButton.styleFrom(backgroundColor: kInk),
                      ),
                    ],
                  ),
                ],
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
            style: FilledButton.styleFrom(backgroundColor: kInk),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        title: const Text('Tìm & Tham gia đội'),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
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
                    hintText: 'Tìm theo tên đội, trường học hoặc mã mời 6 ký tự...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _search.clear();
                              _loadTeams();
                            },
                            icon: const Icon(Icons.close),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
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
                                style: FilledButton.styleFrom(
                                  backgroundColor: kInk,
                                ),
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
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: kLine),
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
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: kInk,
                                              ),
                                            ),
                                            if (t.university.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                t.university,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: kMute,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kPale,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Mã: ${t.inviteCode}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: kInk,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (t.description.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      t.description,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: kMute,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.people_outline,
                                        size: 16,
                                        color: kMute,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${t.memberCount} thành viên',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: kMute,
                                        ),
                                      ),
                                      const Spacer(),
                                      FilledButton(
                                        key: Key('join-team-${t.id}'),
                                        onPressed: _joining
                                            ? null
                                            : () => _confirmJoin(t),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: kInk,
                                        ),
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
