using System;

namespace WebApp.Models
{
    /// <summary>Mot dong trong don hang. Ten va gia la ANH CHUP luc dat hang.</summary>
    public class ChiTietDonModel
    {
        public int MaChiTiet { get; set; }
        public int MaSanPham { get; set; }
        /// <summary>Anh chup luc dat - khong doi khi admin sua san pham.</summary>
        public string TenSanPham { get; set; }
        /// <summary>Anh chup luc dat.</summary>
        public string MaSKU { get; set; }
        /// <summary>Anh chup luc dat - khong doi khi admin sua gia.</summary>
        public decimal DonGia { get; set; }
        public int SoLuong { get; set; }
        public decimal ThanhTien { get; set; }

        /* Lay them tu tblSanPham de hien anh va lien ket */
        public string DuongDan { get; set; }
        public string AnhDaiDien { get; set; }
    }
}
