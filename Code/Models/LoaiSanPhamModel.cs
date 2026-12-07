using System;

namespace WebApp.Models
{
    /// <summary>Loai san pham - bang tu tham chieu tao cay cha con.</summary>
    public class LoaiSanPhamModel
    {
        public int MaLoai { get; set; }
        /// <summary>NULL nghia la loai goc.</summary>
        public int? MaLoaiCha { get; set; }
        public string TenLoai { get; set; }
        public string DuongDan { get; set; }
        public string MoTa { get; set; }
        public int ThuTu { get; set; }
        public bool KichHoat { get; set; }

        /* Do view vw_LoaiSanPhamCay tinh */
        public string TenLoaiCha { get; set; }
        /// <summary>Dem de quy, tinh ca san pham cua loai con.</summary>
        public int SoSanPham { get; set; }
        /// <summary>0 = loai goc, 1 = loai con. Dung de thut dong tren luoi.</summary>
        public int Cap { get; set; }
    }
}
