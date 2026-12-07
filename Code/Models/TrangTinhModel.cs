using System;

namespace WebApp.Models
{
    /// <summary>Trang gioi thieu tinh, noi dung do admin sua tren website.</summary>
    public class TrangTinhModel
    {
        public int MaTrang { get; set; }
        public string TieuDe { get; set; }
        public string DuongDan { get; set; }
        /// <summary>HTML DA QUA BO LOC danh sach trang.</summary>
        public string NoiDung { get; set; }
        public int ThuTu { get; set; }
        /// <summary>Co hien trong menu chan trang hay khong.</summary>
        public bool HienMenu { get; set; }
        public bool KichHoat { get; set; }
        public DateTime NgayCapNhat { get; set; }
    }
}
