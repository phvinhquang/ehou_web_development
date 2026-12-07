using System;
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;

namespace WebApp.Helpers
{
    /// <summary>
    /// LOC HTML tu trinh soan thao theo DANH SACH TRANG.
    ///
    /// ------------------------------------------------------------------
    /// VI SAO LOP NAY LA PHAN AN TOAN QUAN TRONG NHAT CUA DE 1
    /// ------------------------------------------------------------------
    /// De bai yeu cau "dang tai noi dung dai, de dang dinh dang, soan thao",
    /// nghia la noi dung bai viet PHAI la HTML va trang chi tiet PHAI ket xuat
    /// HTML do NGUYEN VAN. Khong the HtmlEncode nhu moi truong hop khac, vi
    /// encode thi doc gia se thay chu "&lt;p&gt;" thay vi doan van.
    ///
    /// Do la mot lo XSS LUU TRU (stored XSS): mot bien tap vien - hoac ke
    /// chiem duoc tai khoan bien tap - chi can go
    ///     &lt;script&gt;fetch('/Admin/QLNguoiDung.aspx')...&lt;/script&gt;
    /// vao o noi dung la doan ma do chay tren trinh duyet cua MOI doc gia va
    /// cua ca quan tri vien khi ho mo bai. Nguy hiem hon XSS phan anh nhieu
    /// lan vi no nam san trong CSDL.
    ///
    /// ------------------------------------------------------------------
    /// TAI SAO DUNG DANH SACH TRANG, KHONG DUNG DANH SACH DEN
    /// ------------------------------------------------------------------
    /// Cach sai thuong gap la "xoa the script di la xong":
    ///     noiDung.Replace("&lt;script&gt;", "")
    /// Cach do that bai voi moi bien the:
    ///     &lt;SCRIPT&gt;              - khac chu hoa chu thuong
    ///     &lt;scr&lt;script&gt;ipt&gt;    - long nhau, xoa lop ngoai thi lop trong hien ra
    ///     &lt;img src=x onerror=...&gt; - khong co chu "script" nao ca
    ///     &lt;a href="javascript:..."&gt;
    ///     &lt;div style="background:url(javascript:...)"&gt;
    /// Danh sach den luon thieu mot bien the nao do. Danh sach TRANG thi
    /// nguoc lai: cai gi khong co trong danh sach thi bi loai, nen bien the
    /// moi cung khong lot.
    ///
    /// Lop nay CHI cho phep dung nhung the va thuoc tinh ma mot bai bao thuc
    /// su can. Moi thu khac bi bo the va giu lai phan van ban ben trong.
    ///
    /// ------------------------------------------------------------------
    /// GIOI HAN, ghi ro de khong ai tuong day la mot bo loc hoan chinh
    /// ------------------------------------------------------------------
    /// Day la bo loc viet bang bieu thuc chinh quy, khong phai bo phan tich
    /// cay DOM day du. O muc bai tap va voi danh sach trang chat nhu tren thi
    /// du an toan, nhung he thong that nen dung mot thu vien chuyen (vi du
    /// HtmlSanitizer cua Michael Ganss) - thu vien do dung bo phan tich HTML
    /// that nen xu ly duoc ca nhung tai lieu HTML sai cu phap.
    ///
    /// Bo loc nay la lop bao ve THU NHAT (khi ghi). Lop thu hai la thuoc tinh
    /// ValidateRequest cua ASP.NET, chi duoc tat cho DUY NHAT trang soan bai.
    /// </summary>
    public static class HtmlSanitizer
    {
        /// <summary>
        /// The duoc phep giu. Chi gom nhung the mot bai bao that su can:
        /// doan van, nhan manh, tieu de muc, danh sach, trich dan, bang, anh,
        /// lien ket. KHONG co script, iframe, object, embed, form, style.
        /// </summary>
        private static readonly HashSet<string> TheChoPhep =
            new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "p", "br", "strong", "b", "em", "i", "u", "s",
            "h2", "h3", "h4",
            "ul", "ol", "li",
            "blockquote", "figure", "figcaption",
            "table", "thead", "tbody", "tr", "th", "td",
            "a", "img",
            "sub", "sup", "hr", "span", "div"
        };

        /// <summary>
        /// Thuoc tinh duoc phep, theo TUNG THE.
        ///
        /// Khong dung mot danh sach chung cho moi the: neu cho phep "src" o
        /// khap noi thi &lt;iframe src&gt; cung lot khi ai do them iframe vao
        /// danh sach the. Rang buoc theo tung the thi moi cho phep la mot
        /// quyet dinh rieng.
        /// </summary>
        private static readonly Dictionary<string, HashSet<string>> ThuocTinhChoPhep =
            new Dictionary<string, HashSet<string>>(StringComparer.OrdinalIgnoreCase)
        {
            { "a",   new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                     { "href", "title", "target", "rel" } },
            { "img", new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                     { "src", "alt", "title", "width", "height" } },
            { "td",  new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                     { "colspan", "rowspan" } },
            { "th",  new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                     { "colspan", "rowspan", "scope" } },
        };

