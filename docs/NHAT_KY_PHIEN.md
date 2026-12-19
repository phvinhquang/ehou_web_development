# Nhật ký phiên làm việc

Mỗi phiên một mục, **mới nhất ở trên**. Ghi bởi skill `close-session` (`.claude/skills/close-session/SKILL.md`).
Đầu phiên: đọc mục trên cùng, làm tiếp từ phần "Còn dở / việc tiếp theo".

---

## 2026-12-19 — Máy B — Ghép trang Đăng nhập từ bản nhóm; học luồng Đổi mật khẩu, Quản lý người dùng

**Đã làm**
- So sánh bản nhóm `Desktop\4.IT15.056.N10.D10\...\SourceCode\WebCongTy` với repo (`diff -rq --strip-trailing-cr`):
  chỉ khác 11 file; markup thay đổi duy nhất là **Login** (Pages/Admin giống hệt). Bản nhóm thiếu `ThongKeLoai`
  và thiếu CSS `dcc2560` (kpi, timeline, cột so/giua).
- Lấy `Login.aspx/.cs/.designer.cs` từ bản nhóm (2 cột banner + form, `Panel DefaultButton="btnLogin"`,
  **bỏ nút "Đặt lại"** theo người dùng chốt); `site.css` chỉ thêm khối `.page-title`…`.auth-split` + responsive
  480px, giữ `.pw-*`/`.form-check` của repo (`31e92fe`).
- Sửa lỗi ghép `}` lệch ở `@media 480px` (banner bị ẩn mọi màn hình) + `.auth-banner-title { color:#fff }`
  (lỗi có sẵn của bản nhóm: `h1,h2{color:navy}` đè màu kế thừa) (`18b0e12`). Người dùng đã xem: Login giống bản nhóm.
- Học (hỏi đáp): file của cụm xác thực/phân quyền/tài khoản/khung giao diện; luồng **Đổi mật khẩu**
  (`DoiMatKhau.aspx.cs` → `UserBLL.DoiMatKhau` → `sp_User_DoiMatKhau`); `DangNhapThrottle` (`AuthGuard.cs:308`);
  luồng **QLNguoiDung** (Sorting + RowCommand `LenNhanVien`/`XuongKhachHang`/`DoiTrangThai`).

**Phát hiện / quyết định của người dùng**
- Máy B: **không còn ổ F:**, VS ở `C:\Program Files\Microsoft Visual Studio\18\Community` (đã sửa `CLAUDE.md`).
- Chạy 2 project song song: cả hai cùng `IISUrl` `localhost:52311` → đổi cổng bản nhóm (Properties → Web) hoặc
  chạy `iisexpress /path:... /port:52312`. Cookie đăng nhập dùng chung theo `localhost` → dùng InPrivate.
- `DangNhapThrottle`: sai 5 lần / cửa sổ **cố định** 15 phút (tính từ lần sai đầu) → khoá 15 phút; IP 30 lần.
  Login và Đổi mật khẩu **bộ đếm riêng** (khoá `username` vs `doimk-<UserID>`), chỉ đếm IP là chung. Lưu trong
  RAM (`static Dictionary`), **không** lưu DB, không liên quan `IsActive`; F5/InPrivate không mất, chỉ mất khi
  ứng dụng khởi động lại. Đổi mật khẩu đếm cả lần thất bại do mật khẩu mới yếu.
- `IsActive=0` = Admin khoá (QLNguoiDung), kiểm ở `UserBLL.cs:56` và `BasePage.cs:90`; phiên Session đang mở
  không bị đá ra ngay.

**Còn dở / việc tiếp theo**
- [ ] Thử nhấn Enter ở Login (giờ đã có `DefaultButton`) → phải đăng nhập, không nhảy sang Tìm kiếm.
- [ ] (Tuỳ chọn) Thống nhất nhóm: bản nhóm nên lấy lại CSS `dcc2560` + `ThongKeLoai` từ repo này nếu dùng bản đó nộp.
- [ ] Vẫn còn từ 18/12: dọn `Admin/ThongKeLoai.aspx.cs`; thử `nv01`/`kh01` vào `/Admin/ThongKeLoai.aspx`.

---

