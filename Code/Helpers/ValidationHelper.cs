using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// Kiem tra du lieu O PHIA SERVER va chong XSS khi hien thi lai.
    /// Validation control chi chay o client - tat JavaScript la qua duoc.
    /// </summary>
    public static class ValidationHelper
    {
        public static bool IsValidEmail(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s, @"^[^@\s]+@[^@\s]+\.[^@\s]+$");
        }

        public static bool IsValidPhone(string s)
        {
            return !string.IsNullOrWhiteSpace(s) && Regex.IsMatch(s, @"^0\d{9}$");
        }

        public static bool IsValidUsername(string s)
        {
            return !string.IsNullOrWhiteSpace(s)
                && Regex.IsMatch(s, @"^[a-zA-Z0-9_]{3,50}$");
        }

        /// <summary>Mat khau toi thieu 6 ky tu, co ca chu va so.</summary>
        public static bool IsStrongPassword(string s)
        {
            return !string.IsNullOrEmpty(s) && s.Length >= 6
                && Regex.IsMatch(s, @"[a-zA-Z]") && Regex.IsMatch(s, @"\d");
        }

        /// <summary>Cat khoang trang va HTML-encode. Dung khi hien thi lai du lieu nguoi dung nhap.</summary>
        public static string Clean(string s)
        {
            return string.IsNullOrEmpty(s) ? string.Empty : HttpUtility.HtmlEncode(s.Trim());
        }

        /// <summary>
        /// Doi tieu de tieng Viet thanh duong dan khong dau, vi du
        /// "Giá vàng tăng phiên thứ tư" -> "gia-vang-tang-phien-thu-tu".
        ///
        /// Cach lam: dua chuoi ve dang phan ra NFD roi bo moi dau thanh.
        /// Trong Unicode dang NFD, chu "á" duoc tach thanh "a" cong voi mot
        /// ky tu dau rieng thuoc loai NonSpacingMark, nen chi can loai bo
        /// nhung ky tu loai do la con lai chu khong dau.
        ///
        /// Chu "đ" va "Đ" PHAI doi tay truoc: chung khong phai "d" cong dau
        /// ma la mot ky tu rieng trong bang ma, nen phep phan ra NFD khong
        /// tach ra duoc.
        /// </summary>
        public static string TaoDuongDan(string s)
        {
            if (string.IsNullOrWhiteSpace(s)) return string.Empty;

            string t = s.Trim().ToLowerInvariant()
                        .Replace("đ", "d").Replace("Đ", "d");

            t = t.Normalize(NormalizationForm.FormD);

            var sb = new StringBuilder(t.Length);
            foreach (char c in t)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c)
                    == UnicodeCategory.NonSpacingMark) continue;

                if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) sb.Append(c);
                else sb.Append('-');
            }

            // Gop nhieu dau gach lien nhau va bo gach o hai dau
            string kq = Regex.Replace(sb.ToString(), "-{2,}", "-").Trim('-');
            return kq;
        }

        /// <summary>Chi cat khoang trang, dung khi ghi xuong CSDL.</summary>
        public static string Trim(string s)
        {
            return string.IsNullOrEmpty(s) ? string.Empty : s.Trim();
        }
    }
}
