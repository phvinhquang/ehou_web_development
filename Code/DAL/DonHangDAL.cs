using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Xml.Linq;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.DAL
{
    /// <summary>
    /// Don hang, chi tiet don va nhat ky trang thai.
    /// Gop chung mot lop vi ba thu nay luon di cung nhau: khong bao gio doc
    /// chi tiet ma khong biet no thuoc don nao.
    /// </summary>
    public static class DonHangDAL
    {
        /// <summary>
        /// Dat hang. Tra ve ma don vua tao, hoac 0 neu that bai.
        ///
        /// Gio hang duoc goi xuong duoi dang XML thay vi noi chuoi. Ly do:
        /// XElement TU THOAT ky tu dac biet khi dung the va thuoc tinh, nen
        /// khong co duong nao chen du lieu la vao cau lenh. Noi chuoi kieu
        /// "sp=" + ma + ",sl=" + sl thi phai tu nho thoat, ma quen mot lan la
        /// mo mot lo SQL injection.
        /// </summary>
        public static int DatHang(DonHangModel don,
                                  IList<GioHangItemModel> gio,
                                  out string maDonHienThi, out string thongBao)
        {
            XElement xml = new XElement("gio");
            foreach (GioHangItemModel it in gio)
            {
                xml.Add(new XElement("mh",
                    new XAttribute("sp", it.MaSanPham),
                    new XAttribute("sl", it.SoLuong)));
            }

            SqlParameter pMa = DBConnection.OutputParam("@MaDonHienThi",
                                                        SqlDbType.NVarChar, 20);
            SqlParameter pTB = DBConnection.OutputParam("@ThongBao",
                                                        SqlDbType.NVarChar, 300);

            object id = DBConnection.ExecuteScalar(
                "sp_DonHang_DatHang", CommandType.StoredProcedure,
                DBConnection.Param("@MaKhachHang", don.MaKhachHang),
                DBConnection.Param("@HoTen", don.HoTen),
                DBConnection.Param("@DienThoai", don.DienThoai),
                DBConnection.Param("@Email",
                    string.IsNullOrWhiteSpace(don.Email) ? null : don.Email),
                DBConnection.Param("@DiaChiGiao", don.DiaChiGiao),
                DBConnection.Param("@GhiChu",
                    string.IsNullOrWhiteSpace(don.GhiChu) ? null : don.GhiChu),
                DBConnection.Param("@GioHang", xml.ToString()),
                pMa, pTB);

            maDonHienThi = pMa.Value == null || pMa.Value == DBNull.Value
                           ? string.Empty : pMa.Value.ToString();
            thongBao = pTB.Value == null || pTB.Value == DBNull.Value
                       ? string.Empty : pTB.Value.ToString();

            return id == null || id == DBNull.Value ? 0 : Convert.ToInt32(id);
        }

        public static bool DoiTrangThai(int maDon, byte trangThaiMoi,
                                        int nguoiThucHien, string lyDo,
                                        out string thongBao)
        {
            SqlParameter pTB = DBConnection.OutputParam("@ThongBao",
                                                        SqlDbType.NVarChar, 300);

            object n = DBConnection.ExecuteScalar(
                "sp_DonHang_DoiTrangThai", CommandType.StoredProcedure,
                DBConnection.Param("@MaDonHang", maDon),
                DBConnection.Param("@TrangThaiMoi", trangThaiMoi),
                DBConnection.Param("@NguoiThucHien", nguoiThucHien),
                DBConnection.Param("@LyDo",
                    string.IsNullOrWhiteSpace(lyDo) ? null : lyDo),
                pTB);

            thongBao = pTB.Value == null || pTB.Value == DBNull.Value
                       ? string.Empty : pTB.Value.ToString();

            return n != null && n != DBNull.Value && Convert.ToInt32(n) == 1;
        }

        public static DataTable GetPaged(int? trangThai, string tuKhoa,
                                         DateTime? tuNgay, DateTime? denNgay,
                                         int trang, int coTrang, out int tongSo)
        {
            SqlParameter pTong = DBConnection.OutputParam("@TongSo", SqlDbType.Int);

            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetPaged", CommandType.StoredProcedure,
                DBConnection.Param("@TrangThai", trangThai),
                DBConnection.Param("@TuKhoa",
                    string.IsNullOrWhiteSpace(tuKhoa) ? null : tuKhoa),
                DBConnection.Param("@TuNgay", tuNgay),
                DBConnection.Param("@DenNgay", denNgay),
                DBConnection.Param("@Trang", trang),
                DBConnection.Param("@CoTrang", coTrang),
                pTong);

            tongSo = pTong.Value == null || pTong.Value == DBNull.Value
                     ? 0 : Convert.ToInt32(pTong.Value);
            return dt;
        }

        public static DonHangModel GetById(int maDon)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetById", CommandType.StoredProcedure,
                DBConnection.Param("@MaDonHang", maDon));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        /// <summary>
        /// Tra cuu don bang ma cong khai - khong can dang nhap.
        /// Thu tuc tuong ung khong tra ve email va ghi chu day du: ai co ma
        /// don cung xem duoc, nen chi hien vua du de doi chieu.
        /// </summary>
        public static DonHangModel GetByMaHienThi(string maHienThi)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetByMaHienThi", CommandType.StoredProcedure,
                DBConnection.Param("@MaDonHienThi", maHienThi));

            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public static List<DonHangModel> GetByKhachHang(int maKhachHang)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetByKhachHang", CommandType.StoredProcedure,
                DBConnection.Param("@MaKhachHang", maKhachHang));

            List<DonHangModel> ds = new List<DonHangModel>();
            foreach (DataRow r in dt.Rows) ds.Add(Map(r));
            return ds;
        }

        public static List<ChiTietDonModel> GetChiTiet(int maDon)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetChiTiet", CommandType.StoredProcedure,
                DBConnection.Param("@MaDonHang", maDon));

            List<ChiTietDonModel> ds = new List<ChiTietDonModel>();
            foreach (DataRow r in dt.Rows)
            {
                ds.Add(new ChiTietDonModel
                {
                    MaChiTiet = Convert.ToInt32(r["MaChiTiet"]),
                    MaSanPham = Convert.ToInt32(r["MaSanPham"]),
                    TenSanPham = r["TenSanPham"].ToString(),
                    MaSKU = r["MaSKU"].ToString(),
                    DonGia = Convert.ToDecimal(r["DonGia"]),
                    SoLuong = Convert.ToInt32(r["SoLuong"]),
                    ThanhTien = Convert.ToDecimal(r["ThanhTien"]),
                    DuongDan = r["DuongDan"] == DBNull.Value
                               ? string.Empty : r["DuongDan"].ToString(),
                    AnhDaiDien = r["AnhDaiDien"] == DBNull.Value
                                 ? string.Empty : r["AnhDaiDien"].ToString()
                });
            }
            return ds;
        }

        public static List<LichSuDonModel> GetLichSu(int maDon)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "sp_DonHang_GetLichSu", CommandType.StoredProcedure,
                DBConnection.Param("@MaDonHang", maDon));

            List<LichSuDonModel> ds = new List<LichSuDonModel>();
            foreach (DataRow r in dt.Rows)
            {
                ds.Add(new LichSuDonModel
                {
                    MaLichSu = Convert.ToInt32(r["MaLichSu"]),
                    TrangThaiCu = r["TrangThaiCu"] == DBNull.Value
                                  ? (byte?)null : Convert.ToByte(r["TrangThaiCu"]),
                    TrangThaiMoi = Convert.ToByte(r["TrangThaiMoi"]),
                    ThoiGian = Convert.ToDateTime(r["ThoiGian"]),
                    TenNguoiThucHien = r["TenNguoiThucHien"] == DBNull.Value
                                       ? string.Empty
                                       : r["TenNguoiThucHien"].ToString()
                });
            }
            return ds;
        }

        private static DonHangModel Map(DataRow r)
        {
            return new DonHangModel
            {
                MaDonHang = Convert.ToInt32(r["MaDonHang"]),
                MaDonHienThi = r["MaDonHienThi"].ToString(),
                MaKhachHang = r["MaKhachHang"] == DBNull.Value
                              ? (int?)null : Convert.ToInt32(r["MaKhachHang"]),
                HoTen = r["HoTen"].ToString(),
                DienThoai = r["DienThoai"].ToString(),
                Email = Chu(r, "Email"),
                DiaChiGiao = r["DiaChiGiao"].ToString(),
                GhiChu = Chu(r, "GhiChu"),
                TongTien = Convert.ToDecimal(r["TongTien"]),
                TrangThai = Convert.ToByte(r["TrangThai"]),
                LyDoHuy = Chu(r, "LyDoHuy"),
                NgayDat = Convert.ToDateTime(r["NgayDat"]),
                NgayCapNhat = r["NgayCapNhat"] == DBNull.Value
                              ? (DateTime?)null
                              : Convert.ToDateTime(r["NgayCapNhat"]),
                SoMatHang = Co(r, "SoMatHang") ? Convert.ToInt32(r["SoMatHang"]) : 0,
                TongSoLuong = Co(r, "TongSoLuong")
                              ? Convert.ToInt32(r["TongSoLuong"]) : 0,
                TienTinhLai = Co(r, "TienTinhLai")
                              ? Convert.ToDecimal(r["TienTinhLai"]) : 0m,
                TenNguoiXuLy = Chu(r, "TenNguoiXuLy")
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
