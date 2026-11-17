using System;
using System.Globalization;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Cac ham dinh dang dung TRUC TIEP trong markup.
    ///
    /// VI SAO GOM VAO MOT CHO: gia tien, nhan ton kho va nhan trang thai xuat
    /// hien o rat nhieu trang - trang chu, danh sach san pham, chi tiet, gio
    /// hang, thanh toan, don hang. Neu moi trang tu dinh dang thi chi can mot
    /// trang quen tach hang nghin la con so hien khac han cac trang con lai.
    ///
    /// Namespace WebApp.Helpers duoc khai bao trong Web.config muc
    /// pages/namespaces nen markup goi thang HienThi.Tien(...) duoc, khong
    /// phai them chi thi Import vao tung tep .aspx.
    /// </summary>
    public static class HienThi
    {
        /// <summary>Dinh dang tien Viet Nam: 1.250.000 đ</summary>
        public static string Tien(object giaTri)
        {
            if (giaTri == null || giaTri == DBNull.Value) return "0 đ";

            decimal d;
            if (!decimal.TryParse(giaTri.ToString(), out d)) return "0 đ";

            return d.ToString("#,##0", CultureInfo.InvariantCulture)
                       .Replace(",", ".") + " đ";
        }

        /// <summary>
        /// Gia goc bi gach ngang, chi hien khi san pham DANG khuyen mai.
        /// Khong khuyen mai thi tra ve chuoi rong - khong de lai o trong.
        /// </summary>
        public static string GiaGoc(object giaKhuyenMai, object donGia)
        {
            if (giaKhuyenMai == null || giaKhuyenMai == DBNull.Value)
                return string.Empty;

            return "<span class=\"gia-goc\">" + Tien(donGia) + "</span>";
        }

        /// <summary>Nhan ton kho: dich vu khong co kho, hang het thi bao ro.</summary>
        public static string NhanKho(object laDichVu, object tonKho)
        {
            if (laDichVu != null && laDichVu != DBNull.Value
                && Convert.ToBoolean(laDichVu))
            {
                return "Dịch vụ – liên hệ để xếp lịch";
            }

            if (tonKho == null || tonKho == DBNull.Value) return string.Empty;

            int n = Convert.ToInt32(tonKho);
            return n <= 0 ? "Tạm hết hàng" : "Còn " + n + " sản phẩm";
        }

        /// <summary>Lop CSS cho nhan ton kho - het hang thi to do.</summary>
        public static string LopKho(object laDichVu, object tonKho)
        {
            bool dv = laDichVu != null && laDichVu != DBNull.Value
                      && Convert.ToBoolean(laDichVu);

            if (!dv && tonKho != null && tonKho != DBNull.Value
                && Convert.ToInt32(tonKho) <= 0)
            {
                return "sp-kho het";
            }
            return "sp-kho";
        }

        /// <summary>Nhan trang thai don hang, kem lop mau tuong ung.</summary>
        public static string NhanTrangThaiDon(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;

            byte tt = Convert.ToByte(trangThai);
            string lop;

            switch (tt)
            {
                case 1: lop = "nhan-cho"; break;
                case 2: lop = "nhan-xacnhan"; break;
                case 3: lop = "nhan-giao"; break;
                case 4: lop = "nhan-xong"; break;
                case 5: lop = "nhan-huy"; break;
                default: lop = "nhan-an"; break;
            }

            return "<span class=\"nhan " + lop + "\">"
                   + HttpUtility.HtmlEncode(BLL.DonHangBLL.TenTrangThai(tt))
                   + "</span>";
        }

        /// <summary>Nhan trang thai san pham.</summary>
        public static string NhanTrangThaiSanPham(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;

            byte tt = Convert.ToByte(trangThai);
            string lop = tt == 2 ? "nhan-xong" : (tt == 3 ? "nhan-huy" : "nhan-an");

            return "<span class=\"nhan " + lop + "\">"
                   + HttpUtility.HtmlEncode(BLL.SanPhamBLL.TenTrangThai(tt))
                   + "</span>";
        }

        /// <summary>Nhan trang thai lien he.</summary>
        public static string NhanTrangThaiLienHe(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;

            byte tt = Convert.ToByte(trangThai);
            string lop = tt == 1 ? "nhan-cho" : (tt == 2 ? "nhan-xong" : "nhan-an");

            return "<span class=\"nhan " + lop + "\">"
                   + HttpUtility.HtmlEncode(BLL.LienHeBLL.TenTrangThai(tt))
                   + "</span>";
        }

        /// <summary>Nhan trang thai tin tuc.</summary>
        public static string NhanTrangThaiTin(object trangThai)
        {
            if (trangThai == null || trangThai == DBNull.Value) return string.Empty;

            byte tt = Convert.ToByte(trangThai);
            string lop = tt == 2 ? "nhan-xong" : "nhan-an";

            return "<span class=\"nhan " + lop + "\">"
                   + HttpUtility.HtmlEncode(BLL.TinBLL.TenTrangThai(tt))
                   + "</span>";
        }
    }
}
