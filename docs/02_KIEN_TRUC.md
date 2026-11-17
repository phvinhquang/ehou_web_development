# 02 — Kiến trúc dự án

## 1. Tổng quan

Website giới thiệu công ty thiết bị điện "Tân Phát" (giả định), gồm:
- **Phần công khai**: giới thiệu, lĩnh vực hoạt động, sản phẩm, tin tức, giỏ hàng – đặt hàng, tra cứu đơn, liên hệ.
- **Khu quản trị** (`/Admin`): quản lý danh mục, sản phẩm, tin, trang tĩnh, đơn hàng, liên hệ, người dùng, báo cáo.

Công nghệ: ASP.NET Web Forms (.NET Framework 4.8) + ADO.NET + SQL Server (stored procedure).

## 2. Mô hình 3 tầng

```
 Trình duyệt
     │  HTTP
     ▼
 ┌─────────────────────────────────────────┐
 │ GIAO DIỆN   *.aspx  +  *.aspx.cs         │  hiển thị, nhận input, gọi BLL
 │             MasterPages/Site|Admin.master│  khung trang chung
 └─────────────────────────────────────────┘
     ▼
 ┌─────────────────────────────────────────┐
 │ NGHIỆP VỤ   Code/BLL/*BLL.cs             │  kiểm tra hợp lệ, quy tắc, lọc HTML
 └─────────────────────────────────────────┘
     ▼
 ┌─────────────────────────────────────────┐
 │ DỮ LIỆU     Code/DAL/*DAL.cs             │  gọi stored procedure, DataRow → Model
 │             Code/Helpers/DBConnection.cs │  mở/đóng kết nối
 └─────────────────────────────────────────┘
     ▼
 SQL Server: WebCongTyDB  (bảng, view, function, trigger, sp_*)
```

`Code/Models/*Model.cs`: lớp dữ liệu thuần (chỉ property) đi qua lại giữa các tầng.

## 3. Ví dụ luồng: khách gửi liên hệ

1. `Pages/LienHe.aspx` — form có `txtHoTen`, `txtEmail`, … và nút `btnGui`; validator phía client.
2. `Pages/LienHe.aspx.cs` → `btnGui_Click` tạo `LienHeModel`, gọi `LienHeBLL.Gui(m, out error)`.
3. `Code/BLL/LienHeBLL.cs` → `Gui`: kiểm tra họ tên, email, độ dài nội dung; `HtmlSanitizer.BoThe` bỏ thẻ HTML.
4. `Code/DAL/LienHeDAL.cs` → `Gui`: gọi `sp_LienHe_Gui` với tham số, đọc `@ThongBao` (OUTPUT).
5. `Database/02_StoredProcedures.sql` → `sp_LienHe_Gui`: chặn gửi quá 5 lần/giờ cùng IP, INSERT vào `tblLienHe`.
6. Kết quả quay ngược lên, trang hiện thông báo trong `pnlMessage`.

Mọi chức năng khác đi theo đúng khuôn này — đọc hiểu một luồng là đọc được cả dự án.

## 4. Bản đồ thư mục

| Thư mục / file | Nội dung |
|---|---|
| `Default.aspx` | Trang chủ (sản phẩm nổi bật, tin mới) |
| `Login`, `Register`, `Logout`, `Error` `.aspx` | Đăng nhập (có "ghi nhớ"), đăng ký, đăng xuất, trang lỗi |
| `Pages/` | Trang công khai: `DanhSachSanPham`, `ChiTietSanPham`, `GioHang`, `ThanhToan`, `TraCuuDon`, `DonCuaToi`, `DanhSachTin`, `ChiTietTin`, `ChiTietLinhVuc`, `TrangTinh`, `LienHe` |
| `Admin/` | Trang quản trị (bảng phân quyền bên dưới) |
| `MasterPages/` | `Site.master` (giao diện khách), `Admin.master` (giao diện quản trị) |
| `Code/BLL`, `Code/DAL`, `Code/Models` | 3 tầng như trên |
| `Code/Helpers/` | `AuthGuard` (phân quyền), `BasePage` (lớp cha mọi trang), `DBConnection`, `SecurityHelper` (băm mật khẩu), `HtmlSanitizer` (lọc HTML), `ValidationHelper`, `HienThi` (định dạng tiền / nhãn trạng thái), `GridHelper` (sắp xếp GridView), `AnhHelper` (thẻ ảnh) |
| `Database/` | 3 script SQL (tạo CSDL → SP → dữ liệu mẫu) |
| `Static/` | `css/site.css`, `images/` (nguồn ảnh: `NGUON_ANH.md`) |
| `Web.config` | Chuỗi kết nối `AppDB`, xác thực Forms, session, bảo mật |

