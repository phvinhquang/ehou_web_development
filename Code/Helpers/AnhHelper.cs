using System;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Dung the img cho anh dai dien cua bai viet.
    ///
    /// VI SAO GOM VAO MOT CHO: the anh xuat hien o nam noi khac nhau (tin
    /// chinh trang chu, cot tin noi bat, luoi tin, danh sach chuyen muc, hop
    /// tin lien quan) va con o trang chi tiet lan trang in. Neu moi noi tu go
    /// mot the img thi chi can mot noi quen alt hoac quen HtmlEncode la hong.
    ///
    /// KHI KHONG CO ANH thi tra ve chuoi rong. Luc do o .news-image chi con
    /// khoi mau do CSS ve san kem ten chuyen muc, nen giao dien khong bao gio
    /// bi thung mot o trang.
    /// </summary>
    public static class AnhHelper
    {
        /// <summary>Kich thuoc that cua anh mau, dung de trinh duyet chua san
        /// cho truoc khi anh tai xong.</summary>
        public const int RONG = 1200;
        public const int CAO = 675;

        /// <summary>
        /// Tra ve the img hoan chinh, hoac chuoi rong neu bai khong co anh.
        /// </summary>
        /// <param name="anh">Duong dan tuong doi luu trong tblTin.AnhDaiDien,
        /// vi du "Static/images/gia-vang.jpg".</param>
        /// <param name="moTa">Van ban thay the, thuong la tieu de bai.</param>
        /// <param name="uuTien">Dat true CHI cho anh lon dau trang. Anh do
        /// nam trong khung nhin ngay tu dau nen phai tai som; cac anh con lai
        /// tai tre de trang mo nhanh hon.</param>
        public static string The(object anh, object moTa, bool uuTien = false)
        {
            string duongDan = anh == null ? string.Empty : anh.ToString().Trim();
            if (string.IsNullOrEmpty(duongDan)) return string.Empty;

            // Chi nhan duong dan noi bo. Neu mot ban ghi nao do chua duong dan
            // tuyet doi ra ngoai thi bo qua, khong nhung anh cua may chu la.
            if (duongDan.IndexOf("//", StringComparison.Ordinal) >= 0
                || duongDan.IndexOf(':') >= 0)
            {
                return string.Empty;
            }

            duongDan = duongDan.TrimStart('~', '/');

            string src = VirtualPathUtility.ToAbsolute("~/" + duongDan);
            string alt = HttpUtility.HtmlEncode(
                moTa == null ? string.Empty : moTa.ToString());

            return string.Format(
                "<img src=\"{0}\" alt=\"{1}\" width=\"{2}\" height=\"{3}\" "
                + "loading=\"{4}\"{5} />",
                HttpUtility.HtmlAttributeEncode(src), alt, RONG, CAO,
                uuTien ? "eager" : "lazy",
                uuTien ? " fetchpriority=\"high\"" : string.Empty);
        }
    }
}
