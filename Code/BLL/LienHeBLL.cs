using System;
using System.Data;
using System.Web;
using WebApp.DAL;
using WebApp.Helpers;
using WebApp.Models;

namespace WebApp.BLL
{
    /// <summary>Lien he va phan hoi khach hang.</summary>
    public static class LienHeBLL
    {
        public const byte TT_MOI_GUI = 1;
        public const byte TT_DA_TRA_LOI = 2;
        public const byte TT_DA_DONG = 3;

        public const int DAI_TOI_THIEU = 10;
        public const int DAI_TOI_DA = 2000;

        public static string TenTrangThai(byte tt)
        {
            switch (tt)
            {
                case TT_MOI_GUI: return "Mới gửi";
                case TT_DA_TRA_LOI: return "Đã trả lời";
                case TT_DA_DONG: return "Đã đóng";
                default: return "Không rõ";
            }
        }

        /// <summary>
        /// Gui mot lien he. Tra ve ma lien he, 0 kem error neu that bai.
        /// </summary>
        public static int Gui(LienHeModel m, out string error)
        {
            error = string.Empty;

            if (m == null)
            {
                error = "Không có nội dung liên hệ.";
                return 0;
            }

            if (string.IsNullOrWhiteSpace(m.HoTen))
            {
                error = "Vui lòng nhập họ tên.";
                return 0;
            }

            if (!ValidationHelper.IsValidEmail(m.Email))
            {
                error = "Email không hợp lệ.";
                return 0;
            }

            if (!string.IsNullOrWhiteSpace(m.DienThoai)
                && !ValidationHelper.IsValidPhone(m.DienThoai))
            {
                error = "Số điện thoại không hợp lệ.";
                return 0;
            }

            if (string.IsNullOrWhiteSpace(m.ChuDe))
            {
                error = "Vui lòng nhập chủ đề.";
                return 0;
            }

            string nd = ValidationHelper.Trim(m.NoiDung);
            if (nd.Length < DAI_TOI_THIEU)
            {
                error = "Nội dung liên hệ tối thiểu " + DAI_TOI_THIEU + " ký tự.";
                return 0;
            }
            if (nd.Length > DAI_TOI_DA)
            {
                error = "Nội dung liên hệ tối đa " + DAI_TOI_DA + " ký tự.";
                return 0;
            }

            /* Lien he la van ban thuan, KHONG nhan HTML. Khach khong co nhu
               cau dinh dang o day, nen cho phep HTML chi la mo them mot cua
               vao ma khong doi lai duoc gi. */
            m.HoTen = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.HoTen));
            m.Email = ValidationHelper.Trim(m.Email);
            m.DienThoai = ValidationHelper.Trim(m.DienThoai);
            m.ChuDe = HtmlSanitizer.BoThe(ValidationHelper.Trim(m.ChuDe));
            m.NoiDung = HtmlSanitizer.BoThe(nd);

            try
            {
                string tb;
                int ma = LienHeDAL.Gui(m, DiaChiIP(), out tb);
                if (ma <= 0) error = tb;
                return ma;
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                WebApp.Helpers.LogHelper.Loi(ex);
                error = "Không gửi được liên hệ. Vui lòng thử lại.";
                return 0;
            }
        }

        /// <summary>
        /// Dia chi IP cua nguoi gui, dung de han che gui hang loat.
        ///
        /// MAC DINH chi dung UserHostAddress. X-Forwarded-For do NGUOI GUI tu dat nen neu
        /// tin no thi doi gia tri moi lan la vuot duoc han muc. Chi tin header nay khi
        /// website chay sau mot may chu dai dien do chinh ban kiem soat va Web.config bao
        /// ro bang appSettings "TinXForwardedFor" = true (neu khong, moi nguoi dung se bi
        /// tinh chung mot IP cua may dai dien).
        /// </summary>
        private static string DiaChiIP()
        {
            HttpRequest req = HttpContext.Current.Request;

            bool tinProxy = string.Equals(
                System.Web.Configuration.WebConfigurationManager.AppSettings["TinXForwardedFor"],
                "true", StringComparison.OrdinalIgnoreCase);

            string ip = tinProxy ? req.ServerVariables["HTTP_X_FORWARDED_FOR"] : null;
            if (!string.IsNullOrWhiteSpace(ip))
            {
                /* Bien nay co the chua mot chuoi nhieu dia chi cach nhau bang
                   dau phay - dia chi dau tien la cua nguoi dung. */
                int i = ip.IndexOf(',');
                if (i > 0) ip = ip.Substring(0, i);
                ip = ip.Trim();
            }
            else
            {
                ip = req.UserHostAddress;
            }

            if (string.IsNullOrWhiteSpace(ip)) return "0.0.0.0";
            return ip.Length > 45 ? ip.Substring(0, 45) : ip;
        }

        public static DataTable GetPaged(int? trangThai, string tuKhoa,
                                         int trang, int coTrang, out int tongSo)
        {
            if (trang < 1) trang = 1;
            if (coTrang < 1) coTrang = 20;
            return LienHeDAL.GetPaged(trangThai, tuKhoa, trang, coTrang,
                                      out tongSo);
        }

        public static LienHeModel GetById(int ma)
        {
            return ma <= 0 ? null : LienHeDAL.GetById(ma);
        }

        public static bool TraLoi(int ma, string phanHoi, int nguoiXuLy,
                                  out string error)
        {
            error = string.Empty;

            if (ma <= 0)
            {
                error = "Không xác định được liên hệ.";
                return false;
            }

            string ph = ValidationHelper.Trim(phanHoi);
            if (ph.Length == 0)
            {
                error = "Vui lòng nhập nội dung phản hồi.";
                return false;
            }
            if (ph.Length > DAI_TOI_DA)
            {
                error = "Nội dung phản hồi tối đa " + DAI_TOI_DA + " ký tự.";
                return false;
            }

            string tb;
            bool ok = LienHeDAL.TraLoi(ma, HtmlSanitizer.BoThe(ph), nguoiXuLy,
                                       out tb);
            if (!ok) error = tb;
            return ok;
        }

        public static bool DoiTrangThai(int ma, byte trangThai, int nguoiXuLy,
                                        out string error)
        {
            error = string.Empty;

            if (ma <= 0)
            {
                error = "Không xác định được liên hệ.";
                return false;
            }

            if (trangThai < TT_MOI_GUI || trangThai > TT_DA_DONG)
            {
                error = "Trạng thái không hợp lệ.";
                return false;
            }

            return LienHeDAL.DoiTrangThai(ma, trangThai, nguoiXuLy) > 0;
        }
    }
}