## 2026-12-18 (chiều) — Máy A — Học kiểm tra role, ViewState, Session

**Đã làm** (chỉ hỏi đáp, không sửa code)
- **Role**: `tblUser.Role` → `UserBLL.Login` → `AuthGuard.SignIn` ghi `Session["Role"]` (`AuthGuard.cs:90-93`)
  → đọc qua `CurrentRole`/`IsAdmin`/`IsNhanVien`/`IsKhachHang`/`IsQuanLy`. Chặn trang = `RequireRole`
  (`AuthGuard.cs:215`: chưa đăng nhập → Login, sai role → `Error.aspx?code=403`); `Is...` chỉ để ẩn/hiện giao diện.
- **ViewState**: ô ẩn `__VIEWSTATE`, ASP.NET tự sinh (cần `<form runat="server">` ở master), chỉ viết code trong
  `.cs`. Mẫu property bọc `ViewState["Ma"]` (`QLLoaiSanPham.aspx.cs:13-17`, `MaDangSua`): 4 chỗ khai báo/ghi/đọc/xoá.
  5 vấn đề: mất khi rời trang, đọc được nhưng không sửa được (MAC), phình to (`EnableViewState="false"`),
  `DataBind` ngoài `!IsPostBack`, `ViewStateUserKey` chống CSRF trong `BasePage.OnInit`.
- **C# property**: get/set gộp một khối; `X = ...` gọi set, chỗ khác gọi get; tên property ≠ khoá chuỗi.
- **Session**: tạo/ghi/đọc (`as string ?? ""`, kiểm `null` trước khi ép `int`), `Remove`/`Clear`/`Abandon`,
  lưu object (`GioHangBLL.cs:35-40`), `timeout="60"` (`Web.config:31`); trong trang `Session[...]`, ngoài trang
  `HttpContext.Current.Session[...]` (hoặc biến `ctx` tự khai báo).

**Phát hiện / quyết định của người dùng**
- Người dùng chốt: ViewState = giữ giá trị qua các PostBack **của một trang**, sang trang khác là mất.
- Người dùng quen Java (biến + hàm get/set riêng) → property C# lúc đầu thấy lạ.

**Còn dở / việc tiếp theo**
- [ ] (Tuỳ chọn) Thử nghiệm: đưa `LoadData()` ra ngoài `if (!IsPostBack)` ở `QLLoaiSanPham`, bấm "Sửa" xem lỗi
      gì, rồi hoàn tác.
- [ ] Thử `nv01`/`kh01` gõ thẳng `/Admin/ThongKeLoai.aspx` → phải bị chuyển trang (403 / Login).
- [ ] Vẫn còn: dọn `Admin/ThongKeLoai.aspx.cs` (comment cũ, `using WebApp.Pages;`) — xem mục sáng 18/12.

---

## 2026-12-18 — Máy A — Hoàn thành trang Admin/ThongKeLoai + link menu

**Đã làm** (người dùng tự viết, Claude kiểm tra + build)
- CSDL Máy A: tạo `sp_LoaiSanPham_ThongKe` bằng `CREATE OR ALTER` (chạy trong DBeaver).
- Trang mới `Admin/ThongKeLoai.aspx` (+ `.cs`, `.designer.cs`, đã có trong `WebCongTy.csproj`): kế thừa `BasePage`,
  `RequireRole(RoleAdmin)`, `LoadData()` → `gvThongKeLoaiSanPham` (5 `TemplateField`), panel trống
  `pnlThongKeLoaiSanPham`, `ShowMessage` chép từ `BaoCaoBanHang`. Người dùng đã chạy lên web OK.
- Menu: `mnThongKeLoai` trong `MasterPages/Admin.master` (sau "Báo cáo") + field trong `.designer.cs` +
  `mnThongKeLoai.Visible = admin` trong `AnMucKhongDuQuyen()` (`Admin.master.cs`).
- Học kèm: vì sao DBeaver (JDBC) cần TCP/IP còn sqlcmd/ASP.NET dùng Shared Memory; xem `.csproj` dạng chữ
  (Unload Project → Edit Project File); 3 khối dữ liệu của `BaoCaoBanHang` (KPI = `DataRow` gán tay, bảng =
  `DataTable` + `DataBind`); `Eval("TenCot")` sai chỉ lỗi lúc chạy, không lỗi lúc build.

