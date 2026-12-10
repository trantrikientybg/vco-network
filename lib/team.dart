//import 'package:flutter/material.dart';
//import 'team_page.dart';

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


const mockTeam = <TeamData>[
  TeamData(
  name: 'VITS - ĐHBKHN',
  university: 'Đại học Bách khoa Hà Nội',
  description:
  'Đội tình nguyện của trường SOICTs - Kết nối sức trẻ, lan tỏa yêu thương.',
  plannedActivities: [Plans(id: 'a1', signedDate: '10/6')],
  recommendedActivities: [
    Recommended(id: 'a2', vote: 10),
    Recommended(id: 'a3', vote: 5),
  ],
),
  TeamData(
    name: 'SVTN Sinh Phẩm',
    university: 'Đại học Bách khoa Hà Nội',
    description:
    'Đội tình nguyện của trường Hóa học và Sự sống.',
    plannedActivities: [Plans(id: 'a3', signedDate: '7/6')],
    recommendedActivities: [
      Recommended(id: 'a1', vote: 2),
      Recommended(id: 'a3', vote: 8),
    ],
  ),


];