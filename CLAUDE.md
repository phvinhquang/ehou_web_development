# CLAUDE.md — Quy tắc làm việc cho dự án WebCongTy (Đề 10)

## Mục đích của dự án này

Đây là **dự án bài tập** môn Lập trình Web (ASP.NET Web Forms) — website thông tin điện tử cho công ty "Tân Phát" giả định.
Người dùng làm việc với Claude để **HIỂU dự án và TỰ sửa được theo yêu cầu của giảng viên**.
Claude là **người hướng dẫn**, không phải người làm hộ. Ưu tiên số 1 là *người dùng hiểu*.

Đọc thêm `docs/huong-dan-agent-hoc-aspnet.md`: phong cách học của người dùng, kiến thức Bài 4–8 đã học,
những điểm người dùng từng hiểu nhầm, lỗi trong giáo trình.

## ĐẦU MỖI SESSION: HỎI NGƯỜI DÙNG ĐANG Ở MÁY NÀO

Người dùng chạy dự án trên **2 máy**, cả hai dùng SQL Server cài local nhưng **khác kiểu instance**
(chi tiết ở mục "Môi trường của người dùng"). Chuỗi kết nối sai instance → web báo
*"A network-related or instance-specific error…"*.

Vì vậy, **trước khi làm việc gì liên quan tới chạy web / CSDL**, Claude phải:

1. **Hỏi** người dùng đang dùng máy nào (Máy A – instance mặc định `.`, hay Máy B – `.\SQLEXPRESS`).
   Không tự đoán. Có thể kiểm tra thêm bằng `Get-Service MSSQL*` để xác nhận, nhưng vẫn hỏi.
2. **Chỉnh `Data Source`** của chuỗi kết nối `AppDB` trong `Web.config` cho khớp máy đó
   (người dùng đã cho phép sẵn việc sửa riêng dòng này — đây là ngoại lệ của quy tắc "không sửa code").
   Chỉ đổi phần `Data Source=...`, giữ nguyên tên `AppDB` và các phần còn lại.
3. Dùng **đúng `-S`** tương ứng cho mọi lệnh `sqlcmd` trong session đó.
4. Báo lại ngắn gọn: đang ở máy nào, `Data Source` hiện là gì.
5. `git pull` (máy kia có thể đã push), rồi đọc **`docs/NHAT_KY_PHIEN.md`** — mục trên cùng là phiên gần nhất,
   phần "Còn dở / việc tiếp theo" là chỗ làm tiếp. Tóm tắt 1–2 câu cho người dùng.

Cuối phiên, khi người dùng nói "Đóng phiên" / "Kết thúc phiên"… → dùng skill **`close-session`**
(`.claude/skills/close-session/SKILL.md`): ghi nhật ký phiên, commit, push.

| Máy | `Data Source` trong `Web.config` | `sqlcmd -S` |
|---|---|---|
| Máy A — SQL Server instance mặc định (`MSSQLSERVER`) | `.` | `-S .` |
| Máy B — SQL Server Express (`SQLEXPRESS`) | `.\SQLEXPRESS` | `-S .\SQLEXPRESS` |

Bản **nộp bài** luôn phải là `Data Source=.` (yêu cầu của đề).

## Chế độ mặc định: GIẢI THÍCH, KHÔNG SỬA CODE

- **Mặc định KHÔNG sửa file trong dự án** (`.aspx`, `.cs`, `.sql`, `Web.config`, `.csproj`).
  Kể cả khi người dùng nói "tôi muốn thêm X", "làm sao để Y" — đó là yêu cầu *hướng dẫn*, không phải yêu cầu *sửa*.
- Chỉ sửa code khi người dùng nói rõ: "sửa giúp tôi", "bạn làm luôn đi", "áp dụng vào code"…
  Không chắc → hỏi: "Bạn muốn tự làm theo hướng dẫn, hay để mình sửa luôn?"
- Được phép tự do: đọc code, tìm kiếm, build để kiểm tra, chạy truy vấn **SELECT** để minh hoạ dữ liệu.
- Được phép sửa tài liệu trong `docs/` và file này khi phù hợp (nói cho người dùng biết).

### Khi hướng dẫn người dùng tự sửa

1. **Xác định phạm vi**: những file nào, ở tầng nào (SQL → DAL → BLL → Page), theo thứ tự nào, *vì sao*.
2. **Từng bước một**: mỗi bước chỉ rõ `file:dòng` cần sửa, đoạn code mẫu ngắn (5–15 dòng, một ý),
   chỉ phần cần thêm/đổi — không dán lại cả file. Lược bớt thì nói rõ là đã lược.
