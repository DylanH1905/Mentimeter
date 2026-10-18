# Mentimeter Mobile (PRM393)

Ứng dụng tương tác thuyết trình thời gian thực (Interactive Presentation & Audience Polling) trên nền tảng di động Flutter.

---

## 🎯 Định hướng Mobile-First & Lợi thế dự án

Dự án tập trung khai thác tối đa năng lực phần cứng và thói quen người dùng trên thiết bị di động với 2 vai trò cốt lõi:

1. **Khán giả (Participant - 100% Mobile First):**
   - Quét mã QR tham gia phòng nhanh qua **Camera**.
   - Bình chọn, trả lời trắc nghiệm, tạo Word Cloud thời gian thực.
   - Gửi câu hỏi Q&A ẩn danh, upvote câu hỏi của khán giả khác.
   - Phản hồi xúc giác (Haptic feedback) và thông báo tức thì khi host chuyển câu hỏi.

2. **Diễn giả (Host Remote Controller):**
   - Biến điện thoại thành **thiết bị điều khiển từ xa** thông minh khi thuyết trình.
   - Next/Previous slide, mở/khóa nhận câu trả lời linh hoạt.
   - Xem đồng hồ bấm giờ, ghi chú riêng (Speaker Notes) ngay trên tay mà không phụ thuộc màn chiếu.
   - Kiểm duyệt nhanh câu hỏi Q&A từ khán giả.

---

## 📱 Danh sách Features & Màn hình chi tiết (23 Màn hình)

Dự án được phân chia thành 5 Modules chính, đáp ứng tiêu chí **3 – 5 màn hình/thành viên** (hỗ trợ nhóm từ 2 đến 5 người).

### 🔐 Module 1: Authentication & User Profile (5 màn hình)
- [X] `LoginPage`: Đăng nhập bằng Email/Password hoặc Google Sign-in. 
- [X] `RegisterPage`: Đăng ký tài khoản mới và xác thực thông tin.
- [X] `ForgotPasswordPage`: Gửi mã OTP / link khôi phục mật khẩu.
- [X] `ProfilePage`: Xem và chỉnh sửa thông tin cá nhân, cập nhật avatar.
- [X] `AccountSettingsPage`: Cài đặt giao diện (Light/Dark mode), ngôn ngữ, thông báo.

### 📂 Module 2: Project & Presentation Management (5 màn hình)
- [X] `PresentationDashboardPage`: Danh sách bài thuyết trình, tìm kiếm, lọc theo tag/thư mục.
- [ ] `CreatePresentationPage`: Tạo mới bài thuyết trình, chọn template dựng sẵn.
- [ ] `SlideBuilderPage`: Soạn nội dung slide tương tác (Multiple Choice, Word Cloud, Rating/Scale, Open-ended).
- [ ] `QuestionSettingsPage`: Cấu hình câu hỏi (thời gian giới hạn, điểm số, ẩn/hiện đáp án).
- [ ] `SlideReorderPage`: Kéo thả sắp xếp thứ tự slide, preview trước khi bắt đầu live.

### 🙋 Module 3: Participant Experience (5 màn hình)
- [ ] `JoinSessionPage`: Nhập mã PIN hoặc **quét mã QR bằng Camera** để vào phòng.
- [ ] `ParticipantLobbyPage`: Màn hình chờ host bắt đầu, nhập nickname và chọn avatar biểu cảm.
- [ ] `ActiveVotePage`: Màn hình tương tác chọn đáp án, nhập chữ, kéo thang điểm theo thời gian thực.
- [ ] `LiveFeedbackPage`: Màn hình nhận kết quả cá nhân (Đúng/Sai, điểm số, thứ hạng tức thời).
- [ ] `AudienceQnAPage`: Màn hình gửi câu hỏi ẩn danh và upvote câu hỏi hay.

