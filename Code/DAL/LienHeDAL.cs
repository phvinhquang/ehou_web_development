using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>Lien he va phan hoi khach hang.</summary>
    public static class LienHeDAL
    {
        /// <summary>
        /// Ghi mot lien he moi. Tra ve ma lien he, hoac 0 neu bi tu choi -
        /// thu tuc chan gui qua 5 lan trong mot gio tu cung dia chi IP.
        /// </summary>
        public static int Gui(LienHeModel m, string diaChiIP, out string thongBao)
        {
            SqlParameter p = DBConnection.OutputParam("@ThongBao",
                                                     SqlDbType.NVarChar, 300);

            object id = DBConnection.ExecuteScalar(
                "sp_LienHe_Gui", CommandType.StoredProcedure,
                DBConnection.Param("@HoTen", m.HoTen),
                DBConnection.Param("@Email", m.Email),
                DBConnection.Param("@DienThoai",
                    string.IsNullOrWhiteSpace(m.DienThoai) ? null : m.DienThoai),
                DBConnection.Param("@ChuDe", m.ChuDe),
                DBConnection.Param("@NoiDung", m.NoiDung),
                DBConnection.Param("@DiaChiIP", diaChiIP),
                p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static DataTable GetPaged(int? trangThai, string tuKhoa,
                                         int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LienHe_GetPaged", CommandType.StoredProcedure,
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

        public static LienHeModel GetById(int ma)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_LienHe_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaLienHe", ma));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static bool TraLoi(int ma, string phanHoi, int nguoiXuLy,
                                  out string thongBao)
        {
            SqlParameter p = DBConnection.OutputParam("@ThongBao",
                                                     SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_LienHe_TraLoi", CommandType.StoredProcedure,
                DBConnection.Param("@MaLienHe", ma),
                DBConnection.Param("@PhanHoi", phanHoi),
                DBConnection.Param("@NguoiXuLy", nguoiXuLy),
                p);

            thongBao = p.Value == null || p.Value == DBNull.Value
                       ? string.Empty : p.Value.ToString();

            return n != null && n != DBNull.Value && Convert.ToInt32(n) > 0;
        }

        public static int DoiTrangThai(int ma, byte trangThai, int nguoiXuLy)
        {
            object n = DBConnection.ExecuteScalar(
                "sp_LienHe_DoiTrangThai", CommandType.StoredProcedure,
                DBConnection.Param("@MaLienHe", ma),
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@NguoiXuLy", nguoiXuLy));

            return n == null || n == DBNull.Value ? 0 : Convert.ToInt32(n);
        }

        private static LienHeModel Map(DataRow r)
        {
            return new LienHeModel
            {
                MaLienHe = Convert.ToInt32(r["MaLienHe"]),
                HoTen = r["HoTen"].ToString(),
                Email = r["Email"].ToString(),
                DienThoai = r["DienThoai"] == DBNull.Value
                            ? string.Empty : r["DienThoai"].ToString(),
                ChuDe = r["ChuDe"].ToString(),
                NoiDung = r["NoiDung"].ToString(),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                PhanHoi = r["PhanHoi"] == DBNull.Value
                          ? string.Empty : r["PhanHoi"].ToString(),
                NgayGui = Convert.ToDateTime(r["NgayGui"]),
                NgayTraLoi = r["NgayTraLoi"] == DBNull.Value
                             ? (DateTime?)null : Convert.ToDateTime(r["NgayTraLoi"]),
                TenNguoiXuLy = r["TenNguoiXuLy"] == DBNull.Value
                               ? string.Empty : r["TenNguoiXuLy"].ToString()
            };
        }
    }
}
