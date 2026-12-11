/// Bộ lọc kiểm duyệt ngôn từ thuần phong mỹ tục cho mọi trường nhập liệu của người dùng.
///
/// Thiết kế cẩn thận để:
/// - Chặn từ tục tĩu, chửi thề, xúc phạm, nội dung phản cảm (tiếng Việt có dấu,
///   không dấu, biến thể lách luật bằng dấu chấm/ký tự đặc biệt/số).
/// - KHÔNG gây nhận nhầm (false positive) với các từ tiếng Việt phổ thông như
///   "các", "lớn", "buổi", "cho", "đi", "đủ", "phố".
class ContentFilter {
  const ContentFilter._();

  static const String errorMessage =
      '* Nội dung chứa từ ngữ không phù hợp thuần phong mỹ tục. Vui lòng thay đổi bằng từ ngữ lịch sự hơn.';

  /// Các từ tiếng Việt có dấu bắt buộc khớp nguyên từ (tránh nhầm với "các", "lớn", "buổi", "cho", "đi", "đủ"...).
  static const List<String> _accentedExactWords = [
    'cặc',
    'lồn',
    'buồi',
    'dái',
    'địt',
    'đụ',
    'đéo',
    'đĩ',
    'đỉ',
    'phò',
    'cứt',
    'đm',
    'đmm',
    'đkm',
    'đcm',
    'chịch',
    'nứng',
    'lứng',
    'đếch',
    'đệch',
  ];

  /// Các cụm từ nhiều chữ hoặc từ không dấu/tiếng Anh không trùng với từ tiếng Việt sạch.
  static const List<String> _unaccentedTerms = [
    // Cụm từ tục tĩu / xúc phạm tiếng Việt (không dấu)
    'cho rach',
    'cho de',
    'cho chet',
    'oc cho',
    'thang cho',
    'con cho',
    'do cho',
    'mat cho',
    'suc vat',
    'suc sinh',
    'khon nan',
    'mat day',
    'vo hoc',
    'con di',
    'di diem',
    'lam di',
    'du ma',
    'du me',
    'dit me',
    'dit cu',
    'dit con',
    'dit bo',
    'con cac',
    'cai cac',
    'cu cac',
    'mat cac',
    'dau cac',
    'cai lon',
    'con lon',
    'mat lon',
    'lon me',
    'dau buoi',
    'con buoi',
    'cai buoi',
    'vai lon',
    'vai cac',
    'vai dai',
    'deo me',
    'cam mom',
    'ngam mom',
    'cut di',
    'cut xeo',
    'ngu hoc',
    'khieu dam',
    'thu dam',
    'dam duc',
    'gai goi',
    'ban dam',
    'ma tuy',
    'ca do',
    'co bac',
    'khung bo',
    // Từ viết tắt chửi thề & tiếng Anh
    'vcl',
    'vkl',
    'vlol',
    'dmm',
    'dkm',
    'dcm',
    'clmm',
    'clgt',
    'cmm',
    'dm',
    'vl',
    'cc',
    'ml',
    'kys',
    'wtf',
    'stfu',
    'fuck',
    'fucking',
    'fucker',
    'motherfucker',
    'shit',
    'bullshit',
    'bitch',
    'bastard',
    'asshole',
    'dick',
    'pussy',
    'cunt',
    'slut',
    'whore',
    'porn',
    'pornhub',
    'hentai',
    'nigga',
    'nigger',
    // Biến thể lách luật phổ biến (leetspeak)
    'c4c',
    'l0n',
    'bu0i',
    'd1t',
    'sh1t',
    'b1tch',
    'fck',
    'fuk',
    'phuck',
  ];

  /// Biến thể lách bằng ký tự đặc biệt (ví dụ `c@c`, `l*n`, `c*c`, `d*t`, `f*ck`).
  static final List<RegExp> _obfuscatedPatterns = [
    RegExp(r'(^|\s)[cC][@*#$0-9._-]+[cC]($|\s)'),
    RegExp(r'(^|\s)[lL][@*#$0oO._-]+[nN]($|\s)'),
    RegExp(r'(^|\s)[đĐdD][@*#$1iI._-]+[tT]($|\s)'),
    RegExp(r'(^|\s)[fF][@*#$uU._-]+[cCkK]+($|\s)'),
    RegExp(r'(^|\s)[bB][uU][@*#$0oO._-]+[iI]($|\s)'),
  ];

  static final List<RegExp> _accentedRegexes = _accentedExactWords
      .map(
        (w) => RegExp(
          '(?<![\\p{L}\\p{N}])${RegExp.escape(w)}(?![\\p{L}\\p{N}])',
          caseSensitive: false,
          unicode: true,
        ),
      )
      .toList(growable: false);

  static final List<RegExp> _unaccentedRegexes = _unaccentedTerms
      .map(
        (term) => RegExp(
          '(?<![a-z0-9])${RegExp.escape(term).replaceAll(' ', r'\s+')}(?![a-z0-9])',
          caseSensitive: false,
        ),
      )
      .toList(growable: false);

  /// Kiểm tra xem chuỗi [input] có chứa ngôn từ không phù hợp hay không.
  static bool containsProfanity(String? input) {
    final raw = (input ?? '').trim();
    if (raw.isEmpty) return false;

    final lower = raw.toLowerCase();

    // 1. Kiểm tra các biến thể lách luật dùng ký tự đặc biệt (@, *, #...)
    for (final pattern in _obfuscatedPatterns) {
      if (pattern.hasMatch(lower)) return true;
    }

    // 2. Làm sạch dấu chấm/gạch chen giữa chữ cái (VD: "c.ặ.c", "l_ồ_n", "v.c.l")
    final cleanedAccented = lower
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final collapsedDotsAccented = lower
        .replaceAll(RegExp(r'(?<=[\p{L}])[._\-*]+(?=[\p{L}])', unicode: true), '')
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    for (final regex in _accentedRegexes) {
      if (regex.hasMatch(cleanedAccented) ||
          regex.hasMatch(collapsedDotsAccented)) {
        return true;
      }
    }

    // 3. Chuẩn hóa không dấu cho các cụm từ nhiều chữ, từ viết tắt và từ tiếng Anh
    final unaccented = _stripVietnameseDiacritics(cleanedAccented);
    final unaccentedCollapsed = _stripVietnameseDiacritics(
      collapsedDotsAccented,
    );

    for (final regex in _unaccentedRegexes) {
      if (regex.hasMatch(unaccented) || regex.hasMatch(unaccentedCollapsed)) {
        return true;
      }
    }

    return false;
  }

  /// Trả về thông báo lỗi đỏ nếu [value] vi phạm thuần phong mỹ tục, ngược lại trả về `null`.
  static String? validate(String? value, {String? fieldLabel}) {
    if (!containsProfanity(value)) return null;
    if (fieldLabel != null && fieldLabel.trim().isNotEmpty) {
      return '* $fieldLabel chứa từ ngữ không phù hợp thuần phong mỹ tục. Vui lòng thay đổi từ khác.';
    }
    return errorMessage;
  }

  /// Kiểm tra nhanh nhiều trường cùng lúc ở tầng State/Service.
  static String? validateAll(Map<String, String?> fields) {
    for (final entry in fields.entries) {
      final err = validate(entry.value, fieldLabel: entry.key);
      if (err != null) return err;
    }
    return null;
  }

  static String _stripVietnameseDiacritics(String text) {
    const map = {
      'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
      'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
      'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
      'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
      'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
      'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
      'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
      'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
      'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
      'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
      'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
      'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
      'đ': 'd',
    };
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(map[ch] ?? ch);
    }
    return buffer.toString();
  }
}