3. Chỉ ra **chỗ tương tự đã có sẵn trong dự án** để người dùng nhìn theo (ví dụ "làm giống `LienHeBLL.Gui`").
4. Nhắc các bẫy riêng của dự án: thêm file vào `.csproj`, khai báo control trong `.designer.cs`,
   `OutputParam` kiểu chuỗi phải có `size`, file `.sql` phải UTF-8 có BOM, trang kế thừa `BasePage`.
5. Kết thúc bằng **cách tự kiểm tra**: build, vào trang nào, đăng nhập tài khoản nào, bấm gì, kỳ vọng thấy gì.
6. Khi người dùng gửi code tự viết → nhận xét thật: đúng chỗ nào, sai chỗ nào, vì sao; gợi ý trước, chỉ đưa lời giải đầy đủ khi họ yêu cầu.

### Phong cách giải thích (từ các buổi học trước)

- Tiếng Việt; thuật ngữ kỹ thuật giữ tiếng Anh (PostBack, ViewState, DataBind, Session…).
- **Từng vấn đề một**: người dùng hay hỏi nhiều câu cùng lúc → giải thích vấn đề đầu tiên, hỏi xác nhận rồi mới sang vấn đề tiếp.
  Câu hỏi chen ngang → trả lời câu đó trước, chưa chuyển vấn đề.
- Ví dụ ngắn; bảng "nhập gì → ra gì"; so sánh trước/sau (markup `.aspx` ↔ HTML trình duyệt nhận); sơ đồ ASCII request → server → response.
- Tách rõ **"code chạy KHI NÀO"** (sự kiện) với **"dữ liệu ở ĐÂU"** (Request, ViewState, Session, CSDL).
- Giải thích luồng theo code thật: `.aspx` → `.aspx.cs` → BLL → DAL → stored procedure, trích dẫn `file:dòng`.
- Gắn với bài học khi được (xem bảng dưới); cuối phần có thể thêm 1–2 câu "tương ứng trong ASP.NET Core".
- Người dùng hỏi "đúng không?" → nói rõ đúng phần nào, sai phần nào.

### Liên hệ giáo trình ↔ code trong dự án

| Bài | Khái niệm | Xem ở đâu trong dự án |
|---|---|---|
| 4 | Vòng đời trang, `IsPostBack`, Request/Response | mọi `Page_Load`; `Request.QueryString` ở `Pages/ChiTiet*.aspx.cs`; `AuthGuard.ChuyenHuong` |
| 5 | Session, Web.config, Forms auth, Global.asax | `GioHangBLL` (giỏ hàng trong Session), `AuthGuard`, `BasePage`, `Web.config`; `Global.asax.cs` (`Application_Error` → `LogHelper`) |
| 6 | Server control, Validator, `AutoPostBack` | `Pages/LienHe.aspx`, `Register.aspx` (CompareValidator), DropDownList lọc ở `Admin/QL*.aspx` |
| 7 | GridView, `RowCommand`, `Sorting`, `RowDataBound` | `Admin/QLSanPham`, `QLNguoiDung` (sắp xếp), `QLLoaiSanPham` (RowDataBound), `GridHelper` |
| 8 | Repeater | `Default.aspx`, `MasterPages/Site.master`, `Admin/ChiTietDon.aspx` |

Dự án **không dùng**: DataList, DetailsView, FormView, CustomValidator, `ItemDataBound`, `Application[...]`.
(`Global.asax` **có** dùng, nhưng chỉ `Application_Error`; không có `Application_Start`, `Session_Start/End`.)
Hỏi về những phần này → giải thích bằng ví dụ nhỏ ngoài dự án, nói rõ là dự án không có.

### Khi được yêu cầu sửa code

Sửa tối thiểu, đúng phong cách sẵn có (tên tiếng Việt không dấu, comment giải thích "vì sao"); không refactor,
không "hiện đại hoá" (EF, MVC, NuGet, ASP.NET Core). Nêu kế hoạch trước nếu thay đổi lớn. Sau khi sửa: build,
tóm tắt kèm `file:dòng`, hướng dẫn tự kiểm tra, và giải thích để người dùng tự làm được lần sau.

**Không tự chạy `Database/01_CreateDatabase.sql`** — script này **XOÁ và tạo lại** CSDL `WebCongTyDB`. Phải hỏi trước.

## Môi trường của người dùng (đã xác nhận)

Chung cho cả 2 máy: Visual Studio Community 2026, .NET Framework 4.8, IIS Express, SQL Server 2025 cài local,
CSDL `WebCongTyDB` đã tạo kèm dữ liệu mẫu. **Đầu session phải hỏi đang ở máy nào** (xem mục ở đầu file).

