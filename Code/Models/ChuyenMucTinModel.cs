using System;

namespace WebApp.Models
{
    /// <summary>Chuyen muc tin tuc.</summary>
    public class ChuyenMucTinModel
    {
        public int MaChuyenMuc { get; set; }
        public string TenChuyenMuc { get; set; }
        public string DuongDan { get; set; }
        public int ThuTu { get; set; }
        public bool KichHoat { get; set; }

        /* Do stored procedure tinh */
        public int SoTin { get; set; }
    }
}
