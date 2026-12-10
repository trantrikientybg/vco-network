import 'package:flutter/material.dart';

import 'admin_page.dart';
import 'app_state.dart';
import 'explore_page.dart' show CoverImage;
import 'my_team.dart';
import 'theme.dart';

class Plans {
  const Plans({required this.id, required this.signedDate});
  final String id, signedDate;
}

class Recommended {
  const Recommended({required this.id, required this.vote});
  final String id;
  final int vote;
}

class TeamData {
  const TeamData({
    required this.name,
    required this.university,
    required this.description,
    required this.plannedActivities,
    required this.recommendedActivities,
  });

  final String name, university, description;
  final List<Plans> plannedActivities;
  final List<Recommended> recommendedActivities;
}

const mockTeam = TeamData(
  name: 'VITS - ĐHBKHN',
  university: 'Đại học Bách khoa Hà Nội',
  description:
      'Đội tình nguyện của trường SOICTs - Kết nối sức trẻ, lan tỏa yêu thương.',
  plannedActivities: [Plans(id: 'a1', signedDate: '10/6')],
  recommendedActivities: [
    Recommended(id: 'a2', vote: 10),
    Recommended(id: 'a3', vote: 5),
  ],
);

class TeamPage extends StatelessWidget {
  const TeamPage({super.key, this.onNavigateTab});
  final ValueChanged<int>? onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final team = mockTeam;
    final state = AppScope.of(context);
    final members = state.teamMembers;
    final planned = [
      for (final plan in team.plannedActivities)
        if (state.activityById(plan.id) != null)
          (plan: plan, activity: state.activityById(plan.id)!),
    ];
    final recommended = [
      for (final item in team.recommendedActivities)
        if (state.activityById(item.id) != null)
          (item: item, activity: state.activityById(item.id)!),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    const CoverImage(height: 180),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            team.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: kInk,
                            ),
                          ),
                        ),
                        if (state.isAdmin)
                          OutlinedButton.icon(
                            key: const Key('team-manage'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AdminPage(initialTab: 5),
                              ),
                            ),
                            icon: const Icon(
                              Icons.admin_panel_settings_outlined,
                              size: 16,
                            ),
                            label: const Text('Quản lý đội'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      team.university,
                      style: const TextStyle(fontSize: 13, color: kMute),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      team.description,
                      style: const TextStyle(fontSize: 12, color: kMute),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Thành viên (Members)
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
                  height: 98,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final m = members[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index < members.length - 1 ? 12 : 0,
                        ),
                        child: MemberCard(
                          initials: m.initials,
                          name: m.name,
                          role: m.role,
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),

              // Hoạt động dự định (Planned Activities)
              const Text(
                'Hoạt động dự định',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in planned.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TeamActivityCard(
                    activity: entry.activity,
                    type: 1,
                    vote: 0,
                    signedDate: entry.plan.signedDate,
                  ),
                ),
              const SizedBox(height: 12),

              // Hoạt động đề xuất (Recommended Activities)
              const Text(
                'Hoạt động đề xuất',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in recommended.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TeamActivityCard(
                    type: 2,
                    activity: entry.activity,
                    vote: entry.item.vote,
                    signedDate: '',
                  ),
                ),
              const SizedBox(height: 12),
              if (state.isLoggedIn)
                Text(
                  'Bình chọn hoạt động đề xuất ở trang chi tiết để đội chọn kế hoạch tiếp theo.',
                  style: TextStyle(
                    fontSize: 11,
                    color: kMute.withValues(alpha: 0.9),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.initials,
    required this.name,
    required this.role,
  });
  final String initials, name, role;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
        color: kPale,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: kMint,
            child: Text(
              initials,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: kInk,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: kInk,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            role,
            style: const TextStyle(fontSize: 10, color: kMute),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
