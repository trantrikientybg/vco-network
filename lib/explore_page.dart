import 'package:flutter/material.dart';
//import 'package:go_router/go_router.dart';

import 'main.dart' show kInk, kLine, kMute, kPale, kWide;
import 'activity.dart';
import 'activity_detail_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.onNavigateTab});
  final ValueChanged<int>? onNavigateTab;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _category = 'Tất cả';
  final _saved = <String>{};

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= kWide;
    final items = filterActivities(mockActivities, category: _category);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bắt đầu từ một điều nhỏ nhất',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: kInk)),
            const SizedBox(height: 4),
            const Text('Những hoạt động đang mở đăng ký có thể dành cho bạn.',
                style: TextStyle(fontSize: 12, color: kMute)),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,                children: [
                for (final c in kCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('chip-$c'),
                      label: Text(c),
                      selected: c == _category,
                      selectedColor: kInk,
                      labelStyle: TextStyle(color: c == _category ? Colors.white : kInk),
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Chưa có hoạt động phù hợp.', style: TextStyle(color: kMute))),
              )
            else
              Wrap(spacing: 16, runSpacing: 16, children: [
                for (final a in items)
                  SizedBox(
                    width: wide ? 340 : double.infinity,
                    child: ActivityCard(
                      activity: a,
                      saved: _saved.contains(a.id),
                      onSave: () => setState(() => _saved.contains(a.id) ? _saved.remove(a.id) : _saved.add(a.id)),
                    ),
                  ),
              ]),
          ]),
        ),
      ),
    );
  }
}

/// Ảnh bìa: tạm dùng gradient. Có ảnh thật thì thêm field imageUrl trong Activity rồi dùng Image.network.
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, this.height = 150, this.saved = false, this.onSave});
  final double height;
  final bool saved;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => Stack(children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors: [Color(0xFF2F8F6B), Color(0xFF8FE22E)]),
          ),
        ),
        if (onSave != null)
          Positioned(
            right: 10,
            top: 10,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: IconButton(
                key: const Key('bookmark'),
                tooltip: 'Lưu hoạt động',
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, color: kInk),
                onPressed: onSave,
              ),
            ),
          ),
      ]);
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.activity, required this.saved, required this.onSave});
  final Activity activity;
  final bool saved;
  final VoidCallback onSave;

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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CoverImage(saved: saved, onSave: onSave),
        const SizedBox(height: 10),
        ActivityMeta(activity: a),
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
          icon: const Text('Xem chi tiết', style: TextStyle(color: kInk, fontWeight: FontWeight.w600)),
          label: const Icon(Icons.arrow_forward, size: 16, color: kInk),
        ),
      ]),
    );
  }
}

/// Tag + số chỗ + tên + tổ chức + địa điểm/thời gian. Dùng chung cho thẻ và trang chi tiết.
class ActivityMeta extends StatelessWidget {
  const ActivityMeta({super.key, required this.activity, this.big = false});
  final Activity activity;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: kPale, borderRadius: BorderRadius.circular(6)),
          child: Text(a.category, style: const TextStyle(fontSize: 11, color: kInk)),
        ),
        Text('Cần ${a.slots} người', style: const TextStyle(fontSize: 11, color: Color(0xFF2C7A58))),
      ]),
      const SizedBox(height: 10),
      Text(a.title, style: TextStyle(fontSize: big ? 22 : 16, fontWeight: FontWeight.w700, color: kInk)),
      const SizedBox(height: 4),
      Row(children: [
        Text(a.org, style: const TextStyle(fontSize: 12, color: kMute)),
        if (a.verified) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, size: 14, color: Color(0xFF2C7A58))),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Image.asset('assets/Image/pin.png', height: 14),
        const SizedBox(width: 4),
        Text(a.city, style: const TextStyle(fontSize: 11, color: kMute)),
        const SizedBox(width: 12),
        Image.asset('assets/Image/time.png', height: 14),
        const SizedBox(width: 4),
        Text(a.dateText, style: const TextStyle(fontSize: 11, color: kMute)),
      ]),
    ]);
  }
}
