import 'package:flutter/material.dart';

import 'package:vco_network/core/theme/theme.dart';

/// Bộ chọn địa điểm dùng pop-up đồng bộ style ấm áp (Kem Ấm / Be Cát / Xanh Cổ Vịt).
class LocationPickerButton extends StatelessWidget {
  const LocationPickerButton({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelBuilder,
    this.compact = false,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String Function(String value)? labelBuilder;
  final bool compact;

  String _labelOf(String raw) => labelBuilder?.call(raw) ?? raw;

  bool _isAllOption(String raw) {
    final lower = raw.trim().toLowerCase();
    return lower == 'tất cả' || lower == 'tất cả địa điểm';
  }

  @override
  Widget build(BuildContext context) {
    final currentLabel = _labelOf(value);

    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: kXanhCoVit.withValues(alpha: 0.08),
        hoverColor: kBeCat.withValues(alpha: 0.75),
        highlightColor: kBeCat.withValues(alpha: 0.6),
      ),
      child: PopupMenuButton<String>(
        tooltip: 'Chọn địa điểm',
        initialValue: value,
        onSelected: onChanged,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: const Color(0x2416332D),
        menuPadding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(minWidth: 210, maxWidth: 280),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: kLine, width: 1.2),
        ),
        itemBuilder: (context) => [
          for (final item in options)
            PopupMenuItem<String>(
              value: item,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: _LocationOptionTile(
                label: _labelOf(item),
                selected: item == value,
                isAll: _isAllOption(item),
              ),
            ),
        ],
        child: compact
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: kKemAm,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isAllOption(value) ? kLine : kXanhCoVit,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isAllOption(value)
                          ? Icons.location_on_outlined
                          : Icons.location_on_rounded,
                      size: 15,
                      color: kXanhCoVit,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentLabel,
                      style: TextStyle(
                        fontFamily: kFontFamily,
                        fontFamilyFallback: kFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _isAllOption(value) ? kTextDeep : kXanhCoVit,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: _isAllOption(value) ? kMute : kXanhCoVit,
                    ),
                  ],
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: kXanhCoVit,
                      size: 19,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentLabel,
                      style: const TextStyle(
                        fontFamily: kFontFamily,
                        fontFamilyFallback: kFontFallback,
                        fontSize: 13.5,
                        color: kTextDeep,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: kMute,
                      size: 20,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _LocationOptionTile extends StatelessWidget {
  const _LocationOptionTile({
    required this.label,
    required this.selected,
    required this.isAll,
  });

  final String label;
  final bool selected;
  final bool isAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? kXanhCoVit.withValues(alpha: 0.11) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isAll
                ? Icons.public_rounded
                : selected
                ? Icons.location_on_rounded
                : Icons.location_on_outlined,
            size: 17,
            color: selected ? kXanhCoVit : kMute,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: kFontFamily,
                fontFamilyFallback: kFontFallback,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? kXanhCoVit : kTextDeep,
              ),
            ),
          ),
          if (selected) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.check_rounded,
              size: 17,
              color: kXanhCoVit,
            ),
          ],
        ],
      ),
    );
  }
}
