using System;

namespace WebApp.Models
{
    /// <summary>Mot lan doi trang thai don, do trigger tu ghi.</summary>
    public class LichSuDonModel
    {
        public int MaLichSu { get; set; }
        /// <summary>NULL o dong dau tien - luc don vua duoc tao.</summary>
        public byte? TrangThaiCu { get; set; }
        public byte TrangThaiMoi { get; set; }
        public DateTime ThoiGian { get; set; }
        public string TenNguoiThucHien { get; set; }
    }
}
