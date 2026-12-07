# 01 — Hướng dẫn cài đặt & chạy dự án

## 1. Yêu cầu phần mềm

| Thành phần | Bắt buộc | Ghi chú |
|---|---|---|
| Visual Studio (2019 trở lên) | Có | Cài workload **ASP.NET and web development** |
| .NET Framework 4.8 Developer Pack | Có | Thường đi kèm workload trên |
| IIS Express | Có | Đi kèm Visual Studio |
| SQL Server (Express / Developer) | Có | Máy hiện tại: SQL Server 2025 **Express**, instance có tên `.\SQLEXPRESS` |
| SSMS hoặc `sqlcmd` | Có | Để chạy 3 script trong `Database/` |

> **Tên instance phải khớp giữa `Web.config` và lệnh `sqlcmd`:**
>
> | SQL Server cài kiểu | `Data Source` trong `Web.config` | `sqlcmd -S` |
> |---|---|---|
> | Instance có tên (Express) — **máy hiện tại** | `.\SQLEXPRESS` | `-S .\SQLEXPRESS` |
> | Instance mặc định (`MSSQLSERVER`) | `.` | `-S .` |
>
> **Không** đổi tên chuỗi kết nối `AppDB`. Đề yêu cầu bản **nộp bài** dùng `Data Source=.` — nhớ đổi lại trước khi nộp.

## 2. Bật SQL Server

Dịch vụ SQL Server trên máy đang để chế độ **Manual** (không tự chạy khi khởi động máy).
Mở **PowerShell bằng quyền Administrator** rồi chạy:

```powershell
Start-Service 'MSSQL$SQLEXPRESS'      # instance mặc định thì: Start-Service MSSQLSERVER
```

(Hoặc: `Win + R` → `services.msc` → *SQL Server (SQLEXPRESS)* → Start. Muốn tự chạy: Startup type = Automatic.)

## 3. Tạo cơ sở dữ liệu

Chạy **đúng thứ tự** (từ thư mục gốc dự án):

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -i Database\01_CreateDatabase.sql
sqlcmd -S .\SQLEXPRESS -E -C -i Database\02_StoredProcedures.sql
sqlcmd -S .\SQLEXPRESS -E -C -i Database\03_SeedData.sql
```

| Script | Làm gì |
|---|---|
| `01_CreateDatabase.sql` | **XOÁ** `WebCongTyDB` nếu có, tạo lại bảng, khoá, chỉ mục, function, view, trigger |
| `02_StoredProcedures.sql` | Tạo toàn bộ stored procedure `sp_*` |
| `03_SeedData.sql` | Thêm dữ liệu mẫu (tài khoản, lĩnh vực, sản phẩm, tin, đơn hàng, liên hệ) |

Dùng SSMS cũng được: mở từng file → Execute (F5), theo đúng thứ tự trên.

Kiểm tra: `sqlcmd -S .\SQLEXPRESS -E -C -Q "SELECT Username, Role FROM WebCongTyDB.dbo.tblUser"`

## 4. Mở và chạy web

1. Mở `WebCongTy.sln` bằng Visual Studio.
2. `Build → Rebuild Solution` (Ctrl+Shift+B).
3. Nhấn **F5** (hoặc Ctrl+F5). Trình duyệt mở `http://localhost:52311/`.

## 5. Tài khoản mẫu

| Tài khoản | Vai trò | Mật khẩu |
|---|---|---|
| `admin` | Admin | `Admin123` |
| `nv01`, `nv02` | NhanVien | `NhanVien123` |
| `kh01`, `kh02` | KhachHang | `KhachHang123` |

Mật khẩu phân biệt hoa/thường. CSDL chỉ lưu dạng băm (SHA256(salt + mật khẩu)); các mật khẩu trên đã được
đối chiếu lại với hash trong `03_SeedData.sql`.

- Đăng nhập **sai 5 lần trong 15 phút** → cặp (IP, tài khoản) bị khoá 15 phút (`DangNhapThrottle` trong `AuthGuard.cs`).
  Bộ đếm nằm trong bộ nhớ: dừng/chạy lại web (IIS Express) là hết khoá.
- Đổi mật khẩu: đăng nhập → menu *Đổi mật khẩu* (`Pages/DoiMatKhau.aspx`).
- Tài khoản mới: đăng ký ở `Register.aspx` (mặc định là KhachHang), rồi dùng admin đổi vai trò ở *Quản lý người dùng*.

## 6. Lỗi thường gặp

| Hiện tượng | Nguyên nhân / Cách xử lý |
|---|---|
| *A network-related or instance-specific error…* | SQL Server chưa chạy, hoặc sai tên instance → bước 2 / ghi chú mục 1 |
| *Cannot open database "WebCongTyDB"* | Chưa chạy script ở bước 3 |
| *Could not find stored procedure 'sp_…'* | Quên chạy `02_StoredProcedures.sql` |
| Tiếng Việt trong CSDL thành ký tự lạ | File `.sql` bị lưu mất BOM → lưu lại dạng *UTF-8 with signature* |
| VS báo *project file could not be loaded* | File `.csproj` hỏng encoding — bị **lặp BOM** (`EF BB BF EF BB BF`). Với file XML (`.csproj`, `Web.config`) lỗi này làm hỏng hẳn; với `.cs` thì vẫn build được |
| Trang mới thêm báo 404 / class không tồn tại | Chưa thêm file vào `WebCongTy.csproj` → xem `03_HUONG_DAN_SUA_DOI.md` |
| Lỗi vàng có stack trace không hiện | `customErrors mode="RemoteOnly"`: chạy localhost vẫn thấy chi tiết; máy khác chỉ thấy `Error.aspx` |
| Trang báo "Hệ thống đang bận…" / vào `Error.aspx`, không rõ vì sao | Xem log lỗi ở `App_Data/Logs/yyyy-MM-dd.log` (do `LogHelper` ghi; `Global.asax` bắt mọi lỗi chưa xử lý) |
| *"Bạn đã nhập sai quá nhiều lần…"* khi đăng nhập | Bị khoá do sai mật khẩu nhiều lần → chờ 15 phút hoặc dừng/chạy lại web |
| Sửa CSS/JS nhưng trình duyệt vẫn hiện cũ | Thường không xảy ra (`VersionHelper` gắn `?v=` theo thời điểm sửa file); nếu có → Ctrl+F5 |
