# Volunteer Connect

Nền tảng khám phá và kết nối cơ hội tình nguyện xuyên tổ chức.
_Tìm đúng cơ hội. Kết nối đúng người. Tạo tác động thật._

## Thành phần

| Thành phần | Công nghệ | Thư mục |
| --- | --- | --- |
| Ứng dụng đa nền tảng | Flutter, Dart, Supabase | `lib/` |
| Dịch vụ gợi ý AI | Python, FastAPI | `ai_service/` |
| Tài liệu kiến trúc | Markdown, Mermaid | `docs/` |

## Chạy ứng dụng Flutter

Yêu cầu Flutter 3.38+.

```bash
cp .env.example .env   # điền SUPABASE_URL và SUPABASE_ANON_KEY
flutter pub get
flutter run
```

Nếu chưa cấu hình Supabase, ứng dụng chạy ở chế độ dữ liệu mẫu
(`AppState.seeded()`) để phục vụ phát triển giao diện và test.

## Chạy dịch vụ AI

```bash
cd ai_service
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m uvicorn app.main:app --reload --port 8000
```

API docs: <http://127.0.0.1:8000/docs>

## Kiểm thử

```bash
flutter test
flutter analyze

cd ai_service
python -m unittest discover -s tests -v
```

## Tài liệu

- [`OVERVIEW.md`](OVERVIEW.md) — đề tài, yêu cầu và kế hoạch đồ án.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — kiến trúc hệ thống, hợp đồng API,
  bảo mật, kiểm thử và triển khai.
- [`docs/CONVENTIONS.md`](docs/CONVENTIONS.md) — quy ước branch, commit và cấu trúc mã.
- [`ai_service/README.md`](ai_service/README.md) — hướng dẫn dịch vụ gợi ý.

## Bảo mật

Không đưa service-role key của Supabase vào ứng dụng Flutter. Mọi thao tác nhạy
cảm phải được kiểm soát bởi Supabase Auth/RLS hoặc một backend tin cậy.
