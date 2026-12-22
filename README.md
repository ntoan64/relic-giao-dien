# Relic: giao diện web và app

[English below](#relic-web-and-app-interface)

Relic là một máy ghi âm dạng thẻ đi kèm phần mềm: ghi lại cuộc họp, cuộc gọi hay một câu nói nhanh, rồi biến thành lời chép, biên bản và danh sách việc có nhắc. Dự án do hai người làm, mình phụ trách toàn bộ phần mềm: máy chủ, web và app điện thoại.

Repo này chỉ chứa **phần giao diện**, chạy bằng dữ liệu mẫu. Bạn mở lên là xem được ngay, không cần tài khoản, không cần thẻ.

![Trang giới thiệu](docs/anh/trang-chu.png)

| Web app, màn Hôm nay | Web app, một bản ghi |
|---|---|
| ![Hôm nay](docs/anh/web-hom-nay.png) | ![Bản ghi](docs/anh/web-ban-ghi.png) |

<img src="docs/anh/web-dien-thoai.png" alt="Web app trên điện thoại" width="260">

## Trong repo có gì

| Thư mục | Nội dung |
|---|---|
| `web/` | Trang giới thiệu sản phẩm (tiếng Việt và tiếng Anh) và web app ở `web/app/` |
| `app/` | App Flutter cho iPhone, Android và web, cùng dữ liệu mẫu |
| `app-demo/` | Bản app Flutter đã build cho trình duyệt |
| `chay.mjs` | Máy chủ tệp tĩnh nhỏ để chạy thử trên máy |

## Chạy thử

Cần Node.js 20 trở lên, không phải cài thêm gói nào.

```
node chay.mjs
```

Mở `http://localhost:4173` để xem trang giới thiệu và `http://localhost:4173/app/` để vào web app.

App Flutter:

```
cd app
flutter pub get
flutter run -d chrome
```

Muốn chạy trên iPhone hoặc Android thì chạy `flutter create .` trong `app/` trước để tạo thư mục nền tảng.

## Giao diện làm được gì

- Hôm nay: việc quá hạn, việc trong ngày, việc sắp tới; đánh dấu xong và mở lại.
- Record: danh sách bản ghi, trang một bản ghi có trình phát, tóm tắt, ý chính, lời chép theo người nói và sơ đồ ý.
- Action: việc và lời nhắc rút ra từ lời nói, kèm câu gốc trong bản ghi.
- Hỏi Relic: màn trò chuyện để hỏi lại nội dung các bản ghi.
- Song ngữ Việt và Anh, dùng được trên máy tính và điện thoại.

Trong bản này, mọi câu trả lời và mọi bản ghi đều là dữ liệu mẫu viết sẵn.

## Không có trong repo này

Repo này dùng để giới thiệu giao diện, nên các phần sau được giữ riêng:

- Máy chủ và cơ sở dữ liệu.
- Phần xử lý âm thanh và ngôn ngữ.
- Phần giao tiếp với thẻ ghi âm. Ở đây thẻ được thay bằng một thẻ giả lập.
- Đăng nhập, thanh toán và trang quản trị.

## Công nghệ

| Phần | Công nghệ |
|---|---|
| Web | HTML, CSS, JavaScript thuần, không dùng framework |
| App | Flutter (Dart) |
| Bản đầy đủ, không nằm trong repo này | Cloudflare Workers, D1, R2, Queues; kiểm thử bằng node:test và Playwright |

## Tình trạng

Bản đầy đủ đã chạy thật với thẻ mẫu: web hoạt động trên máy tính, app iPhone đã qua vòng duyệt để phát bản dùng thử. Bộ kiểm thử có khoảng 1.800 mục cho máy chủ và web, khoảng 1.000 mục cho app. Dự án tạm dừng từ tháng 12/2026.

Tên Relic, logo và hình ảnh sản phẩm thuộc về nhóm làm Relic. Mã nguồn ở đây để tham khảo, chưa cấp phép sử dụng lại.

---

# Relic: web and app interface

Relic is a card-shaped voice recorder with software around it: record a meeting, a call or a quick thought, and it becomes a transcript, meeting notes and a list of tasks with reminders. It is a two-person project. I built all of the software: the server, the web app and the mobile app.

This repository holds **the interface only**, running on sample data. You can open it straight away, with no account and no card.

Screenshots are at the top of this page.

## What is here

| Folder | Contents |
|---|---|
| `web/` | The product site (Vietnamese and English) and the web app in `web/app/` |
| `app/` | The Flutter app for iPhone, Android and web, with its sample data |
| `app-demo/` | The Flutter app built for the browser |
| `chay.mjs` | A small static file server for running it locally |

## Run it

You need Node.js 20 or later. There is nothing to install.

```
node chay.mjs
```

Open `http://localhost:4173` for the product site and `http://localhost:4173/app/` for the web app.

The Flutter app:

```
cd app
flutter pub get
flutter run -d chrome
```

To run on iPhone or Android, run `flutter create .` inside `app/` first to generate the platform folders.

## What the interface covers

- Today: overdue, today's and upcoming tasks; mark done and reopen.
- Record: the list of recordings, and a recording page with a player, summary, key points, a transcript by speaker and a mind map.
- Action: tasks and reminders taken from speech, each with its source sentence in the recording.
- Ask Relic: a chat screen for questions about past recordings.
- Vietnamese and English, on desktop and phone.

In this copy every answer and every recording is prewritten sample data.

## Not in this repository

This repository presents the interface, so these parts stay private:

- The server and database.
- Audio and language processing.
- Communication with the recorder card. A simulated card stands in for it here.
- Sign-in, payments and the admin pages.

## Stack

| Part | Technology |
|---|---|
| Web | HTML, CSS and plain JavaScript, no framework |
| App | Flutter (Dart) |
| Full product, not in this repository | Cloudflare Workers, D1, R2, Queues; tests with node:test and Playwright |

## Status

The full product ran with sample cards: the web app works on desktop, and the iPhone app passed review for beta distribution. The test suites hold about 1,800 cases for the server and web and about 1,000 for the app. The project has been on hold since December 2026.

The Relic name, logo and product images belong to the Relic team. The source here is for reference and is not licensed for reuse.
