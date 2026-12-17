using System;
using System.Collections.Generic;
using System.Data;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>
    /// Loai san pham - cay cha con.
    ///
    /// De bai noi san pham "co nhieu chung loai", nen bang tu tham chieu.
    /// Cac quy tac ve cay (khong tu lam cha, chi hai cap) duoc kiem trong
    /// stored procedure de lenh den tu dau cung bi chan; lop nay chi kiem
    /// truoc de bao som va doi thong bao thanh cau doc duoc.
    /// </summary>
    public static class LoaiSanPhamBLL
    {
        public static List<LoaiSanPhamModel> GetAll(bool chiKichHoat)
        {
            return LoaiSanPhamDAL.GetAll(chiKichHoat);
        }

        public static DataTable GetAllTable(bool chiKichHoat)
        {
            return LoaiSanPhamDAL.GetAllTable(chiKichHoat);
        }

        public static DataTable ThongKe()
        {
            return LoaiSanPhamDAL.ThongKe();
        }

        /// <summary>Chi cac loai GOC - dung cho o chon loai cha.</summary>
        public static List<LoaiSanPhamModel> GetGoc()
        {
            List<LoaiSanPhamModel> ra = new List<LoaiSanPhamModel>();
            foreach (LoaiSanPhamModel x in LoaiSanPhamDAL.GetAll(false))
            {
                if (!x.MaLoaiCha.HasValue) ra.Add(x);
            }
            return ra;
        }

        public static LoaiSanPhamModel GetById(int ma)
        {
            return ma <= 0 ? null : LoaiSanPhamDAL.GetById(ma);
        }

        public static LoaiSanPhamModel GetByDuongDan(string duongDan)
        {
            return string.IsNullOrWhiteSpace(duongDan)
                   ? null : LoaiSanPhamDAL.GetByDuongDan(duongDan.Trim());
        }

        public static int Insert(LoaiSanPhamModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return 0;

            ChuanBi(m);
            error = KiemTrung(m, null);
            if (error != null) return 0;

            try
            {
                string tb;
                int ma = LoaiSanPhamDAL.Insert(m, out tb);
                if (ma <= 0) error = tb;
                else error = string.Empty;
                return ma;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                error = LoiSql(ex);
                return 0;
            }
        }

        public static bool Update(LoaiSanPhamModel m, out string error)
        {
            error = Validate(m);
            if (error != null) return false;

            if (m.MaLoai <= 0)
            {
                error = "Không xác định được loại sản phẩm.";
                return false;
            }

            /* Kiem som ngay tai day de nguoi dung nhan cau tieng Viet ro
               rang. Thu tuc duoi CSDL van kiem lai lan nua. */
            if (m.MaLoaiCha.HasValue && m.MaLoaiCha.Value == m.MaLoai)
            {
                error = "Một loại không thể là loại cha của chính nó.";
                return false;
            }

            ChuanBi(m);
            error = KiemTrung(m, m.MaLoai);
            if (error != null) return false;

            try
            {
                string tb;
                bool ok = LoaiSanPhamDAL.Update(m, out tb) > 0;
                if (!ok) error = tb;
                return ok;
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
                error = "Không xác định được loại sản phẩm.";
                return false;
            }

            try
            {
                string tb;
                bool ok = LoaiSanPhamDAL.Delete(ma, out tb);
                if (!ok) error = tb;
                return ok;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                /* Trigger trg_LoaiSanPham_BeforeDelete nem RAISERROR khi loai
                   con san pham hoac con loai con. Lay nguyen van cau do vi no
                   da duoc viet cho nguoi dung doc. */
                WebApp.Helpers.LogHelper.Loi(ex);
                error = ex.Message;
                return false;
            }
        }

        private static void ChuanBi(LoaiSanPhamModel m)
        {
            m.TenLoai = ValidationHelper.Trim(m.TenLoai);
            m.MoTa = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.MoTa));

            m.DuongDan = ValidationHelper.TaoDuongDan(
                string.IsNullOrWhiteSpace(m.DuongDan) ? m.TenLoai : m.DuongDan);

            if (m.MaLoaiCha.HasValue && m.MaLoaiCha.Value <= 0)
            {
                m.MaLoaiCha = null;
            }
        }

        private static string Validate(LoaiSanPhamModel m)
        {
            if (m == null) return "Không có dữ liệu loại sản phẩm.";

            if (string.IsNullOrWhiteSpace(m.TenLoai))
                return "Vui lòng nhập tên loại sản phẩm.";
            if (m.TenLoai.Trim().Length > 150)
                return "Tên loại tối đa 150 ký tự.";

            return null;
        }

        private static string KiemTrung(LoaiSanPhamModel m, int? boQuaMa)
        {
            foreach (LoaiSanPhamModel x in LoaiSanPhamDAL.GetAll(false))
            {
                if (!string.Equals(x.DuongDan, m.DuongDan,
                                   StringComparison.OrdinalIgnoreCase))
                    continue;
                if (boQuaMa.HasValue && x.MaLoai == boQuaMa.Value) continue;

                return "Đường dẫn \"" + m.DuongDan
                       + "\" đã được dùng cho loại khác.";
            }
            return null;
        }

        private static string LoiSql(System.Data.SqlClient.SqlException ex)
        {
            WebApp.Helpers.LogHelper.Loi(ex);
            if (ex.Number == 2601 || ex.Number == 2627)
                return "Đường dẫn này đã được dùng cho loại khác.";
            return "Không lưu được loại sản phẩm. Vui lòng thử lại.";
        }
    }
}
