import 'package:flutter/material.dart';
import 'main.dart' show kInk, kMint, kLine, kMute, kPale, kWide;
import 'activity.dart';
import 'my_team.dart';
import 'explore_page.dart' show CoverImage;

class TeamMember {
  const TeamMember({required this.name, required this.role, required this.initials});
  final String name, role, initials;
}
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
    required this.members,
    required this.plannedActivities,
    required this.recommendedActivities,
  });

  final String name, university, description;
  final List<TeamMember> members;
  final List<Plans> plannedActivities;
  final List<Recommended> recommendedActivities;
}

const mockTeam = TeamData(
  name: 'VITS - ĐHBKHN',
  university: 'Đại học Bách khoa Hà Nội',
  description: 'Đội tình nguyện của trường SOICTs - Kết nối sức trẻ, lan tỏa yêu thương.',
  members: [
    TeamMember(name: 'Minh Anh', role: 'Trưởng nhóm', initials: 'MA'),
    TeamMember(name: 'Hoàng Quân', role: 'Điều phối', initials: 'HQ'),
    TeamMember(name: 'Thảo Linh', role: 'Tình nguyện viên', initials: 'TL'),
    TeamMember(name: 'Gia Hân', role: 'Truyền thông', initials: 'GH'),
  ],
  plannedActivities: [
    Plans(id: 'a1', signedDate: '10/6')
  ],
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
                    Text(
                      team.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: kInk),
                    ),
                    const SizedBox(height: 4),
                    Text(team.university, style: const TextStyle(fontSize: 13, color: kMute)),
                    const SizedBox(height: 4),
                    Text(team.description, style: const TextStyle(fontSize: 12, color: kMute)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Thành viên (Members)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Thành viên', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kInk)),
                  TextButton(onPressed: () {}, child: const Text('Xem chi tiết >', style: TextStyle(color: kInk))),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 98,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: team.members.length,
                  itemBuilder: (context, index) {
                    final m = team.members[index];
                    return Padding(
                      padding: EdgeInsets.only(right: index < team.members.length - 1 ? 12 : 0),
                      child: MemberCard(initials: m.initials, name: m.name, role: m.role),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Hoạt động dự định (Planned Activities)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Hoạt động dự định', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kInk)),
                  TextButton(onPressed: () {}, child: const Text('Xem chi tiết >', style: TextStyle(color: kInk))),
                ],
              ),
              const SizedBox(height: 12),
              for (final a in team.plannedActivities.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TeamActivityCard(
                    activity: mockActivities.firstWhere((a2) => a2.id == a.id),
                    type: 1,
                    vote: 0,
                    signedDate: a.signedDate,
                  ),
                ),
              const SizedBox(height: 12),

              // Hoạt động đề xuất (Recommended Activities)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Hoạt động đề xuất', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kInk)),
                  TextButton(onPressed: () {}, child: const Text('Xem chi tiết >', style: TextStyle(color: kInk))),
                ],
              ),
              const SizedBox(height: 12),
              for (final a in team.recommendedActivities.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TeamActivityCard(type: 2,
                      activity: mockActivities.firstWhere((a2) => a2.id == a.id),
                      vote: a.vote,
                      signedDate: '')
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.initials, required this.name, required this.role});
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
            child: Text(initials, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk, fontSize: 12)),
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: kInk), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(role, style: const TextStyle(fontSize: 10, color: kMute), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