        /// <summary>
        /// Giao thuc duoc phep trong href va src.
        ///
        /// "javascript:" va "data:" bi loai. "data:" nguy hiem vi
        /// &lt;a href="data:text/html,&lt;script&gt;..."&gt; chay duoc ma
        /// khong can may chu nao.
        /// </summary>
        private static readonly string[] GiaoThucChoPhep =
            { "http://", "https://", "mailto:", "/", "~/", "#" };

        /// <summary>The tu dong dong, khong co the dong tuong ung.</summary>
        private static readonly HashSet<string> TheTuDong =
            new HashSet<string>(StringComparer.OrdinalIgnoreCase)
            { "br", "img", "hr" };

        /* ---- Bieu thuc chinh quy dung lai, bien dich mot lan ---- */

        // Cat bo hoan toan the va NOI DUNG BEN TRONG cua nhung the nguy hiem.
        // Phai bo ca noi dung: giu lai noi dung cua <script> nghia la in ca
        // doan ma JavaScript ra trang, du no khong chay thi cung la rac.
        private static readonly Regex TheNguyHiem = new Regex(
            @"<\s*(script|style|iframe|object|embed|form|input|button|select|"
            + @"textarea|link|meta|base|applet|frame|frameset|noscript|svg|math)"
            + @"\b[^>]*>.*?<\s*/\s*\1\s*>",
            RegexOptions.IgnoreCase | RegexOptions.Singleline | RegexOptions.Compiled);

        // The nguy hiem dang tu dong dong hoac thieu the dong
        private static readonly Regex TheNguyHiemDon = new Regex(
            @"<\s*/?\s*(script|style|iframe|object|embed|form|input|button|select|"
            + @"textarea|link|meta|base|applet|frame|frameset|noscript|svg|math)"
            + @"\b[^>]*>",
            RegexOptions.IgnoreCase | RegexOptions.Compiled);

        private static readonly Regex ChuThichHtml = new Regex(
            @"<!--.*?-->",
            RegexOptions.Singleline | RegexOptions.Compiled);

        // Mot the bat ky: nhom 1 = dau gach cheo dong, nhom 2 = ten the,
        // nhom 3 = phan thuoc tinh
        private static readonly Regex MotThe = new Regex(
            @"<\s*(/?)\s*([a-zA-Z][a-zA-Z0-9]*)((?:[^>""']|""[^""]*""|'[^']*')*)>",
            RegexOptions.Compiled);

        // Mot the HOAN CHINH (co dau > dong) HOAC mot dau '<' le loi.
        // Dau '<' le loi la the do dang / khong co '>' dong, vi du
        //     <img src=x onerror=alert(1)//
        // MotThe khong khop no nen truoc day no lot nguyen van ra dau ra;
        // khi chen vao trang, dau '>' cua the ke tiep dong no lai va
        // onerror chay (stored XSS). Nay moi '<' khong thuoc mot the hop le
        // deu bi ma hoa thanh &lt; va chi hien thi nhu van ban.
        private static readonly Regex TheHoacDauNhonLe = new Regex(
            @"<\s*(/?)\s*([a-zA-Z][a-zA-Z0-9]*)((?:[^>""']|""[^""]*""|'[^']*')*)>|<",
            RegexOptions.Compiled);

        private static readonly Regex MotThuocTinh = new Regex(
            @"([a-zA-Z_:][a-zA-Z0-9_:.\-]*)\s*=\s*(""[^""]*""|'[^']*'|[^\s""'>]+)",
            RegexOptions.Compiled);

        /// <summary>
        /// Loc mot doan HTML, tra ve doan HTML chi con the va thuoc tinh
        /// trong danh sach trang.
        /// </summary>
        public static string Loc(string html)
        {
            if (string.IsNullOrWhiteSpace(html)) return string.Empty;

            string s = html;

            // 1. Bo the nguy hiem CUNG VOI noi dung ben trong.
            //    Lap lai cho den khi khong con doi nao: the long nhau kieu
            //    <scr<script>ipt> khien mot luot thay the chua het.
            string truoc;
            int vong = 0;
            do
            {
                truoc = s;
                s = TheNguyHiem.Replace(s, string.Empty);
                s = TheNguyHiemDon.Replace(s, string.Empty);
                vong++;
            }
            while (s != truoc && vong < 10);

            // 2. Bo chu thich HTML - co the chua ma trong dieu kien cua IE cu
            s = ChuThichHtml.Replace(s, string.Empty);

            // 3. Duyet tung the con lai, giu the trong danh sach trang
            // Dau '<' khong thuoc the hop le -> ma hoa (xem TheHoacDauNhonLe)
            s = TheHoacDauNhonLe.Replace(s, m =>
                m.Groups[2].Success ? LocMotThe(m) : "&lt;");

            return s.Trim();
        }

