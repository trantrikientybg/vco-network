import 'package:flutter/material.dart';
//import 'package:go_router/go_router.dart';

import 'main.dart' show kInk, kLine, kMute, kPale, kWide;
import 'activity.dart';
import 'explore_page.dart' show ActivityMeta, CoverImage;
import 'home_page.dart' show FooterBar;

// ---------- Activity Page ----------

class ActivityDetailPage extends StatefulWidget {
  const ActivityDetailPage({super.key, required this.id});
  final String id;
  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  bool _saved = false, _liked = false, _recommended = false;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final matches = mockActivities.where((a) => a.id == widget.id);
    if (matches.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text('Không tìm thấy hoạt động.')),
      );
    }
    final a = matches.first;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: kPale,
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 32 : 16,
              vertical: wide ? 40 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Quay lại'),
                    ),
                    const SizedBox(height: 8),
                    ActivityMeta(activity: a, big: true),
                    const SizedBox(height: 16),
                    Text(
                      a.description,
                      style: const TextStyle(fontSize: 14, height: 1.6, color: kInk),
                    ),
                    const SizedBox(height: 20),
                    CoverImage(
                      height: wide ? 280 : 200,
                      saved: _saved,
                      onSave: () => setState(() => _saved = !_saved),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: kLine),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ReactionButton(
                          key: const Key('like'),
                          label: 'Đã thích',
                          active: _liked,
                          offIcon: 'assets/Image/like.png',
                          onIcon: 'assets/Image/like_on.png',
                          onTap: () => setState(() => _liked = !_liked),
                        ),
                        const SizedBox(width: 20),
                        ReactionButton(
                          key: const Key('recommend'),
                          label: 'Đề xuất',
                          active: _recommended,
                          offIcon: 'assets/Image/bulb.png',
                          onIcon: 'assets/Image/bulb_on.png',
                          onTap: () => setState(() => _recommended = !_recommended),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {}, // TODO: mở link Google/Microsoft Form của tổ chức (url_launcher)
                        style: FilledButton.styleFrom(
                          backgroundColor: kInk,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Đăng ký tham gia'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const FooterBar(),
        ],
      ),
    );
  }
}

/// Nút icon + chữ, đổi icon khi bật/tắt (thumb outline <-> thumb xanh, bóng đèn trắng <-> vàng).
class ReactionButton extends StatelessWidget {
  const ReactionButton({
    super.key,
    required this.label,
    required this.active,
    required this.offIcon,
    required this.onIcon,
    required this.onTap,
  });
  final String label, offIcon, onIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(active ? onIcon : offIcon, height: 24),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: active ? kInk : kMute,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
}