## 5. Vai trò & phân quyền

Kiểm tra ở **server** bằng `AuthGuard.RequireRole(...)` đầu `Page_Load`.

| Trang `Admin/` | Admin | NhanVien |
|---|:-:|:-:|
| `QLDonHang`, `ChiTietDon` (xử lý đơn) | ✔ | ✔ |
| `QLLienHe` (trả lời liên hệ) | ✔ | ✔ |
| `QLSanPham`, `ThemSanPham`, `QLLoaiSanPham` | ✔ | |
| `QLTin`, `ThemTin`, `QLLinhVuc`, `QLTrangTinh` | ✔ | |
| `QLNguoiDung`, `BaoCaoBanHang` | ✔ | |

KhachHang: đặt hàng, xem `DonCuaToi`. Khách chưa đăng nhập vẫn xem sản phẩm, đặt hàng, tra cứu đơn bằng mã, gửi liên hệ.

Đăng nhập lưu vào `Session` (`UserID`, `Username`, `FullName`, `Role`). "Ghi nhớ đăng nhập" phát thêm cookie Forms
chỉ chứa username; `BasePage.KhoiPhucPhienTuVe` đọc lại vai trò từ CSDL khi session hết hạn.

## 6. Cơ sở dữ liệu `WebCongTyDB`

| Bảng | Ý nghĩa |
|---|---|
| `tblUser` | Tài khoản (hash + salt, vai trò, kích hoạt) |
| `tblLinhVuc` | Lĩnh vực hoạt động của công ty |
| `tblTrangTinh` | Trang tĩnh (giới thiệu, chính sách…) |
| `tblLoaiSanPham` | Loại sản phẩm, dạng cây (`MaLoaiCha`) |
| `tblSanPham` | Sản phẩm / dịch vụ, tồn kho, giá, trạng thái |
| `tblDonHang`, `tblChiTietDonHang` | Đơn hàng và các dòng hàng |
| `tblLichSuDon` | Nhật ký đổi trạng thái đơn |
| `tblChuyenMucTin`, `tblTin` | Chuyên mục và bài tin |
| `tblLienHe` | Liên hệ của khách + phản hồi |

Đối tượng khác: function `fn_DemSanPhamTheoLoai`, `fn_TinhTienDon`; view `vw_SanPhamChiTiet`, `vw_DonHangTongHop`,
`vw_LoaiSanPhamCay`; trigger `trg_DonHang_AfterUpdate`, `trg_LoaiSanPham_BeforeDelete`.

Stored procedure đặt tên `sp_<Đối tượng>_<Hành động>` (ví dụ `sp_SanPham_GetPaged`, `sp_DonHang_DatHang`).
`sp_DonHang_DatHang` là thủ tục quan trọng nhất: trừ tồn kho, sinh mã tra cứu, ghi lịch sử — trong một transaction.

## 7. Trạng thái (hằng số trong BLL)

| Đối tượng | Giá trị |
|---|---|
| Đơn hàng (`DonHangBLL`) | 1 Chờ xác nhận · 2 Đã xác nhận · 3 Đang giao · 4 Đã giao · 5 Đã huỷ |
| Sản phẩm (`SanPhamBLL`) | 1 Ẩn · 2 Đang bán · 3 Ngừng bán |
| Tin (`TinBLL`) | 1 Bản nháp · 2 Đã đăng |
| Liên hệ (`LienHeBLL`) | 1 Mới gửi · 2 Đã trả lời · 3 Đã đóng |

Giỏ hàng lưu trong `Session` (`GioHangBLL`), hết hạn theo session (60 phút).
