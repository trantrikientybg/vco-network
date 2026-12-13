import 'package:flutter/material.dart';

// Bảng màu chuẩn theo thiết kế giao diện Volunteer Connect:
const kKemAm = Color(0xFFFAF6EE); // Kem Ấm — nền chính ấm áp
const kBeCat = Color(0xFFF4ECE1); // Be Cát — nền phụ / thẻ nổi nhẹ
const kXanhCoVit = Color(0xFF1F6E66); // Xanh Cổ Vịt (Teal) — chủ đạo
const kCamSanHo = Color(0xFFEE6343); // Cam San Hô (Coral Orange) — điểm nhấn
const kVangNghe = Color(0xFFEEA73B); // Vàng Nghệ (Turmeric) — nổi bật / bình chọn
const kXanhNhe = Color(0xFF139F3F); // Xanh Nhẹ — hành động tích cực
const kCamDam = Color(0xFFD1621C); // Cam Đậm

// Bảng màu hệ thống dùng chung (giữ tương thích toàn ứng dụng):
const kInk = kXanhCoVit; // Màu chủ đạo
const kMint = kCamSanHo; // Coral accent
const kLime = kVangNghe; // Turmeric accent
const kPale = kBeCat; // Nền phụ ấm
const kLine = Color(0xFFE7DFD3); // Viền nhẹ tone be cát
const kMute = Color(0xFF5D6F67); // Chữ phụ dễ đọc trên nền kem/trắng
const kTextDeep = Color(0xFF16332D); // Chữ tiêu đề đậm tương phản cao
const kWide = 900.0; // Breakpoint giao diện web (>= 900px)
const kMaxContentWidth = 1120.0; // Độ rộng tối đa căn giữa cho layout cân đối

// Kiểu chữ hình học thân thiện tương đương Avenir (hỗ trợ đầy đủ dấu tiếng Việt).
const kFontFamily = 'PlusJakartaSans';
const kFontFallback = <String>[
  'Avenir Next',
  'Avenir',
  'Segoe UI',
  'sans-serif',
];

const kCardShadow = <BoxShadow>[
  BoxShadow(
    color: Color(0x0E16332D),
    blurRadius: 20,
    offset: Offset(0, 6),
  ),
];

const kSoftShadow = <BoxShadow>[
  BoxShadow(
    color: Color(0x0A16332D),
    blurRadius: 12,
    offset: Offset(0, 3),
  ),
];

/// Ảnh bìa minh họa theo lĩnh vực hoạt động (dùng khi bài đăng chưa có `imageUrl`).
String categoryCoverAsset(String category) {
  switch (category.trim().toLowerCase()) {
    case 'môi trường':
      return 'assets/Image/cover_environment.jpg';
    case 'giáo dục':
      return 'assets/Image/cover_education.jpg';
    case 'cộng đồng':
      return 'assets/Image/cover_community.jpg';
    case 'y tế':
    case 'sự kiện':
      return 'assets/Image/cover_health.jpg';
    case 'team':
      return 'assets/Image/team_banner.jpg';
    default:
      return 'assets/Image/hero_community.jpg';
  }
}

/// Tạo `ThemeData` thống nhất cho toàn bộ ứng dụng Volunteer Connect.
ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kXanhCoVit,
    primary: kXanhCoVit,
    secondary: kCamSanHo,
    tertiary: kVangNghe,
    surface: Colors.white,
  );

  const baseStyle = TextStyle(
    fontFamily: kFontFamily,
    fontFamilyFallback: kFontFallback,
    color: kTextDeep,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: kFontFamily,
    fontFamilyFallback: kFontFallback,
    scaffoldBackgroundColor: kKemAm,
    textTheme: TextTheme(
      displayLarge: baseStyle.copyWith(
        fontSize: 44,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.15,
      ),
      headlineMedium: baseStyle.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        height: 1.25,
      ),
      titleLarge: baseStyle.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: baseStyle.copyWith(fontSize: 15, height: 1.5),
      bodyMedium: baseStyle.copyWith(fontSize: 14, height: 1.45),
      bodySmall: baseStyle.copyWith(fontSize: 12, color: kMute, height: 1.4),
      labelLarge: baseStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kTextDeep,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kFontFamily,
        fontFamilyFallback: kFontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: kTextDeep,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kXanhCoVit,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: const TextStyle(
          fontFamily: kFontFamily,
          fontFamilyFallback: kFontFallback,
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kXanhCoVit,
        side: const BorderSide(color: kLine, width: 1.3),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: const TextStyle(
          fontFamily: kFontFamily,
          fontFamilyFallback: kFontFallback,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kXanhCoVit,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(
          fontFamily: kFontFamily,
          fontFamilyFallback: kFontFallback,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kXanhCoVit, width: 1.6),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kXanhCoVit.withValues(alpha: 0.13),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? kXanhCoVit : kMute,
          size: 22,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: kFontFamily,
          fontFamilyFallback: kFontFallback,
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? kXanhCoVit : kMute,
        );
      }),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: const Color(0x2416332D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: kLine, width: 1.2),
      ),
      textStyle: const TextStyle(
        fontFamily: kFontFamily,
        fontFamilyFallback: kFontFallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: kTextDeep,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kTextDeep,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
