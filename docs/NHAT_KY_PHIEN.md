# Nhật ký phiên làm việc

Mỗi phiên một mục, **mới nhất ở trên**. Ghi bởi skill `close-session` (`.claude/skills/close-session/SKILL.md`).
Đầu phiên: đọc mục trên cùng, làm tiếp từ phần "Còn dở / việc tiếp theo".

---

## 2026-12-09 — Máy A — Tạo lại CSDL, bổ sung CSS thiếu, học server control (cụm 1–3)

**Đã làm**
- Máy A: xác nhận `Data Source=.`, build OK với VS ở `C:\Program Files\Microsoft Visual Studio\18\Community`
  (đã cập nhật bảng "Môi trường" trong `CLAUDE.md`).
- CSDL Máy A là bản cũ (thiếu `sp_User_DoiMatKhau`, chỉ 15 sản phẩm) → theo yêu cầu người dùng, **xoá và tạo lại**
  bằng 01 → 02 → 03. Giờ: 69 SP, 24 sản phẩm (đều có ảnh), giống Máy B.
- `Static/css/site.css` (+180 dòng, commit `dcc2560`, không sửa markup/JS):
  `.kpi*`, `.grid td.so/.giua`, `.timeline` (lấy từ bản cũ `eb9a5ca`, đổi biến màu cũ sang `--tp-*`);
  `.pw-wrap/.pw-toggle`, `.form-check`, `.form-hint`; `.admin-head .tp-btn-ghost` (chữ nút "Xem website"/"Đăng xuất"
  trên header Admin trước bị chìm vào nền navy). Người dùng đã chụp ảnh trước/sau.
- Học (chỉ giải thích): server control là gì; `ValidationSummary` (DisplayMode, custom bằng CSS);
  Panel vs PlaceHolder, `DefaultButton` (chỉ có ở `Panel` và `<form>`); thẻ thuộc tính (`Columns`, `ItemStyle`,
  `ItemTemplate`); luồng `DataSource` + `DataBind()` → `<%# Eval("Cot") %>` trong `.aspx`.
- Thống kê 22 loại server control dự án dùng, chia 5 cụm; **đã giảng cụm 1–3**:
  1. Hiển thị (Literal, Label, Panel, PlaceHolder, HyperLink) — 2. Nhập liệu (TextBox, DropDownList+ListItem,
  CheckBox, HiddenField, FileUpload) — 3. Nút & Master (Button, LinkButton, ContentPlaceHolder, Content).

**Phát hiện / quyết định của người dùng**
- Người dùng muốn học theo **cụm ~5 control/lần**, mỗi control tóm tắt chức năng + cách dùng, có ví dụ `file:dòng`.
- **Nghi lỗi (chưa chạy thử)**: `Login.aspx` không có `DefaultButton` → nhấn Enter ở ô mật khẩu có thể kích hoạt
  nút Tìm kiếm `btnTimKiem` ở header (`Site.master:55`) thay vì Đăng nhập. Sửa: bọc form trong
  `<asp:Panel DefaultButton="btnLogin">` như `Register.aspx:23` — để người dùng tự làm như bài tập.
- Còn class chưa có CSS (ít ảnh hưởng): `auth-page`, `page-title`, `auth-sub`, `form-foot`, `card-wide`,
  `error-code`, `error-message`, `topbar-hotline`, `admin-nav-ico`, `sh-dong`, `tin-dong`, `tp-alert-info`,
  `bulk-bar`, `editor-area`. `.tp-alert ul/li` cũng chưa có CSS.

**Còn dở / việc tiếp theo**
- [ ] Giảng tiếp **cụm 4 – Validation** (RequiredFieldValidator, RegularExpressionValidator, CompareValidator,
      ValidationSummary) và **cụm 5 – Danh sách** (GridView, BoundField, TemplateField, Repeater).
- [ ] Thử nhấn Enter ở trang Đăng nhập; nếu đúng lỗi → hướng dẫn người dùng tự thêm Panel `DefaultButton`.
- [ ] (Tuỳ chọn) CSS cho các class còn thiếu ở trên (QLSanPham `bulk-bar`, trang soạn nội dung `editor-area`…).

---

## 2026-12-07 — Máy B — Thay code cũ bằng bản mới, cập nhật docs, tạo skill đóng phiên

