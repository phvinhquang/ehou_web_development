using System;

namespace WebApp.Models
{
    /// <summary>Lien he va phan hoi cua khach hang.</summary>
    public class LienHeModel
    {
        public int MaLienHe { get; set; }
        public string HoTen { get; set; }
        public string Email { get; set; }
        public string DienThoai { get; set; }
        public string ChuDe { get; set; }
        public string NoiDung { get; set; }
        /// <summary>1 Moi gui, 2 Da tra loi, 3 Da dong.</summary>
        public byte TrangThai { get; set; }
        public string PhanHoi { get; set; }
        public DateTime NgayGui { get; set; }
        public DateTime? NgayTraLoi { get; set; }

        /* Do stored procedure tinh */
        public string TenNguoiXuLy { get; set; }
    }
}
