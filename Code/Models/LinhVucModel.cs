using System;

namespace WebApp.Models
{
    /// <summary>Linh vuc hoat dong cua cong ty.</summary>
    public class LinhVucModel
    {
        public int MaLinhVuc { get; set; }
        public string TenLinhVuc { get; set; }
        public string DuongDan { get; set; }
        public string MoTaNgan { get; set; }
        /// <summary>HTML DA QUA BO LOC danh sach trang.</summary>
        public string NoiDung { get; set; }
        public string AnhDaiDien { get; set; }
        public int ThuTu { get; set; }
        public bool KichHoat { get; set; }
        public DateTime NgayTao { get; set; }

        /* Do stored procedure tinh */
        public int SoSanPham { get; set; }
    }
}
