# 03 — Hướng dẫn sửa đổi theo yêu cầu

Nguyên tắc chung: **sửa từ dưới lên** — CSDL → DAL → BLL → giao diện — rồi build và thử trên trình duyệt.

## A. Thêm một cột mới vào bảng (ví dụ: thêm `Fax` cho liên hệ)

1. **SQL – bảng**: thêm cột vào `CREATE TABLE tblLienHe` trong `Database/01_CreateDatabase.sql`.
   Nếu CSDL đang có dữ liệu, chạy riêng: `ALTER TABLE tblLienHe ADD Fax NVARCHAR(20) NULL;`
2. **SQL – thủ tục**: trong `02_StoredProcedures.sql`, thêm tham số `@Fax` vào `sp_LienHe_Gui` (INSERT)
   và thêm cột vào SELECT của `sp_LienHe_GetById` / `sp_LienHe_GetPaged`.
   Chạy lại phần thủ tục đó (đổi `CREATE PROCEDURE` → `CREATE OR ALTER PROCEDURE` khi chạy riêng).
3. **Model**: thêm `public string Fax { get; set; }` vào `Code/Models/LienHeModel.cs`.
4. **DAL**: thêm `DBConnection.Param("@Fax", m.Fax)` khi gọi SP; thêm dòng đọc `r["Fax"]` trong `Map()`.
5. **BLL**: kiểm tra hợp lệ (nếu cần), `ValidationHelper.Trim` / `HtmlSanitizer.BoThe`.
6. **Giao diện**: thêm `TextBox` vào `.aspx`, khai báo field trong `.aspx.designer.cs`, gán `Fax = txtFax.Text` trong `.aspx.cs`.
   Trang quản trị: thêm cột vào `GridView` / chỗ hiển thị chi tiết.
7. Build → chạy thử.

## B. Thêm một trang mới (ví dụ `Pages/HoiDap.aspx`)

1. Tạo 3 file (dễ nhất: copy một trang đơn giản như `Pages/TrangTinh.aspx*` rồi đổi tên lớp):
   - `HoiDap.aspx`: `<%@ Page ... CodeBehind="HoiDap.aspx.cs" Inherits="WebApp.Pages.HoiDap" MasterPageFile="~/MasterPages/Site.master" %>`
   - `HoiDap.aspx.cs`: `public partial class HoiDap : BasePage` (**kế thừa `BasePage`, không phải `Page`**)
   - `HoiDap.aspx.designer.cs`: khai báo các control có `ID`
2. **Thêm vào `WebCongTy.csproj`** (bắt buộc — project kiểu cũ không tự nhận file):
   ```xml
   <Compile Include="Pages\HoiDap.aspx.cs"><DependentUpon>HoiDap.aspx</DependentUpon><SubType>ASPXCodeBehind</SubType></Compile>
   <Compile Include="Pages\HoiDap.aspx.designer.cs"><DependentUpon>HoiDap.aspx</DependentUpon></Compile>
   <Content Include="Pages\HoiDap.aspx" />
   ```
   (Nếu tạo bằng *Add → New Item → Web Form* trong Visual Studio thì VS tự làm bước này.)
3. Trang cần đăng nhập/quyền: đầu `Page_Load` thêm `if (!AuthGuard.RequireRole(AuthGuard.RoleAdmin)) return;`
4. Thêm liên kết vào menu: `MasterPages/Site.master` (khách) hoặc `MasterPages/Admin.master` (quản trị).
5. Trang cho phép nhập HTML → thêm khối `<location path="...">` trong `Web.config` + lọc `HtmlSanitizer.Loc()` trong BLL.

## C. Thêm một chức năng nghiệp vụ (BLL + DAL + SP)

Khuôn mẫu (xem `LienHeBLL.Gui` / `LienHeDAL.Gui` / `sp_LienHe_Gui`):

```csharp
// BLL
public static bool LamGiDo(int ma, string x, out string error)
{
    error = string.Empty;
    if (ma <= 0) { error = "Không xác định được ..."; return false; }
    // ... kiểm tra khác ...
    string tb;
    bool ok = XxxDAL.LamGiDo(ma, x, out tb);
    if (!ok) error = tb;
    return ok;
}

// DAL
public static bool LamGiDo(int ma, string x, out string thongBao)
{
    SqlParameter p = DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300); // nhớ size!
    object n = DBConnection.ExecuteScalar("sp_Xxx_LamGiDo", CommandType.StoredProcedure,
        DBConnection.Param("@Ma", ma), DBConnection.Param("@X", x), p);
    thongBao = p.Value == null || p.Value == DBNull.Value ? string.Empty : p.Value.ToString();
    return n != null && n != DBNull.Value && Convert.ToInt32(n) > 0;
}
```

## D. Đổi giao diện

- Màu sắc, font, bố cục: `Static/css/site.css`.
- Header / menu / footer chung: `MasterPages/Site.master`; khu quản trị: `MasterPages/Admin.master`.
- Định dạng tiền, nhãn trạng thái: `Code/Helpers/HienThi.cs`.

## E. Checklist trước khi nộp / trước khi báo "xong"

- [ ] Build thành công, không lỗi.
- [ ] File mới đã có trong `WebCongTy.csproj`.
- [ ] Trang mới kế thừa `BasePage`; trang cần quyền có `AuthGuard.RequireRole`.
- [ ] Không có SQL nối chuỗi trong C#; dữ liệu đi qua stored procedure.
- [ ] Đã chạy script SQL mới trên CSDL và cập nhật luôn 3 file trong `Database/` (để máy khác tạo lại được).
- [ ] File `.sql` lưu UTF-8 có BOM; tiếng Việt hiển thị đúng.
- [ ] Đã thử bằng các vai trò liên quan (admin / nhân viên / khách hàng / chưa đăng nhập).
- [ ] `Web.config`: `debug="false"`, chuỗi kết nối tên `AppDB`, `Data Source=.`

## F. Cách nhờ Claude cho hiệu quả

Mặc định Claude **chỉ giải thích và hướng dẫn**, không tự sửa code. Ví dụ câu hỏi:

- "Giải thích luồng **đặt hàng** từ nút bấm tới CSDL" — để hiểu một chức năng.
- "Thầy yêu cầu: … — cần sửa những file nào, theo thứ tự nào?" — để lên kế hoạch.
- "Hướng dẫn tôi thêm cột X vào Y" — Claude chỉ từng bước, bạn tự gõ.
- "Tôi đã sửa xong, kiểm tra giúp" — Claude đọc code của bạn, chỉ chỗ đúng/sai.
- "Bị lỗi … , vì sao?" — Claude giải thích nguyên nhân, gợi ý cách sửa.

Muốn Claude sửa trực tiếp thì nói rõ: **"sửa luôn giúp tôi"**.