**Phát hiện / quyết định của người dùng**
- Máy A: đã cài thêm template **Web Form** cho VS (mục "thiếu template" ở phiên 14/12 không còn đúng).
- Máy A: SQL Server **tắt TCP/IP** → DBeaver không kết nối được; cần bật trong SQL Server Configuration Manager
  (Protocols for MSSQLSERVER → TCP/IP → Enable, restart dịch vụ). Chưa rõ người dùng đã bật chưa.
- VS Máy A đôi khi **không tự sinh lại `.designer.cs`** (thẻ con GridView bị đổi thành chữ thường `<columns>`)
  → thêm field tay; menu "Convert to Web Application" không thấy trong VS 2026.
- `Admin.master` bị Format Document (thụt lề lại toàn file) → diff lớn nhưng chỉ thêm 1 `HyperLink`.
  `Admin.master.designer.cs` được VS sinh lại → hết lặp BOM ở file này.

**Còn dở / việc tiếp theo**
- [x] **Chiều 18/12: học logic kiểm tra role** (`AuthGuard.RequireRole/RequireLogin`, `IsAdmin`, `BasePage`,
      ẩn menu ≠ chặn quyền; thử `nv01`/`kh01` vào `Admin/ThongKeLoai.aspx`).
- [x] **Chiều 18/12: học ViewState** — vấn đề thường gặp, cách dùng (`ViewState[...]`, `EnableViewState`,
      `ViewStateUserKey` trong `BasePage`).
- [ ] (chuyển sang mục chiều 18/12) Dọn `Admin/ThongKeLoai.aspx.cs`: xoá comment cũ (`DocNgay`, `TopSanPham`…) và `using WebApp.Pages;`;
      (tuỳ chọn) cột `TenLoai` bỏ căn giữa, viết hoa lại `<Columns>/<ItemStyle>/<ItemTemplate>`.
- [ ] Máy B: chưa có trang mới → `git pull` rồi build; SP đã có sẵn ở CSDL Máy B.

---

## 2026-12-17 — Máy B — Bắt đầu tạo trang Admin/ThongKeLoai: xong SQL, DAL, BLL

**Đã làm** (người dùng tự viết, Claude nhận xét)
- SP `sp_LoaiSanPham_ThongKe` (không tham số): `LEFT JOIN` tblLoaiSanPham ↔ tblSanPham, `GROUP BY MaLoai, TenLoai`,
  cột `SoLuong` (COUNT), `DangBan` (`SUM(CASE WHEN TrangThai = 2 ...)`), `TonKho` (`ISNULL(SUM(...), 0)`).
  Đã tạo trong CSDL Máy B và thêm vào `Database/02_StoredProcedures.sql` (sau `sp_LoaiSanPham_GetAll`).
- `LoaiSanPhamDAL.ThongKe()` và `LoaiSanPhamBLL.ThongKe()` trả `DataTable` (theo mẫu `BaoCaoDAL`: báo cáo
  không cần Model). Build OK.
- Học kèm: `DB_NAME()`, `ON` phải là điều kiện, quy tắc `GROUP BY` (SQL Server không suy luận theo khoá chính),
  `CASE` vs `IF...ELSE`/`IIF`, `ISNULL`, `GO` và bẫy `EXEC` lọt vào thân SP, Add → Class (VS sinh namespace
  `WebApp.Code.DAL` → phải sửa thành `WebApp.DAL`), Format Document (Ctrl+K, Ctrl+D).
- Mục GridView Bài 7 (`RowCommand`, `RowDataBound`, `Sorting`): người dùng xác nhận đã xong.

**Phát hiện / quyết định của người dùng**
- VS Máy B bị treo (devenv ~2,6 GB), End task không được → đã tắt bằng `taskkill /F /T /PID ...`.
- Học theo kiểu tự viết từng bước, **không đưa đáp án ngay**, chỉ gợi ý chỗ sai.

**Còn dở / việc tiếp theo**
- [x] Bước 4: tạo trang `Admin/ThongKeLoai` (Add New Item → *Web Form with Master Page* → `Admin.master`;
      đổi kế thừa sang `BasePage`, namespace `WebApp.Admin`, `RequireRole` Admin đầu `Page_Load`, GridView
      `DataSource = LoaiSanPhamBLL.ThongKe()`; kiểm tra 3 file có trong `.csproj`).
