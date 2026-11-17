using System;
using System.Collections.Generic;
using System.Data;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Quy tac nghiep vu cho don hang.
    ///
    /// Phan chong ban vuot ton kho nam trong sp_DonHang_DatHang chu khong o
    /// day: viec do phai lam trong mot transaction co khoa, ma transaction
    /// thi thuoc ve tang CSDL. Lop nay chiu trach nhiem kiem dau vao, quyet
    /// dinh AI duoc lam gi, va doi thong bao cua thu tuc thanh cau cho nguoi
    /// dung doc.
    /// </summary>
    public static class DonHangBLL
    {
        public const byte TT_CHO_XAC_NHAN = 1;
        public const byte TT_DA_XAC_NHAN = 2;
        public const byte TT_DANG_GIAO = 3;
        public const byte TT_DA_GIAO = 4;
        public const byte TT_DA_HUY = 5;

        public const int CO_TRANG_MAC_DINH = 20;

        public static string TenTrangThai(byte tt)
        {
            switch (tt)
            {
                case TT_CHO_XAC_NHAN: return "Chờ xác nhận";
                case TT_DA_XAC_NHAN: return "Đã xác nhận";
                case TT_DANG_GIAO: return "Đang giao";
                case TT_DA_GIAO: return "Đã giao";
                case TT_DA_HUY: return "Đã hủy";
                default: return "Không rõ";
            }
        }

        /// <summary>
        /// Cac trang thai co the chuyen toi tu trang thai hien tai.
        ///
        /// Danh sach nay PHAI khop voi bang @ChoPhep trong
        /// sp_DonHang_DoiTrangThai. Giao dien dua vao day de hien nut; thu
        /// tuc van kiem lai lan nua, nen hai noi lech nhau thi thao tac bi
        /// thu tuc tu choi chu khong ghi sai du lieu.
        /// </summary>
        public static byte[] ChuyenDuocSang(byte hienTai)
        {
            switch (hienTai)
            {
                case TT_CHO_XAC_NHAN:
                    return new byte[] { TT_DA_XAC_NHAN, TT_DA_HUY };
                case TT_DA_XAC_NHAN:
                    return new byte[] { TT_DANG_GIAO, TT_DA_HUY };
                case TT_DANG_GIAO:
                    return new byte[] { TT_DA_GIAO, TT_DA_HUY };
                default:
                    return new byte[0];
            }
        }

        /// <summary>Don da giao hoac da huy thi khong con thao tac nao.</summary>
        public static bool DaKetThuc(byte tt)
        {
            return tt == TT_DA_GIAO || tt == TT_DA_HUY;
        }

        /* ---------------- DAT HANG ---------------- */

        /// <summary>
        /// Dat hang tu gio hang hien tai.
        /// Tra ve ma don vua tao, hoac 0 kem error.
        /// </summary>
        public static int DatHang(DonHangModel don, IList<GioHangItemModel> gio,
                                  out string maDonHienThi, out string error)
        {
            maDonHienThi = string.Empty;
            error = string.Empty;

            if (gio == null || gio.Count == 0)
            {
                error = "Giỏ hàng đang trống.";
                return 0;
            }

            error = ValidateThongTinGiao(don);
            if (error != null) return 0;

            don.HoTen = ValidationHelper.Trim(don.HoTen);
            don.DienThoai = ValidationHelper.Trim(don.DienThoai);
            don.Email = ValidationHelper.Trim(don.Email);
            don.DiaChiGiao = ValidationHelper.Trim(don.DiaChiGiao);

            /* Ghi chu do khach go, hien lai trong khu quan tri - bo het the
               HTML thay vi loc theo danh sach trang: o nay khong co ly do gi
               can dinh dang. */
            don.GhiChu = HtmlSanitizer.BoThe(ValidationHelper.Trim(don.GhiChu));

            try
            {
                string tb;
                int ma = DonHangDAL.DatHang(don, gio, out maDonHienThi, out tb);
                if (ma <= 0) error = tb;
                else error = string.Empty;
                return ma;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);

                /* Rang buoc CK_tblSanPham_TonKho chan ton kho am. Neu tin
                   hieu nay den duoc day nghia la co mot duong ghi khac khong
                   di qua thu tuc dat hang - van bao cho khach mot cau doc
                   duoc thay vi de lo loi SQL. */
                if (ex.Number == 547)
                {
                    error = "Số lượng đặt vượt quá tồn kho hiện tại. "
                            + "Vui lòng tải lại giỏ hàng.";
                }
                else
                {
                    error = "Không đặt được hàng. Vui lòng thử lại.";
                }
                return 0;
            }
        }

        private static string ValidateThongTinGiao(DonHangModel m)
        {
            if (m == null) return "Không có thông tin đơn hàng.";

            if (string.IsNullOrWhiteSpace(m.HoTen))
                return "Vui lòng nhập họ tên người nhận.";
            if (m.HoTen.Trim().Length > 100)
                return "Họ tên tối đa 100 ký tự.";

            if (string.IsNullOrWhiteSpace(m.DienThoai))
                return "Vui lòng nhập số điện thoại.";
            if (!ValidationHelper.IsValidPhone(m.DienThoai))
                return "Số điện thoại không hợp lệ.";

            if (!string.IsNullOrWhiteSpace(m.Email)
                && !ValidationHelper.IsValidEmail(m.Email))
                return "Email không hợp lệ.";

            if (string.IsNullOrWhiteSpace(m.DiaChiGiao))
                return "Vui lòng nhập địa chỉ giao hàng.";
            if (m.DiaChiGiao.Trim().Length > 250)
                return "Địa chỉ giao hàng tối đa 250 ký tự.";

            return null;
        }

        /* ---------------- XU LY DON ---------------- */

        /// <summary>
        /// Doi trang thai don.
        ///
        /// CSDL biet buoc chuyen nao hop le, nhung khong biet nguoi goi la
        /// ai. Phan quyet dinh AI duoc lam gi nam o day.
        /// </summary>
        public static bool DoiTrangThai(int maDon, byte trangThaiMoi,
                                        int userId, string role, string lyDo,
                                        out string error)
        {
            error = string.Empty;

            if (maDon <= 0)
            {
                error = "Không xác định được đơn hàng.";
                return false;
            }

            if (trangThaiMoi < TT_CHO_XAC_NHAN || trangThaiMoi > TT_DA_HUY)
            {
                error = "Trạng thái không hợp lệ.";
                return false;
            }

            /* Chi Admin va NhanVien duoc xu ly don. Khach hang khong duoc tu
               doi trang thai don cua chinh minh - ke ca huy: huy don phai qua
               nguoi ban de con tra lai ton kho va ghi ly do. */
            if (role != AuthGuard.RoleAdmin && role != AuthGuard.RoleNhanVien)
            {
                error = "Bạn không có quyền xử lý đơn hàng.";
                return false;
            }

            try
            {
                string tb;
                bool ok = DonHangDAL.DoiTrangThai(maDon, trangThaiMoi, userId,
                                                  lyDo, out tb);
                if (!ok) error = tb;
                return ok;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                error = "Không cập nhật được trạng thái đơn hàng.";
                return false;
            }
        }

        /* ---------------- DOC ---------------- */

        public static DataTable GetPaged(int? trangThai, string tuKhoa,
                                         DateTime? tuNgay, DateTime? denNgay,
                                         int trang, int coTrang, out int tongSo)
        {
            if (trang < 1) trang = 1;
            if (coTrang < 1) coTrang = CO_TRANG_MAC_DINH;
            return DonHangDAL.GetPaged(trangThai, tuKhoa, tuNgay, denNgay,
                                       trang, coTrang, out tongSo);
        }

        public static DonHangModel GetById(int maDon)
        {
            return maDon <= 0 ? null : DonHangDAL.GetById(maDon);
        }

        /// <summary>Tra cuu cong khai bang ma don - khong can dang nhap.</summary>
        public static DonHangModel GetByMaHienThi(string ma)
        {
            if (string.IsNullOrWhiteSpace(ma)) return null;
            return DonHangDAL.GetByMaHienThi(ma.Trim().ToUpperInvariant());
        }

        public static List<DonHangModel> GetByKhachHang(int maKhachHang)
        {
            return maKhachHang <= 0
                   ? new List<DonHangModel>()
                   : DonHangDAL.GetByKhachHang(maKhachHang);
        }

        public static List<ChiTietDonModel> GetChiTiet(int maDon)
        {
            return maDon <= 0
                   ? new List<ChiTietDonModel>()
                   : DonHangDAL.GetChiTiet(maDon);
        }

        public static List<LichSuDonModel> GetLichSu(int maDon)
        {
            return maDon <= 0
                   ? new List<LichSuDonModel>()
                   : DonHangDAL.GetLichSu(maDon);
        }

        /// <summary>
        /// Khach hang chi duoc xem don cua chinh minh; Admin va NhanVien xem
        /// duoc moi don.
        /// </summary>
        public static bool DuocXem(DonHangModel don, int userId, string role)
        {
            if (don == null) return false;
            if (role == AuthGuard.RoleAdmin || role == AuthGuard.RoleNhanVien)
                return true;
            return don.MaKhachHang.HasValue && don.MaKhachHang.Value == userId;
        }
    }
}
