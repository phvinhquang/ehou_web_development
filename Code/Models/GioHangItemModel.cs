using System;

namespace WebApp.Models
{
    /// <summary>Mot dong trong gio hang. Gio hang nam trong Session, KHONG co bang tuong ung trong CSDL.</summary>
    public class GioHangItemModel
    {
        public int MaSanPham { get; set; }
        public string TenSanPham { get; set; }
        public string MaSKU { get; set; }
        public string DuongDan { get; set; }
        public string AnhDaiDien { get; set; }
        /// <summary>Gia doc lai tu CSDL moi lan hien gio hang.</summary>
        public decimal GiaBan { get; set; }
        public int SoLuong { get; set; }
        public bool LaDichVu { get; set; }
        public int? TonKho { get; set; }

        /* Tinh trong lop, khong luu */
        public decimal ThanhTien { get; set; }
    }
}
