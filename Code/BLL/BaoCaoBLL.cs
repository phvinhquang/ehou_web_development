using System;
using System.Data;
using WebApp.DAL;

namespace WebApp.BLL
{
    /// <summary>Bao cao ban hang.</summary>
    public static class BaoCaoBLL
    {
        /// <summary>
        /// Doanh thu theo thang. Chi tinh don DA GIAO.
        ///
        /// Don da huy va don chua giao khong duoc tinh la doanh thu: khach
        /// chua nhan hang thi tien chua chac ve, con don da huy thi khong bao
        /// gio ve.
        /// </summary>
        public static DataTable DoanhThuTheoThang(DateTime? tuNgay,
                                                  DateTime? denNgay)
        {
            SapNgay(ref tuNgay, ref denNgay);
            return BaoCaoDAL.DoanhThuTheoThang(tuNgay, denNgay);
        }

        public static DataTable TopSanPham(DateTime? tuNgay, DateTime? denNgay,
                                           int soLuong)
        {
            SapNgay(ref tuNgay, ref denNgay);
            if (soLuong < 1) soLuong = 10;
            if (soLuong > 100) soLuong = 100;
            return BaoCaoDAL.TopSanPham(tuNgay, denNgay, soLuong);
        }

        public static DataRow TongQuan()
        {
            return BaoCaoDAL.TongQuan();
        }

        /// <summary>
        /// Nguoi dung nhap tu ngay lon hon den ngay thi doi cho hai o, thay vi
        /// tra ve bao cao rong ma khong giai thich gi.
        /// </summary>
        private static void SapNgay(ref DateTime? tuNgay, ref DateTime? denNgay)
        {
            if (tuNgay.HasValue && denNgay.HasValue && tuNgay > denNgay)
            {
                DateTime t = tuNgay.Value;
                tuNgay = denNgay;
                denNgay = t;
            }
        }
    }
}
