using System;
using System.Collections.Generic;
using System.Data;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>Linh vuc hoat dong cua cong ty.</summary>
    public static class LinhVucDAL
    {
        /// <param name="chiKichHoat">true thi chi lay linh vuc dang kich hoat -
        /// dung cho trang cong khai.</param>
        public static List<LinhVucModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LinhVuc_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));

            List<LinhVucModel> ds = new List<LinhVucModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        public static LinhVucModel GetById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LinhVuc_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaLinhVuc", ma));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        /// <summary>Chi tra ve linh vuc DANG KICH HOAT - dung cho trang cong khai.</summary>
        public static LinhVucModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LinhVuc_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static int Insert(LinhVucModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_LinhVuc_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@TenLinhVuc", m.TenLinhVuc),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@MoTaNgan", m.MoTaNgan),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@AnhDaiDien", m.AnhDaiDien),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static int Update(LinhVucModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_LinhVuc_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaLinhVuc", m.MaLinhVuc),
                DBConnection.Param("@TenLinhVuc", m.TenLinhVuc),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@MoTaNgan", m.MoTaNgan),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@AnhDaiDien", m.AnhDaiDien),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        /// <summary>
        /// Tra ve true neu XOA HAN, false neu linh vuc con san pham nen chi
        /// duoc tat kich hoat.
        /// </summary>
        public static bool Delete(int ma)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_LinhVuc_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaLinhVuc", ma));

            return n != null && n != DBNull.Value && Convert.ToInt32(n) == 1;
        }

        private static LinhVucModel Map(DataRow r)
        {
            return new LinhVucModel
            {
                MaLinhVuc = Convert.ToInt32(r["MaLinhVuc"]),
                TenLinhVuc = r["TenLinhVuc"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                MoTaNgan = r["MoTaNgan"] == DBNull.Value
                           ? string.Empty : r["MoTaNgan"].ToString(),
                NoiDung = r["NoiDung"] == DBNull.Value
                          ? string.Empty : r["NoiDung"].ToString(),
                AnhDaiDien = r["AnhDaiDien"] == DBNull.Value
                             ? string.Empty : r["AnhDaiDien"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                SoSanPham = r.Table.Columns.Contains("SoSanPham")
                            ? Convert.ToInt32(r["SoSanPham"]) : 0
            };
        }
    }
}
