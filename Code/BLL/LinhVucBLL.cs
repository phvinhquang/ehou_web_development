using System;
using System.Collections.Generic;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>Linh vuc hoat dong cua cong ty.</summary>
    public static class LinhVucBLL
    {
        public static List<LinhVucModel> GetAll(bool chiKichHoat)
        {
            return LinhVucDAL.GetAll(chiKichHoat);
        }

        public static LinhVucModel GetById(int ma)
        {
            return ma <= 0 ? null : LinhVucDAL.GetById(ma);
        }

        public static LinhVucModel GetByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : LinhVucDAL.GetByDuongDan(duongDan.Trim());
        }

        public static int Insert(LinhVucModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return 0;

            ChuanBi(m);
            error = KiemTrung(m, null);
            if (error != null) return 0;

            try
            {
                return LinhVucDAL.Insert(m);
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return 0;
            }
        }

        public static bool Update(LinhVucModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return false;

            if (m.MaLinhVuc <= 0)
            {
                error = "Không xác định được lĩnh vực.";
                return false;
            }

            ChuanBi(m);
            error = KiemTrung(m, m.MaLinhVuc);
            if (error != null) return false;

            try
            {
                return LinhVucDAL.Update(m) > 0;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return false;
            }
        }

        /// <summary>
        /// Tra ve true neu xoa han. Linh vuc con san pham thi chi bi tat kich
        /// hoat, va error noi ro dieu do de nguoi dung khong tuong la da xoa.
        /// </summary>
        public static bool Delete(int ma, out string error)
        {
            error = string.Empty;

            if (ma <= 0)
            {
                error = "Không xác định được lĩnh vực.";
                return false;
            }

            bool xoaHan = LinhVucDAL.Delete(ma);
            if (!xoaHan)
            {
                error = "Lĩnh vực đang có sản phẩm nên chỉ được tắt kích hoạt, "
                        + "không xóa hẳn.";
            }
            return xoaHan;
        }

        private static void ChuanBi(LinhVucModel m)
        {
            /* Noi dung gioi thieu duoc ket xuat nguyen van tren trang cong
               khai nen phai loc HTML truoc khi ghi. */
            m.NoiDung = HtmlSanitizer.Loc(m.NoiDung);

            m.TenLinhVuc = ValidationHelper.Trim(m.TenLinhVuc);
            m.MoTaNgan = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.MoTaNgan));
            m.AnhDaiDien = ValidationHelper.Trim(m.AnhDaiDien);

            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TenLinhVuc : m.DuongDan);

            if (string.IsNullOrEmpty(m.MoTaNgan))
            {
                m.MoTaNgan = HtmlSanitizer.RutGon(m.NoiDung, 300);
            }
        }

        private static string Validate(LinhVucModel m)
        {
            if (m == null) return "Không có dữ liệu lĩnh vực.";

            if (string.IsNullOrWhiteSpace(m.TenLinhVuc))
                return "Vui lòng nhập tên lĩnh vực.";
            if (m.TenLinhVuc.Trim().Length > 150)
                return "Tên lĩnh vực tối đa 150 ký tự.";

            return null;
        }

        private static string KiemTrung(LinhVucModel m, int? boQuaMa)
        {
            /* GetByDuongDan chi tra ve linh vuc dang kich hoat, nen phai doi
               chieu tren toan bo danh sach de bat ca truong hop trung voi mot
               linh vuc dang tat. */
            foreach (LinhVucModel x in LinhVucDAL.GetAll(false))
            {
                if (!string.Equals(x.DuongDan, m.DuongDan,
                                   StringComparison.OrdinalIgnoreCase))
                    continue;
                if (boQuaMa.HasValue && x.MaLinhVuc == boQuaMa.Value) continue;

                return "Đường dẫn \"" + m.DuongDan
                       + "\" đã được dùng cho lĩnh vực khác.";
            }
            return null;
        }

        private static string LoiSql(System.Data.SqlClient.SqlException ex)
        {
            System.Diagnostics.Debug.WriteLine(ex);
            if (ex.Number == 2601 || ex.Number == 2627)
                return "Đường dẫn này đã được dùng cho lĩnh vực khác.";
            return "Không lưu được lĩnh vực. Vui lòng thử lại.";
        }
    }
}
