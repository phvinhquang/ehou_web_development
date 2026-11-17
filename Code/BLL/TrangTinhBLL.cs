using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Trang gioi thieu tinh.
    ///
    /// De bai yeu cau trang gioi thieu cong ty phai QUAN TRI DUOC, nen noi
    /// dung nam trong CSDL chu khong go cung vao tep .aspx. Nho vay admin sua
    /// duoc noi dung ngay tren website ma khong can bien dich lai du an.
    /// </summary>
    public static class TrangTinhBLL
    {
        public static List<TrangTinhModel> GetAll(bool chiKichHoat)
        {
            return TrangTinhDAL.GetAll(chiKichHoat);
        }

        public static List<TrangTinhModel> GetMenu()
        {
            return TrangTinhDAL.GetMenu();
        }

        public static TrangTinhModel GetById(int ma)
        {
            return ma <= 0 ? null : TrangTinhDAL.GetById(ma);
        }

        public static TrangTinhModel GetByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : TrangTinhDAL.GetByDuongDan(duongDan.Trim());
        }

        public static int Insert(TrangTinhModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return 0;

            ChuanBi(m);
            error = KiemTrung(m, null);
            if (error != null) return 0;

            try
            {
                return TrangTinhDAL.Insert(m);
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return 0;
            }
        }

        public static bool Update(TrangTinhModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return false;

            if (m.MaTrang <= 0)
            {
                error = "Không xác định được trang.";
                return false;
            }

            ChuanBi(m);
            error = KiemTrung(m, m.MaTrang);
            if (error != null) return false;

            try
            {
                return TrangTinhDAL.Update(m) > 0;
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
                error = "Không xác định được trang.";
                return false;
            }
            return TrangTinhDAL.Delete(ma) > 0;
        }

        private static void ChuanBi(TrangTinhModel m)
        {
            /* Toan bo noi dung trang gioi thieu la HTML do admin go vao va
               duoc ket xuat nguyen van, nen day la mot trong nhung cho bat
               buoc phai loc. */
            m.NoiDung = HtmlSanitizer.Loc(m.NoiDung);
            m.TieuDe = ValidationHelper.Trim(m.TieuDe);

            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TieuDe : m.DuongDan);
        }

        private static string Validate(TrangTinhModel m)
        {
            if (m == null) return "Không có dữ liệu trang.";

            if (string.IsNullOrWhiteSpace(m.TieuDe))
                return "Vui lòng nhập tiêu đề trang.";
            if (m.TieuDe.Trim().Length > 200)
                return "Tiêu đề tối đa 200 ký tự.";

            if (string.IsNullOrWhiteSpace(m.NoiDung))
                return "Vui lòng nhập nội dung trang.";

            return null;
        }

        private static string KiemTrung(TrangTinhModel m, int? boQuaMa)
        {
            foreach (TrangTinhModel x in TrangTinhDAL.GetAll(false))
            {
                if (!string.Equals(x.DuongDan, m.DuongDan,
                                   StringComparison.OrdinalIgnoreCase))
                    continue;
                if (boQuaMa.HasValue && x.MaTrang == boQuaMa.Value) continue;

                return "Đường dẫn \"" + m.DuongDan
                       + "\" đã được dùng cho trang khác.";
            }
            return null;
        }

        private static string LoiSql(System.Data.SqlClient.SqlException ex)
        {
            System.Diagnostics.Debug.WriteLine(ex);
            if (ex.Number == 2601 || ex.Number == 2627)
                return "Đường dẫn này đã được dùng cho trang khác.";
            return "Không lưu được trang. Vui lòng thử lại.";
        }
    }
}