**Đã làm**
- Kiểm tra bản mới (thư mục nộp bài trên Desktop, `...\SourceCode_IT15_PhamHoangVinhQuang_N10_De10\WebCongTy`):
  tạo CSDL `WebCongTyDB` trên `.\SQLEXPRESS` (chạy đủ 3 script), đổi `Data Source` của bản đó sang `.\SQLEXPRESS`.
- So sánh bản mới với repo này. Người dùng đã **tự chép code bản mới đè lên repo** (commit này).
  Khác biệt chính của bản mới: trang `Pages/DoiMatKhau`, `DangNhapThrottle` + token `auth_tok` + chặn postback
  trong `AuthGuard`/`BasePage`, vá XSS trong `HtmlSanitizer`, khoá dòng khi huỷ đơn (`02_StoredProcedures.sql`),
  `LogHelper` + `Global.asax`, `VersionHelper`, giao diện viết lại (class `tp-*`, nhúng Bootstrap nhưng gần như
  không dùng), thêm ~10 sản phẩm mẫu + ảnh.
- Cập nhật `docs/01_HUONG_DAN_CHAY.md`, `docs/02_KIEN_TRUC.md`, `CLAUDE.md` cho khớp bản mới.
- `CLAUDE.md`: thêm mục "ĐẦU MỖI SESSION" (hỏi Máy A `.` hay Máy B `.\SQLEXPRESS`, chỉnh `Data Source`,
  `git pull`, đọc nhật ký này).
- Tạo skill `close-session` và file nhật ký này.

**Phát hiện / quyết định của người dùng**
- Mật khẩu mẫu (đã đối chiếu hash): `admin`/`Admin123`, `nv01`,`nv02`/`NhanVien123`, `kh01`,`kh02`/`KhachHang123`.
- Dự án chạy **.NET Framework 4.8** (`WebCongTy.csproj` `TargetFrameworkVersion`, `Web.config` `targetFramework`).
- Người dùng xác nhận bản trong repo này **không phải bản nộp bài**.
- `Web.config` trong repo giữ `Data Source=.`; trên đĩa Máy B dùng `.\SQLEXPRESS` (không commit dòng đó).
- Commit này đổi line ending các file từ LF sang CRLF (code mới lưu CRLF) → diff lần này lớn, chủ yếu do việc đó.
- **Lỗi giao diện có sẵn trong code bản mới**: nút hiện/ẩn mật khẩu (`pw-wrap`, `pw-toggle`, `icon-eye*`) ở
  Login/Register/DoiMatKhau **không có CSS** → nút méo, rơi xuống dưới ô nhập. Checkbox "Ghi nhớ" lệch do dùng
  class Bootstrap `form-check` với `asp:CheckBox` + thiếu `form-hint`.
- Tổng cộng ~28 class dùng trong markup mà không có CSS:
  - mới thêm, chưa viết CSS: `auth-page`, `auth-sub`, `page-title`, `form-hint`, `form-foot`, `card-wide`,
    `error-code`, `error-message`, `topbar-hotline`, `admin-nav-ico`, `sh-dong`, `tin-dong`, `tp-alert-info`;
  - bản cũ có CSS nhưng mất khi viết lại `site.css`: `kpi`, `kpi-grid`, `timeline`, `bulk-bar`, `editor-area`,
    màu trạng thái `tot`, `canh`, `nguy`, `giua`, `so`, `khi` (ảnh hưởng BaoCaoBanHang, QLDonHang, ChiTietDon,
    TraCuuDon, QLSanPham, các trang soạn nội dung) — **chưa mở thử trên trình duyệt**.
- 29 tệp `*.designer.cs` bị lặp BOM (vô hại khi build; chỉ nguy hiểm nếu lan sang `.csproj`/`Web.config`/`.aspx`).

**Còn dở / việc tiếp theo**
- [x] Viết CSS cho nút hiện/ẩn mật khẩu + checkbox "Ghi nhớ" (xong 2026-12-09, commit `dcc2560`).
- [x] Mở thử các trang Admin (BaoCaoBanHang, QLDonHang, ChiTietDon) và TraCuuDon để xác nhận lỗi giao diện (xong 2026-12-09).
- [ ] (Tuỳ chọn) Xoá BOM thừa ở 29 tệp `*.designer.cs`.
- [x] Xác nhận lại thông tin Máy A trong `CLAUDE.md` (đường dẫn Visual Studio, Windows 10) khi dùng máy đó.
- [ ] `Web.config` đang `debug="true"` (từ code mới) — đổi `false` nếu sau này dùng làm bản nộp.
