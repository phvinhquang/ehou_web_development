using System;
using System.Collections.Generic;
using System.Data;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Loai san pham. Bang tu tham chieu nen ket qua tra ve co san cot Cap
    /// de giao dien thut dong loai con.
    /// </summary>
    public static class LoaiSanPhamDAL
    {
        public static List<LoaiSanPhamModel> GetAll(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LoaiSanPham_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));

            List<LoaiSanPhamModel> ds = new List<LoaiSanPhamModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        public static DataTable GetAllTable(bool chiKichHoat)
        {
            return DBConnection.ExecuteDataTable(
                "sp_LoaiSanPham_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));
        }

        public static DataTable ThongKe()
        {
            return DBConnection.ExecuteDataTable("sp_LoaiSanPham_ThongKe", CommandType.StoredProcedure);

        }

        public static LoaiSanPhamModel GetById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LoaiSanPham_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", ma));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static LoaiSanPhamModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LoaiSanPham_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static int Insert(LoaiSanPhamModel m, out string thongBao)
        {
            System.Data.SqlClient.SqlParameter p =
                DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object id = DBConnection.ExecuteScalar(
                "sp_LoaiSanPham_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoaiCha", m.MaLoaiCha),
                DBConnection.Param("@TenLoai", m.TenLoai),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@MoTa", m.MoTa),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat),
                p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static int Update(LoaiSanPhamModel m, out string thongBao)
        {
            System.Data.SqlClient.SqlParameter p =
                DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_LoaiSanPham_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", m.MaLoai),
                DBConnection.Param("@MaLoaiCha", m.MaLoaiCha),
                DBConnection.Param("@TenLoai", m.TenLoai),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@MoTa", m.MoTa),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat),
                p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static bool Delete(int ma, out string thongBao)
        {
            System.Data.SqlClient.SqlParameter p =
                DBConnection.OutputParam("@ThongBao", SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_LoaiSanPham_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", ma), p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return n != null && n != DBNull.Value && Convert.ToInt32(n) == 1;
        }

        private static LoaiSanPhamModel Map(DataRow r)
        {
            return new LoaiSanPhamModel
            {
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                MaLoaiCha = r["MaLoaiCha"] == DBNull.Value
                            ? (int?)null : Convert.ToInt32(r["MaLoaiCha"]),
                TenLoai = r["TenLoai"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                MoTa = r["MoTa"] == DBNull.Value
                       ? string.Empty : r["MoTa"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"]),
                TenLoaiCha = r["TenLoaiCha"] == DBNull.Value
                             ? string.Empty : r["TenLoaiCha"].ToString(),
                SoSanPham = r["SoSanPham"] == DBNull.Value
                            ? 0 : Convert.ToInt32(r["SoSanPham"]),
                Cap = r.Table.Columns.Contains("Cap")
                      ? Convert.ToInt32(r["Cap"])
                      : (r["MaLoaiCha"] == DBNull.Value ? 0 : 1)
            };
        }

   
    }
}
