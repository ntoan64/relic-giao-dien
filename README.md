# Relic: giao diện web và app

[English below](#relic-web-and-app-interface)

Relic là một máy ghi âm dạng thẻ đi kèm phần mềm: ghi lại cuộc họp, cuộc gọi hay một câu nói nhanh, rồi biến thành lời chép, biên bản và danh sách việc có nhắc. Dự án do hai người làm, mình phụ trách toàn bộ phần mềm: máy chủ, web và app điện thoại.

Repo này chỉ chứa **phần giao diện**, chạy bằng dữ liệu mẫu. Bạn mở lên là xem được ngay, không cần tài khoản, không cần thẻ.

## Các màn hình

### Trang giới thiệu sản phẩm

Trang đầu tiên khách nhìn thấy: khẩu hiệu, hình máy, các phần giải thích Relic làm được gì, bảng giá, hỗ trợ. Có bản tiếng Việt và tiếng Anh, thanh menu thả xuống và ô tìm kiếm.

![Trang giới thiệu](docs/anh/trang-chu.png)

### Trang máy Relic

Giới thiệu chiếc thẻ ghi âm: hình dáng, cách dùng, thông số.

![Máy Relic](docs/anh/may-relic.png)

### Action: việc cần làm

Màn chính của web app. Việc và lời nhắc được rút ra từ lời nói, chia theo Quá hạn, Hôm nay, Sắp tới. Mỗi việc có giờ hẹn, ai giao cho ai, và câu gốc trong bản ghi để biết việc đó từ đâu ra. Bấm vòng tròn để đánh dấu xong, thêm việc hoặc lời nhắc bằng tay ở góc phải.

![Action](docs/anh/web-action.png)

### Record: danh sách bản ghi

Mọi bản ghi theo ngày, kèm giờ và độ dài. Lọc theo thư mục ở cột trái, tìm theo tên, chọn nhiều bản để xử lý cùng lúc.

![Record](docs/anh/web-record.png)

### Một bản ghi: tóm tắt

Trình phát có tua 10 giây và đổi tốc độ, bên dưới là tóm tắt và các ý chính của buổi nói chuyện.

![Bản ghi](docs/anh/web-ban-ghi.png)

### Một bản ghi: việc và lời chép

Việc cần làm rút ra từ bản ghi, bấm "+ Action" để đưa vào danh sách việc. Lời chép đầy đủ chia theo người nói, mỗi câu có mốc thời gian để bấm nghe lại đúng đoạn; tìm trong lời chép và sửa từ nghe nhầm.

![Lời chép](docs/anh/web-loi-chep.png)

### Một bản ghi: sơ đồ ý

Nội dung buổi nói chuyện vẽ thành sơ đồ nhánh, đổi qua lại giữa dạng chữ và dạng hình.

![Sơ đồ ý](docs/anh/web-so-do-y.png)

### Hỏi Relic

Màn trò chuyện để hỏi lại nội dung các bản ghi hoặc nhờ soạn mail, đặt nhắc. Có gợi ý câu hỏi sẵn và ba mức trả lời: Nhanh, Bình thường, Suy nghĩ kỹ.

![Hỏi Relic](docs/anh/web-hoi-relic.png)

### Trên điện thoại

Web app tự co theo màn hình nhỏ. App Flutter có cùng các màn, với thanh điều hướng bốn mục ở dưới: Action, Record, Hỏi Relic, Hồ sơ.

| Web app trên điện thoại | App Flutter |
|---|---|
| <img src="docs/anh/web-dien-thoai.png" width="300"> | <img src="docs/anh/app-flutter.png" width="300"> |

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

## Screens

### Product site

The first page a visitor sees: tagline, product image, what Relic does, pricing and support. Vietnamese and English, with dropdown menus and search.

![Product site](docs/anh/trang-chu.png)

### The Relic card page

Introduces the recorder card: its shape, how to use it and its specifications.

![Relic card](docs/anh/may-relic.png)

### Action: tasks

The main screen of the web app. Tasks and reminders taken from speech, grouped into Overdue, Today and Upcoming. Each task shows its time, who owes it to whom, and the source sentence from the recording. Tick the circle to mark it done; add a task or reminder by hand at the top right.

![Action](docs/anh/web-action.png)

### Record: list of recordings

Every recording by date, with its time and length. Filter by folder on the left, search by name, and select several at once.

![Record](docs/anh/web-record.png)

### A recording: summary

A player with 10-second skip and speed control, followed by the summary and key points of the conversation.

![Recording](docs/anh/web-ban-ghi.png)

### A recording: tasks and transcript

Tasks found in the recording, each with a "+ Action" button to add it to the task list. The full transcript is split by speaker, and every line has a timestamp that plays that exact moment. You can search the transcript and correct misheard words.

![Transcript](docs/anh/web-loi-chep.png)

### A recording: mind map

The conversation drawn as a branching map, switchable between text and diagram.

![Mind map](docs/anh/web-so-do-y.png)

### Ask Relic

A chat screen for questions about past recordings, or for drafting an email or setting a reminder. It offers suggested questions and three answer modes: Fast, Normal and Think harder.

![Ask Relic](docs/anh/web-hoi-relic.png)

### On a phone

The web app adapts to small screens. The Flutter app has the same screens, with a four-item bottom bar: Action, Record, Ask Relic, Profile.

| Web app on a phone | Flutter app |
|---|---|
| <img src="docs/anh/web-dien-thoai.png" width="300"> | <img src="docs/anh/app-flutter.png" width="300"> |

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
