import 'package:flutter/material.dart';

import 'package:vco_network/core/theme/theme.dart';
import 'package:vco_network/models/activity.dart';
import 'package:vco_network/screens/activity/activity_detail_page.dart';

// ---------------- Activity Cards -----------------

class TeamActivityCard extends StatelessWidget {
  const TeamActivityCard({
    super.key,
    required this.type,
    required this.activity,
    required this.vote,
    required this.signedDate,
  });
  final int type, vote;
  final String signedDate;
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          TeamActivityMeta(
            activity: a,
            v: vote,
            type: type,
            signedDate: signedDate,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            key: Key('detail-${a.id}'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    body: SafeArea(child: ActivityDetailPage(id: a.id)),
                  ),
                ),
              );
            },
            icon: const Text(
              'Xem chi tiết',
              style: TextStyle(color: kInk, fontWeight: FontWeight.w600),
            ),
            label: const Icon(Icons.arrow_forward, size: 16, color: kInk),
          ),
        ],
      ),
    );
  }
}

class TeamActivityMeta extends StatelessWidget {
  const TeamActivityMeta({
    super.key,
    required this.activity,
    required this.v,
    required this.type,
    this.signedDate = '',
  });
  final Activity activity;
  final int v;
  final int type;
  final String signedDate;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: kPale,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                a.category,
                style: const TextStyle(fontSize: 11, color: kInk),
              ),
            ),
            if (type == 2)
              Text(
                'Số đề xuất : $v votes',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: Color(0xFF2C7A58),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          a.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kInk,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(a.org, style: const TextStyle(fontSize: 12, color: kMute)),
            if (a.verified)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.verified, size: 14, color: Color(0xFF2C7A58)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Image.asset('assets/Image/pin.png', height: 14),
            const SizedBox(width: 4),
            Text(a.city, style: const TextStyle(fontSize: 11, color: kMute)),
            const SizedBox(width: 12),
            Image.asset('assets/Image/time.png', height: 14),
            const SizedBox(width: 4),
            Text(
              a.dateText,
              style: const TextStyle(fontSize: 11, color: kMute),
            ),
            const SizedBox(width: 12),
            if (type == 1) Image.asset('assets/Image/time.png', height: 14),
            const SizedBox(width: 4),
            if (type == 1)
              Text(
                "Ngày đăng ký : $signedDate",
                style: const TextStyle(fontSize: 11, color: kMute),
              ),
          ],
        ),
      ],
    );
  }
}