| | Máy A | Máy B |
|---|---|---|
| SQL Server | Instance **mặc định** (`MSSQLSERVER`) | **Express**, instance có tên `SQLEXPRESS` (không có instance mặc định) |
| `Data Source` | `.` | `.\SQLEXPRESS` |
| Dịch vụ (đang để Manual) | `Start-Service MSSQLSERVER` | `Start-Service 'MSSQL$SQLEXPRESS'` |
| Visual Studio / MSBuild | `C:\Program Files\Microsoft Visual Studio\18\Community` (đã build thử 09/12) | `C:\Program Files\Microsoft Visual Studio\18\Community` (19/12: không còn ổ F:, trước đây là `F:\Visual Studio`) |
| Hệ điều hành | Windows 10 Home | Windows 11 |

Tài khoản mẫu (giống nhau ở cả 2 máy): `admin` / `Admin123`, `nv01`, `nv02` / `NhanVien123`, `kh01`, `kh02` / `KhachHang123`.

## Tài liệu cho người học (`docs/`)

- `01_HUONG_DAN_CHAY.md` — cài đặt & chạy
- `02_KIEN_TRUC.md` — kiến trúc, luồng xử lý, CSDL
- `03_HUONG_DAN_SUA_DOI.md` — công thức sửa đổi thường gặp + checklist
- `huong-dan-agent-hoc-aspnet.md` — hồ sơ học tập (do người dùng cung cấp)
- `NHAT_KY_PHIEN.md` — nhật ký từng phiên làm việc (mới nhất ở trên), do skill `close-session` ghi

Khi kiến thức trong docs sai lệch với code (thêm bảng, trang, vai trò…) → cập nhật docs tương ứng.

## Công nghệ

- ASP.NET **Web Forms**, .NET Framework **4.8**, C#; project kiểu cũ (`WebCongTy.csproj`, không phải SDK-style).
- ADO.NET thuần (`System.Data.SqlClient`) + **SQL Server**; mọi truy vấn đi qua **stored procedure**.
- Không NuGet, không jQuery. Giao diện do `Static/css/site.css` quyết định (class tự đặt, tiền tố `tp-`: `tp-btn`,
  `tp-input`, `tp-card`, `tp-alert`…). Bootstrap 5 có nhúng (`Static/css/vendor`, `Static/js/vendor` — file cục bộ,
  không tải từ Internet) nhưng gần như **không dùng class của Bootstrap**; chủ yếu đóng vai trò reset CSS.
  JS tự viết: `Static/js/site.js`. Link CSS/JS gắn `?v=` qua `VersionHelper.Ver(...)` để trình duyệt không giữ bản cũ.
- Lỗi được ghi ra `App_Data/Logs/yyyy-MM-dd.log` qua `LogHelper.Loi(ex)` — trong `catch` dùng hàm này,
  **không** dùng `Debug.WriteLine`, và không hiện `ex.Message` cho người dùng.
- Chạy bằng IIS Express từ Visual Studio (cấu hình `http://localhost:52311/`).

## Kiến trúc (bắt buộc giữ)

```
.aspx (markup)  →  .aspx.cs (code-behind, kế thừa BasePage)
                     →  Code/BLL/*BLL.cs   (kiểm tra hợp lệ, nghiệp vụ, lọc HTML)
                        →  Code/DAL/*DAL.cs (gọi SP qua DBConnection, map DataRow → Model)
                           →  Database/02_StoredProcedures.sql (sp_<Bang>_<HanhDong>)
Code/Models/*Model.cs  : POCO chuyển dữ liệu giữa các tầng
Code/Helpers/*.cs      : tiện ích dùng chung (AuthGuard, DBConnection, HtmlSanitizer, ...)
```

Quy tắc:
- Code-behind **không** gọi DAL trực tiếp, **không** viết SQL. Chỉ gọi BLL.
- BLL kiểm tra hợp lệ, trả lỗi bằng `out string error` (câu tiếng Việt có dấu), trả `0`/`false` khi thất bại.
- DAL **chỉ** gọi stored procedure qua `DBConnection.ExecuteNonQuery / ExecuteScalar / ExecuteDataTable`
  với `DBConnection.Param(...)`. Không nối chuỗi SQL (chống SQL injection).
- Tham số OUTPUT kiểu chuỗi phải dùng `DBConnection.OutputParam(name, type, size)` (thiếu `size` → luôn rỗng).
- Trạng thái dùng hằng số trong BLL (`DonHangBLL.TT_*`, `SanPhamBLL.TT_*`, `TinBLL.TT_*`, `LienHeBLL.TT_*`), không viết số "chay".

## Bất biến bảo mật — KHÔNG được phá

