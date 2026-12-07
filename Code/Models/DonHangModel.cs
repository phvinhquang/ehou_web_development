using System;

namespace WebApp.Models
{
    /// <summary>Don hang. Thong tin giao hang duoc luu rieng, khong tro sang tblUser.</summary>
    public class DonHangModel
    {
        public int MaDonHang { get; set; }
        /// <summary>Ma tra cuu CONG KHAI, khong tuan tu.</summary>
        public string MaDonHienThi { get; set; }
        /// <summary>NULL = khach dat hang ma khong dang nhap.</summary>
        public int? MaKhachHang { get; set; }
        public string HoTen { get; set; }
        public string DienThoai { get; set; }
        public string Email { get; set; }
        public string DiaChiGiao { get; set; }
        public string GhiChu { get; set; }
        public decimal TongTien { get; set; }
        /// <summary>1 Cho xac nhan, 2 Da xac nhan, 3 Dang giao, 4 Da giao, 5 Da huy.</summary>
        public byte TrangThai { get; set; }
        public string LyDoHuy { get; set; }
        public DateTime NgayDat { get; set; }
        public DateTime? NgayCapNhat { get; set; }

        /* Do view vw_DonHangTongHop tinh */
        public int SoMatHang { get; set; }
        public int TongSoLuong { get; set; }
        /// <summary>Tinh lai tu bang chi tiet, de doi chieu voi TongTien.</summary>
        public decimal TienTinhLai { get; set; }
        public string TenNguoiXuLy { get; set; }
    }
}
