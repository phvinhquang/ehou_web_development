using System;
using System.Collections.Generic;
using System.Data;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>Tin tuc ve hoat dong cua cong ty, va chuyen muc tin.</summary>
    public static class TinBLL
    {
        public const byte TT_BAN_NHAP = 1;
        public const byte TT_DA_DANG = 2;

        public const int CO_TRANG_MAC_DINH = 9;

        public static string TenTrangThai(byte tt)
        {
            switch (tt)
            {
                case TT_BAN_NHAP: return "Bản nháp";
                case TT_DA_DANG: return "Đã đăng";
                default: return "Không rõ";
            }
        }

        /* ---------------- CHUYEN MUC ---------------- */

        public static List<ChuyenMucTinModel> GetChuyenMuc(bool chiKichHoat)
        {
            return TinDAL.GetChuyenMuc(chiKichHoat);
        }

        public static DataTable GetChuyenMucTable(bool chiKichHoat)
        {
            return TinDAL.GetChuyenMucTable(chiKichHoat);
        }

        public static ChuyenMucTinModel GetChuyenMucById(int ma)
        {
            return ma <= 0 ? null : TinDAL.GetChuyenMucById(ma);
        }

        public static ChuyenMucTinModel GetChuyenMucByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : TinDAL.GetChuyenMucByDuongDan(duongDan.Trim());
        }

        public static int InsertChuyenMuc(ChuyenMucTinModel m, out string error)
        {
            error = string.Empty;

            if (m == null || string.IsNullOrWhiteSpace(m.TenChuyenMuc))
            {
                error = "Vui lòng nhập tên chuyên mục.";
                return 0;
            }

            m.TenChuyenMuc = ValidationHelper.Trim(m.TenChuyenMuc);
            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TenChuyenMuc : m.DuongDan);

            try
            {
                return TinDAL.InsertChuyenMuc(m);
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                error = ex.Number == 2601 || ex.Number == 2627
                        ? "Đường dẫn này đã được dùng cho chuyên mục khác."
                        : "Không lưu được chuyên mục.";
                return 0;
            }
        }

        public static bool UpdateChuyenMuc(ChuyenMucTinModel m, out string error)
        {
            error = string.Empty;

            if (m == null || m.MaChuyenMuc <= 0)
            {
                error = "Không xác định được chuyên mục.";
                return false;
            }

            if (string.IsNullOrWhiteSpace(m.TenChuyenMuc))
            {
                error = "Vui lòng nhập tên chuyên mục.";
                return false;
            }

            m.TenChuyenMuc = ValidationHelper.Trim(m.TenChuyenMuc);
            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TenChuyenMuc : m.DuongDan);

            try
            {
                return TinDAL.UpdateChuyenMuc(m) > 0;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine(ex);
                error = ex.Number == 2601 || ex.Number == 2627
                        ? "Đường dẫn này đã được dùng cho chuyên mục khác."
                        : "Không lưu được chuyên mục.";
                return false;
            }
        }

        public static bool DeleteChuyenMuc(int ma, out string error)
        {
            error = string.Empty;
            if (ma <= 0)
            {
                error = "Không xác định được chuyên mục.";
                return false;
            }

            string tb;
            bool ok = TinDAL.DeleteChuyenMuc(ma, out tb);
            if (!ok) error = tb;
            return ok;
        }

        /* ---------------- TIN ---------------- */

        public static DataTable GetPaged(int? maChuyenMuc, int? trangThai,
                                         string tuKhoa, int trang, int coTrang,
                                         out int tongSo)
        {
            if (trang < 1) trang = 1;
            if (coTrang < 1) coTrang = 20;
            return TinDAL.GetPaged(maChuyenMuc, trangThai, tuKhoa, trang,
                                   coTrang, out tongSo);
        }

        public static TinModel GetById(int ma)
        {
            return ma <= 0 ? null : TinDAL.GetById(ma);
        }

        /// <summary>Chi tin DA DANG - dieu kien nam trong stored procedure.</summary>
        public static List<TinModel> GetDaDang(int? maChuyenMuc, string tuKhoa,
                                               int trang, int coTrang,
                                               out int tongSo)
        {
            if (trang < 1) trang = 1;
            if (coTrang < 1) coTrang = CO_TRANG_MAC_DINH;
            return TinDAL.GetDaDang(maChuyenMuc, tuKhoa, trang, coTrang,
                                    out tongSo);
        }

        public static TinModel GetByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : TinDAL.GetByDuongDan(duongDan.Trim());
        }

        public static List<TinModel> GetNoiBat(int soLuong)
        {
            return TinDAL.GetNoiBat(soLuong);
        }

        public static void TangLuotXem(int ma)
        {
            if (ma > 0) TinDAL.TangLuotXem(ma);
        }

        public static int Insert(TinModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return 0;

            ChuanBi(m);
            error = KiemTrung(m, null);
            if (error != null) return 0;

            try
            {
                return TinDAL.Insert(m);
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return 0;
            }
        }

        public static bool Update(TinModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return false;

            if (m.MaTin <= 0)
            {
                error = "Không xác định được bài viết.";
                return false;
            }

            ChuanBi(m);
            error = KiemTrung(m, m.MaTin);
            if (error != null) return false;

            try
            {
                return TinDAL.Update(m) > 0;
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
                error = "Không xác định được bài viết.";
                return false;
            }
            return TinDAL.Delete(ma) > 0;
        }

        /// <summary>
        /// Chuan bi du lieu truoc khi ghi. Viec dau tien la quan trong nhat
        /// ve an toan: loc HTML.
        /// </summary>
        private static void ChuanBi(TinModel m)
        {
            m.NoiDung = HtmlSanitizer.Loc(m.NoiDung);

            m.TieuDe = ValidationHelper.Trim(m.TieuDe);
            m.TomTat = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.TomTat));
            m.AnhDaiDien = ValidationHelper.Trim(m.AnhDaiDien);

            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TieuDe : m.DuongDan);

            if (string.IsNullOrEmpty(m.TomTat))
            {
                m.TomTat = HtmlSanitizer.RutGon(m.NoiDung, 300);
            }
        }

        private static string Validate(TinModel m)
        {
            if (m == null) return "Không có dữ liệu bài viết.";

            if (string.IsNullOrWhiteSpace(m.TieuDe))
                return "Vui lòng nhập tiêu đề bài viết.";
            if (m.TieuDe.Trim().Length > 250)
                return "Tiêu đề tối đa 250 ký tự.";

            if (m.MaChuyenMuc <= 0) return "Vui lòng chọn chuyên mục.";
            if (string.IsNullOrWhiteSpace(m.NoiDung))
                return "Vui lòng nhập nội dung bài viết.";
            if (m.TacGia <= 0) return "Không xác định được tác giả.";

            if (m.TrangThai < TT_BAN_NHAP || m.TrangThai > TT_DA_DANG)
                return "Trạng thái không hợp lệ.";

            return null;
        }

        private static string KiemTrung(TinModel m, int? boQuaMa)
        {
            /* GetByDuongDan chi tra ve tin da dang. Mot ban nhap trung duong
               dan van gay vi pham UNIQUE luc ghi, nen phai bat o day de bao
               cho ro thay vi de nem loi SQL. */
            int tong;
            foreach (TinModel x in TinDAL.GetDaDang(null, null, 1, 1000, out tong))
            {
                if (!string.Equals(x.DuongDan, m.DuongDan,
                                   StringComparison.OrdinalIgnoreCase))
                    continue;
                if (boQuaMa.HasValue && x.MaTin == boQuaMa.Value) continue;

                return "Đường dẫn \"" + m.DuongDan
                       + "\" đã được dùng cho bài viết khác.";
            }
            return null;
        }

        private static string LoiSql(System.Data.SqlClient.SqlException ex)
        {
            System.Diagnostics.Debug.WriteLine(ex);
            if (ex.Number == 2601 || ex.Number == 2627)
                return "Đường dẫn này đã được dùng cho bài viết khác.";
            return "Không lưu được bài viết. Vui lòng thử lại.";
        }
    }
}