- [x] Bước 5: thêm link menu ở `MasterPages/Admin.master` (gần `BaoCaoBanHang`, dòng ~73), rồi chạy thử bằng `admin`.
- [x] Trên Máy A: CSDL chưa có SP mới → chạy riêng `CREATE OR ALTER PROCEDURE sp_LoaiSanPham_ThongKe` (`-S .`).

---

## 2026-12-14 — Máy A — Học xong cụm 4–5 server control, SQL ALTER/UPDATE, quy trình tạo trang mới

**Đã làm** (chỉ hỏi đáp, không sửa code)
- Ôn lại: `asp:Content` ↔ `ContentPlaceHolder`, DropDownList, HiddenField (`hdnAnh` ở `ThemSanPham`);
  chọn nhiều → `ListBox SelectionMode="Multiple"` / `CheckBoxList` (dự án không dùng).
- **Cụm 4 – Validation**: Required/RegularExpression/Compare/ValidationSummary (mẫu `Register.aspx`);
  đủ 7 `Operator` của CompareValidator + bẫy thiếu `Type`; "phải chứa chữ X" → RegularExpressionValidator `.*X.*`;
  `ValidationGroup` (vì sao cần: nút Tìm ở `Site.master:55` thuộc nhóm mặc định); `Page` là property kế thừa.
- **Cụm 5 – Danh sách**: GridView, BoundField, TemplateField, Repeater (`QLLoaiSanPham.aspx`, `Default.aspx`);
  `<%# %>` chỉ chứa 1 biểu thức, so với `<%= %>`/`<% %>`; quy tắc khi nào cần `HtmlEncode`.
- SQL: `ALTER TABLE ADD/DROP/ALTER COLUMN` (bẫy DROP khi có constraint), `CREATE OR ALTER PROCEDURE`,
  `UPDATE` (DML vs DDL, bẫy quên `WHERE`). Ví dụ thêm cột `XuatXu` cho sản phẩm: 13 chỗ cần sửa
  SQL → Model → DAL (`ThamSo`, `Map` dùng `Chu()`) → BLL → `ThemSanPham` → `ChiTietSanPham`.
- Quy trình tạo trang mới (ví dụ Admin `ThongKeLoai`: SP → DAL → BLL → 3 file trang → `.csproj` → menu `Admin.master`).

**Phát hiện / quyết định của người dùng**
- VS Máy A **thiếu template "Web Form"** trong Add New Item → dùng cách chép trang có sẵn (Ctrl+C/V
  `BaoCaoBanHang.aspx`, Rename, sửa tay `CodeBehind`/`Inherits`/tên class ở `.cs` và `.designer.cs`).
  Hoặc cài thêm qua VS Installer (".NET Framework project and item templates").
- `02_StoredProcedures.sql` dùng `CREATE PROCEDURE` → không chạy lại được trên CSDL đang có; sửa SP thì
  vừa sửa file 02, vừa chạy riêng `CREATE OR ALTER`.
- Người dùng ghi nhớ: commit `03ed79b` = code bản mới **trước** khi bổ sung CSS (`dcc2560`), dùng để revert khi cần.

**Còn dở / việc tiếp theo**
- [x] (Tuỳ chọn) Người dùng tự làm thử: trang `Admin/ThongKeLoai` hoặc thêm cột `XuatXu` — Claude hướng dẫn từng bước.
- [x] Đào sâu GridView Bài 7: `RowCommand`, `RowDataBound`, `Sorting`. (người dùng xác nhận xong 2026-12-17)
- [ ] Thử nhấn Enter ở trang Đăng nhập (lỗi nghi ngờ `DefaultButton`, xem phiên 09/12) — cần `Start-Service MSSQLSERVER`.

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
- [x] Giảng tiếp **cụm 4 – Validation** (RequiredFieldValidator, RegularExpressionValidator, CompareValidator,
      ValidationSummary) và **cụm 5 – Danh sách** (GridView, BoundField, TemplateField, Repeater). (xong 2026-12-14)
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
