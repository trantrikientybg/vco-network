import 'package:flutter_test/flutter_test.dart';

import 'package:vco_network/core/utils/content_filter.dart';

void main() {
  group('ContentFilter - thuần phong mỹ tục', () {
    test('chặn các từ tục tĩu tiếng Việt, tiếng Anh và biến thể lách luật', () {
      const badInputs = [
        'Đội cặc gì đây',
        'Đội lồn này',
        'Đầu buồi thật sự',
        'Đồ chó rách',
        'Bọn súc vật',
        'Đội vcl luôn',
        'Chơi c.ặ.c nhé',
        'c@c bạn ơi',
        'l*n quá',
        'Team fuck all',
        'Địt mẹ mày',
      ];

      for (final sample in badInputs) {
        expect(
          ContentFilter.containsProfanity(sample),
          isTrue,
          reason: 'Phải chặn chuỗi: "$sample"',
        );
        final msg = ContentFilter.validate(sample, fieldLabel: 'Tên đội');
        expect(msg, isNotNull);
        expect(msg, startsWith('* '));
      }
    });

    test('không báo nhầm với tiếng Việt sạch (các, lớn, buổi, cho, đi, đủ, phố)', () {
      const cleanInputs = [
        'Một buổi sáng, một bờ sông xanh',
        'Các hoạt động lớn cho trẻ em vùng cao',
        'Đi tình nguyện cuối tuần tại khu phố cổ',
        'Đội Sinh viên Tình nguyện Bách khoa Hà Nội',
        'Mô tả đủ dài cho chiến dịch trồng cây xanh và bảo vệ môi trường',
        'CLB Kỹ năng & Truyền thông',
      ];

      for (final sample in cleanInputs) {
        expect(
          ContentFilter.containsProfanity(sample),
          isFalse,
          reason: 'Không được báo nhầm chuỗi sạch: "$sample"',
        );
        expect(ContentFilter.validate(sample), isNull);
      }
    });
  });
}