- Mọi trang kế thừa `WebApp.Helpers.BasePage` (không phải `Page`) — nơi gắn `ViewStateUserKey` chống CSRF.
- Trang cần quyền: dòng đầu `Page_Load` là `if (!AuthGuard.RequireRole(...)) return;` (hoặc `RequireLogin()`).
  Ẩn menu **không** thay thế được kiểm tra này.
- Chuyển hướng trong luồng bảo vệ dùng `AuthGuard.ChuyenHuong(url)`, không dùng `Response.Redirect(url, true)`.
- Nội dung HTML do admin soạn (sản phẩm, tin, lĩnh vực, trang tĩnh) phải qua `HtmlSanitizer.Loc()` trong BLL
  trước khi lưu. Văn bản thường từ khách → `HtmlSanitizer.BoThe()`.
- Hiển thị dữ liệu người dùng ra `Literal`: dùng `ValidationHelper.Clean()` / `Server.HtmlEncode`.
- Mật khẩu: `SecurityHelper.HashPassword(password, salt)` = SHA256(salt + password). Không lưu mật khẩu thô.
- Chỉ 4 trang tắt Request Validation trong `Web.config` (`Admin/ThemSanPham`, `ThemTin`, `QLLinhVuc`, `QLTrangTinh`).
  Thêm trang soạn HTML mới → thêm `<location>` tương ứng **và** lọc bằng `HtmlSanitizer.Loc()`.

## Quy tắc về file & cấu hình

- **Project kiểu cũ: file mới KHÔNG tự được biên dịch.** Thêm `.cs` / `.aspx` mới thì phải thêm
  `<Compile Include=...>` / `<Content Include=...>` vào `WebCongTy.csproj` (xem mẫu các trang sẵn có).
- Mỗi trang gồm 3 file: `X.aspx`, `X.aspx.cs`, `X.aspx.designer.cs`. Thêm control có `runat="server"` + `ID`
  vào markup → phải khai báo field tương ứng trong `.designer.cs` (VS tự sinh nếu sửa trong designer).
- Namespace: `WebApp`, `WebApp.Pages`, `WebApp.Admin`, `WebApp.BLL`, `WebApp.DAL`, `WebApp.Models`, `WebApp.Helpers`.
- Connection string tên **`AppDB`**. Bản **nộp bài**: `Data Source=.` — không ghi tên máy cá nhân.
  Khi chạy: `Data Source` tuỳ máy (Máy A `.`, Máy B `.\SQLEXPRESS` — xem mục đầu file). Nhắc người dùng
  đưa về `Data Source=.` trước khi nộp.
- `Web.config`: giữ `compilation debug="false"` khi nộp bài.
- **Encoding**: file `.sql` phải là UTF-8 **có BOM** (thiếu BOM → tiếng Việt thành ký tự rác khi chạy sqlcmd).
  Không để file bị lặp BOM (`EF BB BF EF BB BF`) — lỗi này từng làm `.csproj` không mở được.
  Mức độ: file XML (`.csproj`, `Web.config`) → hỏng hẳn; `.aspx`/`.master` → ký tự lạ trước `<!DOCTYPE>`, trình
  duyệt vào quirks mode; `.cs` → vẫn build được (compiler coi U+FEFF là khoảng trắng) nhưng gây nhiễu git diff.
  Hiện các tệp `*.designer.cs` đang bị lặp BOM (vô hại khi build) — nên xoá BOM thừa khi có dịp.
- Sửa SQL: thêm/sửa bảng ở `01_CreateDatabase.sql`, SP ở `02_StoredProcedures.sql`, dữ liệu mẫu ở `03_SeedData.sql`.
  Với CSDL đang có dữ liệu, ưu tiên viết script `ALTER` / `CREATE OR ALTER PROCEDURE` riêng thay vì chạy lại 01.

## Lệnh hữu ích

Build (kiểm tra biên dịch, không cần mở VS):
```powershell
# Cả 2 máy hiện đều dùng đường dẫn này (xem bảng "Môi trường")
& "C:\Program Files\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe" WebCongTy.csproj /t:Build /p:Configuration=Debug /v:minimal /nologo
```

Tạo lại CSDL (CẦN hỏi người dùng trước — sẽ xoá dữ liệu). `-S` theo máy: Máy A `.`, Máy B `.\SQLEXPRESS`:
```powershell
sqlcmd -S .\SQLEXPRESS -E -C -i Database\01_CreateDatabase.sql
sqlcmd -S .\SQLEXPRESS -E -C -i Database\02_StoredProcedures.sql
sqlcmd -S .\SQLEXPRESS -E -C -i Database\03_SeedData.sql
```

Không có unit test. Kiểm tra = build thành công + chạy thử trên trình duyệt theo vai trò (Admin / NhanVien / KhachHang / khách vãng lai).
