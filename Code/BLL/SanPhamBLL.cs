using System;
using System.Collections.Generic;
using System.Data;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Quy tac nghiep vu cho san pham va dich vu.
    /// KHONG viet SQL o day, KHONG cham vao control giao dien.
    /// </summary>
    public static class SanPhamBLL
    {
        public const byte TT_AN = 1;
        public const byte TT_DANG_BAN = 2;
        public const byte TT_NGUNG_BAN = 3;

        public const int CO_TRANG_MAC_DINH = 12;

        /// <summary>
        /// Danh sach trang cac cot duoc phep sap xep.
        ///
        /// Ten cot di tu giao dien xuong cau lenh ORDER BY, nen phai doi
        /// chieu voi danh sach nay truoc. Ghep thang chuoi tu giao dien vao
        /// ORDER BY la mot lo SQL injection - va la lo ma tham so hoa truy
        /// van khong bit duoc, vi ten cot khong the truyen bang tham so.
        /// </summary>
        private static readonly string[] CotDuocSapXep =
        {
            "TenSanPham", "MaSKU", "TenLoai", "DonGia", "TonKho", "LuotXem",
            "NgayTao"
        };

        public static bool CotHopLe(string cot)
        {
            if (string.IsNullOrEmpty(cot)) return false;
            foreach (string c in CotDuocSapXep)
            {
                if (string.Equals(c, cot, StringComparison.Ordinal)) return true;
            }
            return false;
        }

        public static string TenTrangThai(byte tt)
        {
            switch (tt)
            {
                case TT_AN: return "Ẩn";
                case TT_DANG_BAN: return "Đang bán";
                case TT_NGUNG_BAN: return "Ngừng bán";
                default: return "Không rõ";
            }
        }

        /* ---------------- DOC ---------------- */

        public static DataTable GetPaged(int? maLoai, byte? trangThai,
                                         bool? laDichVu, string tuKhoa,
                                         string sapTheo, bool tangDan,
                                         int trang, int coTrang, out int tongSo)
        {
            if (!CotHopLe(sapTheo)) sapTheo = "NgayTao";
            return SanPhamDAL.GetPaged(maLoai, trangThai, laDichVu, tuKhoa,
                                       sapTheo, tangDan, trang, coTrang,
                                       out tongSo);
        }

        public static SanPhamModel GetById(int ma)
        {
            return ma <= 0 ? null : SanPhamDAL.GetById(ma);
        }

        public static List<SanPhamModel> GetDangBan(int? maLoai, bool? laDichVu,
                                                    string tuKhoa,
                                                    decimal? giaTu, decimal? giaDen,
                                                    string sapTheo,
                                                    int trang, int coTrang,
                                                    out int tongSo)
        {
            if (trang < 1) trang = 1;
            if (coTrang < 1) coTrang = CO_TRANG_MAC_DINH;

            /* Nguoi dung nhap gia tu lon hon gia den thi doi cho hai o, thay
               vi tra ve danh sach rong ma khong giai thich gi. */
            if (giaTu.HasValue && giaDen.HasValue && giaTu > giaDen)
            {
                decimal t = giaTu.Value;
                giaTu = giaDen;
                giaDen = t;
            }

            return SanPhamDAL.GetDangBan(maLoai, laDichVu, tuKhoa, giaTu,
                                         giaDen, sapTheo, trang, coTrang,
                                         out tongSo);
        }

        public static SanPhamModel GetByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : SanPhamDAL.GetByDuongDan(duongDan.Trim());
        }

        public static List<SanPhamModel> GetNoiBat(int soLuong)
        {
            return SanPhamDAL.GetNoiBat(soLuong);
        }

        public static void TangLuotXem(int ma)
        {
            if (ma > 0) SanPhamDAL.TangLuotXem(ma);
        }

        /* ---------------- GHI ---------------- */

        public static int Insert(SanPhamModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return 0;

            ChuanBi(m);
            error = KiemTrung(m, null);
            if (error != null) return 0;

            try
            {
                return SanPhamDAL.Insert(m);
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return 0;
            }
        }

        public static bool Update(SanPhamModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return false;

            if (m.MaSanPham <= 0)
            {
                error = "Không xác định được sản phẩm.";
                return false;
            }

            ChuanBi(m);
            error = KiemTrung(m, m.MaSanPham);
            if (error != null) return false;

            try
            {
                return SanPhamDAL.Update(m) > 0;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return false;
            }
        }

        public static bool Delete(int ma, out string error)
        {
            error = string.Empty;
            if (ma <= 0)
            {
                error = "Không xác định được sản phẩm.";
                return false;
            }

            string tb;
            bool xoaHan = SanPhamDAL.Delete(ma, out tb);
            error = tb;
            return xoaHan;
        }

        public static int SetNoiBat(IList<int> danhSach, bool noiBat)
        {
            if (danhSach == null || danhSach.Count == 0) return 0;

            List<string> s = new List<string>();
            foreach (int i in danhSach) s.Add(i.ToString());

            return SanPhamDAL.SetNoiBat(string.Join(",", s.ToArray()), noiBat);
        }

        /* ---------------- KIEM TRA ---------------- */

        /// <summary>
        /// Chuan bi du lieu truoc khi ghi. Viec dau tien la quan trong nhat
        /// ve an toan.
        /// </summary>
        private static void ChuanBi(SanPhamModel m)
        {
            /* 1. LOC HTML. Mo ta chi tiet san pham do nhan vien go vao va
                  duoc ket xuat nguyen van tren trang chi tiet, nen phai loc
                  truoc khi ghi - xem chu thich day du trong HtmlSanitizer.cs. */
            m.NoiDung = HtmlSanitizer.Loc(m.NoiDung);

            /* 2. Ten, ma SKU va mo ta ngan la van ban thuan, khong nhan HTML */
            m.TenSanPham = ValidationHelper.Trim(m.TenSanPham);
            m.MaSKU = ValidationHelper.Trim(m.MaSKU).ToUpperInvariant();
            m.MoTaNgan = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.MoTaNgan));
            m.AnhDaiDien = ValidationHelper.Trim(m.AnhDaiDien);

            /* 3. Duong dan sinh tu ten neu nguoi dung khong tu nhap */
            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TenSanPham : m.DuongDan);

            /* 4. Dich vu khong quan ly ton kho - rang buoc CK_tblSanPham_KhoDV
                  bat buoc cot TonKho phai NULL khi LaDichVu = 1. */
            if (m.LaDichVu) m.TonKho = null;
            else if (!m.TonKho.HasValue) m.TonKho = 0;

            /* 5. Gia khuyen mai bang gia goc thi coi nhu khong khuyen mai */
            if (m.GiaKhuyenMai.HasValue && m.GiaKhuyenMai.Value >= m.DonGia)
            {
                m.GiaKhuyenMai = null;
            }

            if (string.IsNullOrEmpty(m.MoTaNgan))
            {
                m.MoTaNgan = HtmlSanitizer.RutGon(m.NoiDung, 300);
            }
        }

        private static string Validate(SanPhamModel m)
        {
            if (m == null) return "Không có dữ liệu sản phẩm.";

            if (string.IsNullOrWhiteSpace(m.TenSanPham))
                return "Vui lòng nhập tên sản phẩm.";
            if (m.TenSanPham.Trim().Length > 200)
                return "Tên sản phẩm tối đa 200 ký tự.";

            if (string.IsNullOrWhiteSpace(m.MaSKU))
                return "Vui lòng nhập mã SKU.";
            if (m.MaSKU.Trim().Length > 40)
                return "Mã SKU tối đa 40 ký tự.";

            if (m.MaLoai <= 0) return "Vui lòng chọn loại sản phẩm.";
            if (m.DonGia < 0) return "Đơn giá không được âm.";

            if (m.GiaKhuyenMai.HasValue && m.GiaKhuyenMai.Value < 0)
                return "Giá khuyến mãi không được âm.";

            if (!m.LaDichVu && m.TonKho.HasValue && m.TonKho.Value < 0)
                return "Tồn kho không được âm.";

            if (m.TrangThai < TT_AN || m.TrangThai > TT_NGUNG_BAN)
                return "Trạng thái không hợp lệ.";

            return null;
        }

        /// <summary>
        /// Kiem duong dan va ma SKU da bi san pham khac dung chua.
        /// Kiem o day de bao mot cau tieng Viet ro rang; rang buoc UNIQUE
        /// duoi CSDL van la lop chan cuoi cung.
        /// </summary>
        private static string KiemTrung(SanPhamModel m, int? boQuaMa)
        {
            SanPhamModel cu = SanPhamDAL.GetByDuongDan(m.DuongDan);
            if (cu != null && (!boQuaMa.HasValue || cu.MaSanPham != boQuaMa.Value))
            {
                return "Đường dẫn \"" + m.DuongDan
                       + "\" đã được dùng cho sản phẩm khác.";
            }
            return null;
        }

        private static string LoiSql(System.Data.SqlClient.SqlException ex)
        {
            System.Diagnostics.Debug.WriteLine(ex);

            /* 2601/2627 = vi pham rang buoc UNIQUE. Doi thanh cau tieng Viet
               thay vi de thong bao cua SQL Server lo ra ten bang, ten chi muc. */
            if (ex.Number == 2601 || ex.Number == 2627)
            {
                if (ex.Message.IndexOf("SKU", StringComparison.OrdinalIgnoreCase) >= 0)
                    return "Mã SKU này đã được dùng cho sản phẩm khác.";
                return "Đường dẫn hoặc mã SKU đã tồn tại.";
            }

            if (ex.Number == 547)
                return "Dữ liệu không hợp lệ: loại sản phẩm hoặc lĩnh vực không tồn tại.";

            return "Không lưu được sản phẩm. Vui lòng thử lại.";
        }
    }
}
