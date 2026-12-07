using System;

namespace WebApp.Models
{
    /// <summary>San pham hoac dich vu. Phan biet bang co LaDichVu.</summary>
    public class SanPhamModel
    {
        public int MaSanPham { get; set; }
        public int MaLoai { get; set; }
        public int? MaLinhVuc { get; set; }
        public string TenSanPham { get; set; }
        public string DuongDan { get; set; }
        public string MaSKU { get; set; }
        public string MoTaNgan { get; set; }
        /// <summary>HTML DA QUA BO LOC danh sach trang.</summary>
        public string NoiDung { get; set; }
        public string AnhDaiDien { get; set; }
        public decimal DonGia { get; set; }
        /// <summary>NULL nghia la khong khuyen mai.</summary>
        public decimal? GiaKhuyenMai { get; set; }
        /// <summary>NULL voi dich vu - dich vu khong quan ly ton kho.</summary>
        public int? TonKho { get; set; }
        public bool LaDichVu { get; set; }
        public bool NoiBat { get; set; }
        /// <summary>1 An, 2 Dang ban, 3 Ngung ban.</summary>
        public byte TrangThai { get; set; }
        public int LuotXem { get; set; }
        public DateTime NgayTao { get; set; }

        /* Do view vw_SanPhamChiTiet tinh */
        /// <summary>Gia ban thuc te: co khuyen mai thi lay gia khuyen mai.</summary>
        public decimal GiaBan { get; set; }
        public string TenLoai { get; set; }
        public string DuongDanLoai { get; set; }
        public string TenLinhVuc { get; set; }
    }
}