### 🎙️ Module 4: Live Host Controller (4 màn hình)
- [ ] `HostSessionControllerPage`: Bảng điều khiển live (Chuyển slide, khóa/mở nhận câu trả lời, show kết quả).
- [ ] `SpeakerNotesTimerPage`: Đồng hồ bấm giờ đếm ngược và hiển thị ghi chú riêng cho diễn giả.
- [ ] `LiveLeaderboardPage`: Màn hình bảng vàng / xếp hạng top điểm số sau mỗi câu hỏi.
- [ ] `QnAModerationPage`: Duyệt, ghim hoặc đánh dấu đã trả lời cho các câu hỏi từ khán giả.

### 📊 Module 5: Reports & Analytics (4 màn hình)
- [ ] `ReportHistoryPage`: Danh sách lưu trữ các buổi thuyết trình đã kết thúc.
- [ ] `SessionOverviewPage`: Báo cáo tổng quan (lượng người tham gia, tỷ lệ hoàn thành, thời lượng).
- [ ] `QuestionDetailChartPage`: Biểu đồ chi tiết kết quả từng câu hỏi (Bar Chart, Pie Chart, Word Cloud).
- [ ] `ExportSharePage`: Xuất dữ liệu báo cáo (PDF / Excel) và chia sẻ link kết quả.

---

## 👥 Phương án phân chia công việc (Work Breakdown)

### Kịch bản nhóm 2 người (~9 - 11 màn hình/người):
- **Thành viên 1:** Module 1 (`authentication`) + Module 2 (`presentation`).
- **Thành viên 2:** Module 3 (`participant`) + Module 4 (`host_controller`) + Module 5 (`reports_analytics`).

### Kịch bản nhóm 3 - 4 người:
- **Thành viên 1:** Module 1 (`authentication`) + Module 5 (`reports_analytics`).
- **Thành viên 2:** Module 2 (`presentation`).
- **Thành viên 3:** Module 3 (`participant`).
- **Thành viên 4 (nếu có):** Module 4 (`host_controller`).

### Kịch bản nhóm tối đa 5 người (4 - 5 màn hình/người):
- **Member 1:** Module 1 — `authentication` (5 màn).
- **Member 2:** Module 2 — `presentation` (5 màn).
- **Member 3:** Module 3 — `participant` (5 màn).
- **Member 4:** Module 4 — `host_controller` (4 màn).
- **Member 5:** Module 5 — `reports_analytics` (4 màn).

---

## 🏗️ Kiến trúc thư mục (Clean Architecture)

Cấu trúc mã nguồn trong thư mục `lib/` áp dụng Feature-first Clean Architecture tường minh theo từng nghiệp vụ:

```text
lib/
├── app/
│   ├── app.dart
│   └── routes.dart
├── core/
│   ├── constants/
│   └── themes/
└── features/
    ├── authentication/
    │   ├── data/ (api, models, repositories)
    │   ├── domain/ (entities, repositories)
    │   └── presentation/ (pages, providers, widgets)
    ├── home/
    │   └── presentation/ (pages, widgets)
    ├── presentation/
    │   ├── data/ (api, models, repositories)
    │   ├── domain/ (entities, repositories)
    │   └── presentation/ (pages, providers, widgets)
    ├── participant/
    │   ├── data/ (api, models, repositories)
    │   ├── domain/ (entities, repositories)
    │   └── presentation/ (pages, providers, widgets)
    ├── host_controller/
    │   ├── data/ (api, models, repositories)
    │   ├── domain/ (entities, repositories)
    │   └── presentation/ (pages, providers, widgets)
    └── reports_analytics/
        ├── data/ (api, models, repositories)
        ├── domain/ (entities, repositories)
        └── presentation/ (pages, providers, widgets)
```

---

## 🚀 Getting Started

1. **Cài đặt thư viện:**
   ```bash
   flutter pub get
   ```

2. **Chạy ứng dụng:**
   ```bash
   flutter run
   ```

3. **Generate Provider:**
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

