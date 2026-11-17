# 01 — Hướng dẫn cài đặt & chạy dự án

## 1. Yêu cầu phần mềm

| Thành phần | Bắt buộc | Ghi chú |
|---|---|---|
| Visual Studio (2019 trở lên) | Có | Cài workload **ASP.NET and web development** |
| .NET Framework 4.8 Developer Pack | Có | Thường đi kèm workload trên |
| IIS Express | Có | Đi kèm Visual Studio |
| SQL Server (Express / Developer) | Có | Instance mặc định `MSSQLSERVER` (vì chuỗi kết nối dùng `Data Source=.`) |
| SSMS hoặc `sqlcmd` | Có | Để chạy 3 script trong `Database/` |

> Dùng **SQL Server Express có tên instance** (ví dụ `.\SQLEXPRESS`)? → sửa `Data Source=.` thành `Data Source=.\SQLEXPRESS`
> trong `Web.config`, và thêm `-S .\SQLEXPRESS` khi chạy sqlcmd. **Không** đổi tên chuỗi kết nối `AppDB`.

## 2. Bật SQL Server

Dịch vụ SQL Server trên máy đang để chế độ **Manual** (không tự chạy khi khởi động máy).
Mở **PowerShell bằng quyền Administrator** rồi chạy:

```powershell
Start-Service MSSQLSERVER
```

(Hoặc: `Win + R` → `services.msc` → *SQL Server (MSSQLSERVER)* → Start. Muốn tự chạy: Startup type = Automatic.)

## 3. Tạo cơ sở dữ liệu

Chạy **đúng thứ tự** (từ thư mục gốc dự án):

```powershell
sqlcmd -S . -E -C -i Database\01_CreateDatabase.sql
sqlcmd -S . -E -C -i Database\02_StoredProcedures.sql
sqlcmd -S . -E -C -i Database\03_SeedData.sql
```

| Script | Làm gì |
|---|---|
| `01_CreateDatabase.sql` | **XOÁ** `WebCongTyDB` nếu có, tạo lại bảng, khoá, chỉ mục, function, view, trigger |
| `02_StoredProcedures.sql` | Tạo toàn bộ stored procedure `sp_*` |
| `03_SeedData.sql` | Thêm dữ liệu mẫu (tài khoản, lĩnh vực, sản phẩm, tin, đơn hàng, liên hệ) |

Dùng SSMS cũng được: mở từng file → Execute (F5), theo đúng thứ tự trên.

Kiểm tra: `sqlcmd -S . -E -C -Q "SELECT Username, Role FROM WebCongTyDB.dbo.tblUser"`

## 4. Mở và chạy web

1. Mở `WebCongTy.sln` bằng Visual Studio.
2. `Build → Rebuild Solution` (Ctrl+Shift+B).
3. Nhấn **F5** (hoặc Ctrl+F5). Trình duyệt mở `http://localhost:52311/`.

## 5. Tài khoản mẫu

| Tài khoản | Vai trò | Mật khẩu |
|---|---|---|
| `admin` | Admin | `Admin123` |
| `nv01`, `nv02` | NhanVien | *chưa rõ* (xem dưới) |
| `kh01`, `kh02` | KhachHang | *chưa rõ* (xem dưới) |

Mật khẩu chỉ lưu dạng băm nên không đọc ngược được. Để thử các vai trò khác **trên máy học tập**,
có thể cho mọi tài khoản mẫu dùng chung mật khẩu `Admin123` (chép salt + hash của admin):

```sql
USE WebCongTyDB;
UPDATE u SET u.PasswordHash = a.PasswordHash, u.PasswordSalt = a.PasswordSalt
FROM tblUser u CROSS JOIN (SELECT PasswordHash, PasswordSalt FROM tblUser WHERE Username = N'admin') a
WHERE u.Username IN (N'nv01', N'nv02', N'kh01', N'kh02');
```

Hoặc đăng ký tài khoản mới ở `Register.aspx` (mặc định là KhachHang), rồi dùng admin đổi vai trò ở *Quản lý người dùng*.

## 6. Lỗi thường gặp

| Hiện tượng | Nguyên nhân / Cách xử lý |
|---|---|
| *A network-related or instance-specific error…* | SQL Server chưa chạy, hoặc sai tên instance → bước 2 / ghi chú mục 1 |
| *Cannot open database "WebCongTyDB"* | Chưa chạy script ở bước 3 |
| *Could not find stored procedure 'sp_…'* | Quên chạy `02_StoredProcedures.sql` |
| Tiếng Việt trong CSDL thành ký tự lạ | File `.sql` bị lưu mất BOM → lưu lại dạng *UTF-8 with signature* |
| VS báo *project file could not be loaded* | File `.csproj` hỏng encoding (đã từng bị lặp BOM, đã sửa) |
| Trang mới thêm báo 404 / class không tồn tại | Chưa thêm file vào `WebCongTy.csproj` → xem `03_HUONG_DAN_SUA_DOI.md` |
| Lỗi vàng có stack trace không hiện | `customErrors mode="RemoteOnly"`: chạy localhost vẫn thấy chi tiết; máy khác chỉ thấy `Error.aspx` |
