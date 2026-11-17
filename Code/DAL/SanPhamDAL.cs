using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>San pham va dich vu do cong ty cung cap.</summary>
    public static class SanPhamDAL
    {
        /* ---------------- DOC CHO KHU QUAN TRI ---------------- */

        /// <summary>Mot trang danh sach san pham cho khu quan tri.</summary>
        public static DataTable GetPaged(int? maLoai, byte? trangThai,
                                         bool? laDichVu, string tuKhoa,
                                         string sapTheo, bool tangDan,
                                         int trang, int coTrang,
                                         out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_SanPham_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@LaDichVu", laDichVu),
                DBConnection.Param("@TuKhoa",
                    string.IsNullOrWhiteSpace(tuKhoa) ? null : tuKhoa),
                DBConnection.Param("@SapTheo",
                    string.IsNullOrEmpty(sapTheo) ? null : sapTheo),
                DBConnection.Param("@TangDan", tangDan),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTong);

            tongSo = pTong.Value == null || pTong.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTong.Value);
            return dt;
        }

        public static SanPhamModel GetById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_SanPham_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaSanPham", ma));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        /* ---------------- DOC CHO TRANG CONG KHAI ---------------- */

        /// <summary>
        /// Danh sach san pham DANG BAN. Dieu kien TrangThai = 2 nam trong
        /// chinh cau truy van cua stored procedure, nen khach sua so tren
        /// duong dan cung khong xem duoc san pham dang an.
        /// </summary>
        public static List<SanPhamModel> GetDangBan(int? maLoai, bool? laDichVu,
                                                    string tuKhoa,
                                                    decimal? giaTu, decimal? giaDen,
                                                    string sapTheo,
                                                    int trang, int coTrang,
                                                    out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_SanPham_GetDangBan", CommandType.StoredProcedure,
                DBConnection.Param("@MaLoai", maLoai),
                DBConnection.Param("@LaDichVu", laDichVu),
                DBConnection.Param("@TuKhoa",
                    string.IsNullOrWhiteSpace(tuKhoa) ? null : tuKhoa),
                DBConnection.Param("@GiaTu", giaTu),
                DBConnection.Param("@GiaDen", giaDen),
                DBConnection.Param("@SapTheo",
                    string.IsNullOrEmpty(sapTheo) ? null : sapTheo),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTong);

            tongSo = pTong.Value == null || pTong.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTong.Value);

            List<SanPhamModel> ds = new List<SanPhamModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        /// <summary>Chi tra ve san pham DANG BAN.</summary>
        public static SanPhamModel GetByDuongDan(string duongDan)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_SanPham_GetByDuongDan", CommandType.StoredProcedure,
                DBConnection.Param("@DuongDan", duongDan));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static List<SanPhamModel> GetNoiBat(int soLuong)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_SanPham_GetNoiBat", CommandType.StoredProcedure,
                DBConnection.Param("@SoLuong", soLuong));

            List<SanPhamModel> ds = new List<SanPhamModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        /* ---------------- GHI ---------------- */

        public static int Insert(SanPhamModel m)
        {
            object id = DBConnection.ExecuteScalar(
                "sp_SanPham_Insert", CommandType.StoredProcedure, ThamSo(m, false));

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static int Update(SanPhamModel m)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_SanPham_Update", CommandType.StoredProcedure, ThamSo(m, true));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        /// <summary>
        /// Bo tham so dung chung cho Insert va Update - hai thu tuc nhan cung
        /// mot danh sach cot, khac nhau duy nhat o @MaSanPham.
        /// Viet mot cho de khong the them cot vao Insert ma quen Update.
        /// </summary>
        private static SqlParameter[] ThamSo(SanPhamModel m, bool coMa)
        {
            List<SqlParameter> ps = new List<SqlParameter>();
            if (coMa) ps.Add(DBConnection.Param("@MaSanPham", m.MaSanPham));

            ps.Add(DBConnection.Param("@MaLoai", m.MaLoai));
            ps.Add(DBConnection.Param("@MaLinhVuc", m.MaLinhVuc));
            ps.Add(DBConnection.Param("@TenSanPham", m.TenSanPham));
            ps.Add(DBConnection.Param("@DuongDan", m.DuongDan));
            ps.Add(DBConnection.Param("@MaSKU", m.MaSKU));
            ps.Add(DBConnection.Param("@MoTaNgan", m.MoTaNgan));
            ps.Add(DBConnection.Param("@NoiDung", m.NoiDung));
            ps.Add(DBConnection.Param("@AnhDaiDien", m.AnhDaiDien));
            ps.Add(DBConnection.Param("@DonGia", m.DonGia));
            ps.Add(DBConnection.Param("@GiaKhuyenMai", m.GiaKhuyenMai));
            ps.Add(DBConnection.Param("@TonKho", m.TonKho));
            ps.Add(DBConnection.Param("@LaDichVu", m.LaDichVu));
            ps.Add(DBConnection.Param("@NoiBat", m.NoiBat));
            ps.Add(DBConnection.Param("@TrangThai", m.TrangThai));
            return ps.ToArray();
        }

        /// <summary>
        /// Tra ve true neu XOA HAN. San pham da nam trong don hang thi chi
        /// duoc chuyen sang Ngung ban, va thongBao noi ro dieu do.
        /// </summary>
        public static bool Delete(int ma, out string thongBao)
        {
            SqlParameter p = DBConnection.OutputParam("@ThongBao",
                                                     SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_SanPham_Delete", CommandType.StoredProcedure,
                DBConnection.Param("@MaSanPham", ma), p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return n != null && n != DBNull.Value && Convert.ToInt32(n) == 1;
        }

        public static void TangLuotXem(int ma)
        {
            DBConnection.ExecuteNonQuery(
                "sp_SanPham_TangLuotXem", CommandType.StoredProcedure,
                DBConnection.Param("@MaSanPham", ma));
        }

        public static int SetNoiBat(string danhSachMa, bool noiBat)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_SanPham_SetNoiBat", CommandType.StoredProcedure,
                DBConnection.Param("@DanhSachMa", danhSachMa),
                DBConnection.Param("@NoiBat", noiBat));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        /* ---------------- DO DU LIEU ---------------- */

        private static SanPhamModel Map(DataRow r)
        {
            return new SanPhamModel
            {
                MaSanPham = Convert.ToInt32(r["MaSanPham"]),
                MaLoai = Convert.ToInt32(r["MaLoai"]),
                MaLinhVuc = Co(r, "MaLinhVuc") && r["MaLinhVuc"] != DBNull.Value
                            ? Convert.ToInt32(r["MaLinhVuc"]) : (int?)null,
                TenSanPham = r["TenSanPham"].ToString(),
                DuongDan = r["DuongDan"].ToString(),
                MaSKU = r["MaSKU"].ToString(),
                MoTaNgan = Chu(r, "MoTaNgan"),
                NoiDung = Chu(r, "NoiDung"),
                AnhDaiDien = Chu(r, "AnhDaiDien"),
                DonGia = Convert.ToDecimal(r["DonGia"]),
                GiaKhuyenMai = r["GiaKhuyenMai"] == DBNull.Value
                               ? (decimal?)null
                               : Convert.ToDecimal(r["GiaKhuyenMai"]),
                GiaBan = Co(r, "GiaBan") ? Convert.ToDecimal(r["GiaBan"])
                                         : Convert.ToDecimal(r["DonGia"]),
                TonKho = r["TonKho"] == DBNull.Value
                         ? (int?)null : Convert.ToInt32(r["TonKho"]),
                LaDichVu = Convert.ToBoolean(r["LaDichVu"]),
                NoiBat = Convert.ToBoolean(r["NoiBat"]),
                TrangThai = Co(r, "TrangThai")
                            ? Convert.ToByte(r["TrangThai"]) : (byte)2,
                LuotXem = Convert.ToInt32(r["LuotXem"]),
                NgayTao = Convert.ToDateTime(r["NgayTao"]),
                TenLoai = Chu(r, "TenLoai"),
                DuongDanLoai = Chu(r, "DuongDanLoai"),
                TenLinhVuc = Chu(r, "TenLinhVuc")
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
