using System;
using System.Collections.Generic;
using System.Data;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Trang gioi thieu tinh. Noi dung nam trong CSDL chu khong go cung vao
    /// tep .aspx, nho vay admin sua duoc ma khong can bien dich lai du an.
    /// </summary>
    public static class TrangTinhDAL
    {
        public static List<TrangTinhModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TrangTinh_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));

            List<TrangTinhModel> ds = new List<TrangTinhModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        /// <summary>Cac trang duoc hien trong menu chan trang.</summary>
        public static List<TrangTinhModel> GetMenu()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TrangTinh_GetMenu", CommandType.StoredProcedure);

            List<TrangTinhModel> ds = new List<TrangTinhModel>();
            foreach (DataRow r in dt.Rows)
            {
                ds.Add(new TrangTinhModel
                {
                    MaTrang = Convert.ToInt32(r["MaTrang"]),
                    TieuDe = r["TieuDe"].ToString(),
                    DuongDan = r["DuongDan"].ToString()
                });
            }
            return ds;
        }

        public static TrangTinhModel GetById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TrangTinh_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaTrang", ma));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        /// <summary>Chi tra ve trang DANG KICH HOAT - dung cho trang cong khai.</summary>
        public static TrangTinhModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_TrangTinh_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static int Insert(TrangTinhModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_TrangTinh_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@TieuDe", m.TieuDe),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@HienMenu", m.HienMenu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static int Update(TrangTinhModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_TrangTinh_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaTrang", m.MaTrang),
                DBConnection.Param("@TieuDe", m.TieuDe),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@HienMenu", m.HienMenu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static int Delete(int ma)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_TrangTinh_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaTrang", ma));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        private static TrangTinhModel Map(DataRow r)
        {
            return new TrangTinhModel
            {
                MaTrang = Convert.ToInt32(r["MaTrang"]),
                TieuDe = r["TieuDe"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                NoiDung = r["NoiDung"] == DBNull.Value
                          ? string.Empty : r["NoiDung"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                HienMenu = Convert.ToBoolean(r["HienMenu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                NgayCapNhat = Convert.ToDateTime(r["NgayCapNhat"])
            };
        }
    }
}
