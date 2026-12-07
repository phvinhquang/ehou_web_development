using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Tin tuc va chuyen muc tin.
    /// Gop chung mot lop vi hai thu nay luon di cung nhau: khong bao gio doc
    /// tin ma khong biet no thuoc chuyen muc nao.
    /// </summary>
    public static class TinDAL
    {
        /* ---------------- CHUYEN MUC ---------------- */

        public static List<ChuyenMucTinModel> GetChuyenMuc(bool chiKichHoat)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuyenMucTin_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));

            List<ChuyenMucTinModel> ds = new List<ChuyenMucTinModel>();
            foreach (DataRow r in dt.Rows)
            {
                ds.Add(new ChuyenMucTinModel
                {
                    MaChuyenMuc = Convert.ToInt32(r["MaChuyenMuc"]),
                    TenChuyenMuc = r["TenChuyenMuc"].ToString(),
                    DuongDan = r["DuongDan"].ToString(),
                    ThuTu = Convert.ToInt32(r["ThuTu"]),
                    KichHoat = Convert.ToBoolean(r["KichHoat"]),
                    SoTin = r.Table.Columns.Contains("SoTin")
                            ? Convert.ToInt32(r["SoTin"]) : 0
                });
            }
            return ds;
        }

        public static DataTable GetChuyenMucTable(bool chiKichHoat)
        {
            return DBConnection.ExecuteDataTable(
                "sp_ChuyenMucTin_GetAll", CommandType.StoredProcedure,
                DBConnection.Param("@ChiKichHoat", chiKichHoat));
        }

        public static ChuyenMucTinModel GetChuyenMucById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuyenMucTin_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", ma));

            if (dt.Rows.Count == 0) return null;
            DataRow r = dt.Rows[0];
            return new ChuyenMucTinModel
            {
                MaChuyenMuc = Convert.ToInt32(r["MaChuyenMuc"]),
                TenChuyenMuc = r["TenChuyenMuc"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }

        public static ChuyenMucTinModel GetChuyenMucByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_ChuyenMucTin_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            if (dt.Rows.Count == 0) return null;
            DataRow r = dt.Rows[0];
            return new ChuyenMucTinModel
            {
                MaChuyenMuc = Convert.ToInt32(r["MaChuyenMuc"]),
                TenChuyenMuc = r["TenChuyenMuc"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                ThuTu = Convert.ToInt32(r["ThuTu"]),
                KichHoat = Convert.ToBoolean(r["KichHoat"])
            };
        }

        public static int InsertChuyenMuc(ChuyenMucTinModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_ChuyenMucTin_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@TenChuyenMuc", m.TenChuyenMuc),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static int UpdateChuyenMuc(ChuyenMucTinModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_ChuyenMucTin_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", m.MaChuyenMuc),
                DBConnection.Param("@TenChuyenMuc", m.TenChuyenMuc),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@ThuTu", m.ThuTu),
                DBConnection.Param("@KichHoat", m.KichHoat));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static bool DeleteChuyenMuc(int ma, out string thongBao)
        {
            SqlParameter p = DBConnection.OutputParam("@ThongBao",
                                                     SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_ChuyenMucTin_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", ma), p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return n != null && n != DBNull.Value && Convert.ToInt32(n) == 1;
        }

        /* ---------------- TIN - KHU QUAN TRI ---------------- */

        public static DataTable GetPaged(int? maChuyenMuc, int? trangThai,
                                         string tuKhoa, int trang, int coTrang,
                                         out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_Tin_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", maChuyenMuc),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@TuKhoa",
                    string.IsNullOrWhiteSpace(tuKhoa) ? null : tuKhoa),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTong);

            tongSo = pTong.Value == null || pTong.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTong.Value);
            return dt;
        }

        public static TinModel GetById(int maTin)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_Tin_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaTin", maTin));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        /* ---------------- TIN - TRANG CONG KHAI ---------------- */

        /// <summary>Chi tin DA DANG - dieu kien nam trong stored procedure.</summary>
        public static List<TinModel> GetDaDang(int? maChuyenMuc, string tuKhoa,
                                               int trang, int coTrang,
                                               out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_Tin_GetDaDang", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", maChuyenMuc),
                DBConnection.Param("@TuKhoa",
                    string.IsNullOrWhiteSpace(tuKhoa) ? null : tuKhoa),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTong);

            tongSo = pTong.Value == null || pTong.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTong.Value);

            List<TinModel> ds = new List<TinModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        /// <summary>Chi tra ve tin DA DANG.</summary>
        public static TinModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_Tin_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static List<TinModel> GetNoiBat(int soLuong)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_Tin_GetNoiBat", CommandType.StoredProcedure,
                DBConnection.Param("@SoLuong", soLuong));

            List<TinModel> ds = new List<TinModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        /* ---------------- GHI ---------------- */

        public static int Insert(TinModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_Tin_Insert", CommandType.StoredProcedure,
                DBConnection.Param("@MaChuyenMuc", m.MaChuyenMuc),
                DBConnection.Param("@TieuDe", m.TieuDe),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@TomTat", m.TomTat),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@AnhDaiDien", m.AnhDaiDien),
                DBConnection.Param("@NoiBat", m.NoiBat),
                DBConnection.Param("@TrangThai", m.TrangThai),
                DBConnection.Param("@TacGia", m.TacGia));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        /// <summary>Khong truyen @TacGia: tac gia khong doi khi sua noi dung.</summary>
        public static int Update(TinModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_Tin_Update", CommandType.StoredProcedure,
                DBConnection.Param("@MaTin", m.MaTin),
                DBConnection.Param("@MaChuyenMuc", m.MaChuyenMuc),
                DBConnection.Param("@TieuDe", m.TieuDe),
                DBConnection.Param("@DuongDan", m.DuongDan),
                DBConnection.Param("@TomTat", m.TomTat),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@AnhDaiDien", m.AnhDaiDien),
                DBConnection.Param("@NoiBat", m.NoiBat),
                DBConnection.Param("@TrangThai", m.TrangThai));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static int Delete(int maTin)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_Tin_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaTin", maTin));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        public static void TangLuotXem(int maTin)
        {
            DBConnection.ExecuteNonQuery(
                "sp_Tin_TangLuotXem", CommandType.StoredProcedure,
                DBConnection.Param("@MaTin", maTin));
        }

        private static TinModel Map(DataRow r)
        {
            return new TinModel
            {
                MaTin = Convert.ToInt32(r["MaTin"]),
                MaChuyenMuc = Convert.ToInt32(r["MaChuyenMuc"]),
                TieuDe = r["TieuDe"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                TomTat = Chu(r, "TomTat"),
                NoiDung = Chu(r, "NoiDung"),
                AnhDaiDien = Chu(r, "AnhDaiDien"),
                NoiBat = Co(r, "NoiBat") && Convert.ToBoolean(r["NoiBat"]),
                LuotXem = Convert.ToInt32(r["LuotXem"]),
                TrangThai = Co(r, "TrangThai")
                            ? Convert.ToByte(r["TrangThai"]) : (byte)2,
                TacGia = Co(r, "TacGia") ? Convert.ToInt32(r["TacGia"]) : 0,
                NgayTao = Co(r, "NgayTao")
                          ? Convert.ToDateTime(r["NgayTao"]) : DateTime.MinValue,
                NgayDang = Co(r, "NgayDang") && r["NgayDang"] != DBNull.Value
                           ? Convert.ToDateTime(r["NgayDang"]) : (DateTime?)null,
                TenChuyenMuc = Chu(r, "TenChuyenMuc"),
                DuongDanChuyenMuc = Chu(r, "DuongDanChuyenMuc"),
                TenTacGia = Chu(r, "TenTacGia")
            };
        }

        private static bool Co(DataRow r, string cot)
        {
            return r.Table.Columns.Contains(cot);
        }

        private static string Chu(DataRow r, string cot)
        {
            if (!Co(r, cot)) return string.Empty;
            return r[cot] == DBNull.Value ? string.Empty : r[cot].ToString();
        }
    }
}
