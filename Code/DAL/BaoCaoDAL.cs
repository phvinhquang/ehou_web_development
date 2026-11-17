using System;
using System.Data;
using WebApp.Helpers;

namespace WebApp.DAL
{
    /// <summary>
    /// Bao cao ban hang.
    ///
    /// Cac ham o day tra ve DataTable chu khong tra ve Model: du lieu bao cao
    /// la ket qua tong hop, moi bao cao mot bo cot khac nhau, nen dinh nghia
    /// mot lop Model cho tung bao cao chi lam phat sinh lop ma khong dung lai
    /// duoc o dau.
    /// </summary>
    public static class BaoCaoDAL
    {
        /// <summary>
        /// Doanh thu theo thang. Chi tinh don DA GIAO - don da huy va don
        /// chua giao khong duoc tinh la doanh thu.
        /// </summary>
        public static DataTable DoanhThuTheoThang(DateTime? tuNgay,
                                                  DateTime? denNgay)
        {
            return DBConnection.ExecuteDataTable(
                "sp_BaoCao_DoanhThuTheoThang", CommandType.StoredProcedure,
                DBConnection.Param("@TuNgay", tuNgay),
                DBConnection.Param("@DenNgay", denNgay));
        }

        public static DataTable TopSanPham(DateTime? tuNgay, DateTime? denNgay,
                                           int soLuong)
        {
            return DBConnection.ExecuteDataTable(
                "sp_BaoCao_TopSanPham", CommandType.StoredProcedure,
                DBConnection.Param("@TuNgay", tuNgay),
                DBConnection.Param("@DenNgay", denNgay),
                DBConnection.Param("@SoLuong", soLuong));
        }

        /// <summary>Cac con so tong quan cho bang dieu khien.</summary>
        public static DataRow TongQuan()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_BaoCao_TongQuan", CommandType.StoredProcedure);

            return dt.Rows.Count == 0 ? null : dt.Rows[0];
        }
    }
}
