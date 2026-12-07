using System;

namespace WebApp.Models
{
    /// <summary>Tin tuc ve hoat dong cua cong ty.</summary>
    public class TinModel
    {
        public int MaTin { get; set; }
        public int MaChuyenMuc { get; set; }
        public string TieuDe { get; set; }
        public string DuongDan { get; set; }
        public string TomTat { get; set; }
        /// <summary>HTML DA QUA BO LOC danh sach trang.</summary>
        public string NoiDung { get; set; }
        public string AnhDaiDien { get; set; }
        public bool NoiBat { get; set; }
        public int LuotXem { get; set; }
        /// <summary>1 Ban nhap, 2 Da dang.</summary>
        public byte TrangThai { get; set; }
        public int TacGia { get; set; }
        public DateTime NgayTao { get; set; }
        public DateTime? NgayDang { get; set; }

        /* Do stored procedure tinh */
        public string TenChuyenMuc { get; set; }
        public string DuongDanChuyenMuc { get; set; }
        public string TenTacGia { get; set; }
    }
}