        private static string LocMotThe(Match m)
        {
            bool laTheDong = m.Groups[1].Value == "/";
            string ten = m.Groups[2].Value.ToLowerInvariant();
            string phanThuocTinh = m.Groups[3].Value;

            // The khong duoc phep: BO THE, giu lai van ban ben trong.
            // Khong xoa ca noi dung vi doan van hop le co the bi loi
            // trong mot the la (vi du <font>) va xoa het la mat bai.
            if (!TheChoPhep.Contains(ten)) return string.Empty;

            if (laTheDong) return "</" + ten + ">";

            var sb = new StringBuilder();
            sb.Append('<').Append(ten);

            HashSet<string> chop;
            if (ThuocTinhChoPhep.TryGetValue(ten, out chop))
            {
                foreach (Match a in MotThuocTinh.Matches(phanThuocTinh))
                {
                    string tenTt = a.Groups[1].Value;
                    if (!chop.Contains(tenTt)) continue;

                    string giaTri = BoDauNhay(a.Groups[2].Value);

                    // href va src phai dung giao thuc an toan
                    if ((tenTt.Equals("href", StringComparison.OrdinalIgnoreCase)
                         || tenTt.Equals("src", StringComparison.OrdinalIgnoreCase))
                        && !DuongDanAnToan(giaTri))
                    {
                        continue;
                    }

                    sb.Append(' ').Append(tenTt.ToLowerInvariant())
                      .Append("=\"").Append(HttpUtility.HtmlAttributeEncode(giaTri))
                      .Append('"');
                }
            }

            // Lien ket ra ngoai: them rel de trang dich khong doc duoc
            // window.opener cua trang minh
            if (ten == "a") sb.Append(" rel=\"noopener noreferrer\"");

            if (TheTuDong.Contains(ten)) sb.Append(" /");
            sb.Append('>');
            return sb.ToString();
        }

        private static string BoDauNhay(string s)
        {
            if (string.IsNullOrEmpty(s)) return string.Empty;
            if (s.Length >= 2 &&
                ((s[0] == '"' && s[s.Length - 1] == '"') ||
                 (s[0] == '\'' && s[s.Length - 1] == '\'')))
            {
                return s.Substring(1, s.Length - 2);
            }
            return s;
        }

        /// <summary>
        /// Kiem tra duong dan co dung giao thuc an toan khong.
        ///
        /// Phai giai ma thuc the HTML TRUOC khi so sanh: chuoi
        /// "&amp;#106;avascript:alert(1)" khi trinh duyet doc se thanh
        /// "javascript:alert(1)". So sanh trong khi con o dang thuc the thi
        /// no khong khop tien to nao trong danh sach den va lot qua.
        /// </summary>
        private static bool DuongDanAnToan(string duongDan)
        {
            if (string.IsNullOrWhiteSpace(duongDan)) return false;

            string s = HttpUtility.HtmlDecode(duongDan).Trim();

            // Bo moi ky tu dieu khien va khoang trang o giua tien to:
            // "java\tscript:" va "java script:" deu chay duoc tren trinh duyet
            var gon = new StringBuilder();
            foreach (char c in s)
            {
                if (c > 32) gon.Append(c);
            }
            string kiem = gon.ToString().ToLowerInvariant();

            if (kiem.StartsWith("javascript:") || kiem.StartsWith("vbscript:")
                || kiem.StartsWith("data:") || kiem.StartsWith("file:"))
            {
                return false;
            }

            foreach (string gt in GiaoThucChoPhep)
            {
                if (s.StartsWith(gt, StringComparison.OrdinalIgnoreCase)) return true;
            }

            // Duong dan tuong doi khong co giao thuc, vi du "anh/hinh.jpg"
            return !kiem.Contains(":");
        }

        /// <summary>
        /// Cat HTML thanh van ban thuan, dung khi can tom tat hoac dem ky tu.
        /// </summary>
        public static string BoThe(string html)
        {
            if (string.IsNullOrEmpty(html)) return string.Empty;

            string s = TheNguyHiem.Replace(html, " ");
            s = Regex.Replace(s, @"<[^>]+>", " ");
            s = HttpUtility.HtmlDecode(s);
            return Regex.Replace(s, @"\s+", " ").Trim();
        }

        /// <summary>
        /// Cat van ban dai thanh doan tom tat, cat theo BIEN TU chu khong cat
        /// giua tu.
        /// </summary>
        public static string RutGon(string html, int soKyTu)
        {
            string s = BoThe(html);
            if (s.Length <= soKyTu) return s;

            string cat = s.Substring(0, soKyTu);
            int khoang = cat.LastIndexOf(' ');
            if (khoang > soKyTu / 2) cat = cat.Substring(0, khoang);

            return cat.TrimEnd() + "…";
        }
    }
}
