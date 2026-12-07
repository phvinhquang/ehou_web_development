using System;
using System.Web;
using System.Web.Security;

namespace WebApp.Helpers
{
    /// <summary>
    /// Kiem tra dang nhap va phan quyen O PHIA SERVER.
    /// Chi an menu la KHONG du - nguoi dung go thang URL van vao duoc.
    /// Goi o dau Page_Load cua moi trang can bao ve.
    ///
    /// Vai tro trong website cong ty:
    ///   Admin      - quan tri toan bo: linh vuc, trang gioi thieu, san pham,
    ///                tin tuc, tai khoan, bao cao ban hang
    ///   NhanVien   - XU LY DON HANG va tra loi lien he; khong sua duoc danh
    ///                muc san pham hay tai khoan
    ///   KhachHang  - xem san pham, dat hang, tra cuu don cua chinh minh
    /// </summary>
    public static class AuthGuard
    {
        public const string RoleAdmin = "Admin";
        public const string RoleNhanVien = "NhanVien";
        public const string RoleKhachHang = "KhachHang";

        public static bool IsLoggedIn
        {
            get { return HttpContext.Current.Session["UserID"] != null && TheXacThucHopLe(); }
        }

        public static int CurrentUserId
        {
            get { return IsLoggedIn ? (int)HttpContext.Current.Session["UserID"] : 0; }
        }

        public static string CurrentUserName
        {
            get { return HttpContext.Current.Session["Username"] as string ?? string.Empty; }
        }

        public static string CurrentFullName
        {
            get { return HttpContext.Current.Session["FullName"] as string ?? string.Empty; }
        }

        public static string CurrentRole
        {
            get { return HttpContext.Current.Session["Role"] as string ?? string.Empty; }
        }

        /// <summary>Admin va NhanVien deu duoc vao khu quan tri.</summary>
        public static bool IsQuanLy
        {
            get { return CurrentRole == RoleAdmin || CurrentRole == RoleNhanVien; }
        }

        public static bool IsAdmin
        {
            get { return CurrentRole == RoleAdmin; }
        }

        public static bool IsNhanVien
        {
            get { return CurrentRole == RoleNhanVien; }
        }

        public static bool IsKhachHang
        {
            get { return CurrentRole == RoleKhachHang; }
        }

        public static void SignIn(int userId, string username, string fullName, string role)
        {
            SignIn(userId, username, fullName, role, false);
        }

        /// <summary>
        /// Ghi phien dang nhap.
        /// <paramref name="ghiNho"/> = true thi phat them ve xac thuc Forms co
        /// thoi han dai, de lan sau mo trinh duyet van con dang nhap.
        ///
        /// Ve CHI chua username. Vai tro doc lai tu CSDL moi lan khoi phuc,
        /// nen khong the nang quyen bang cach sua cookie, va admin khoa tai
        /// khoan la co hieu luc ngay.
        /// </summary>
        public static void SignIn(int userId, string username, string fullName,
                                  string role, bool ghiNho)
        {
            HttpContext ctx = HttpContext.Current;
            PhatTheXacThuc(ctx);
            ctx.Session["UserID"] = userId;
            ctx.Session["Username"] = username;
            ctx.Session["FullName"] = fullName;
            ctx.Session["Role"] = role;

            if (ghiNho)
            {
                FormsAuthentication.SetAuthCookie(username, true);
            }
        }

        /// <summary>Ten tai khoan ghi trong ve xac thuc, rong neu khong co ve.</summary>
        public static string TenTrongVe
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                if (ctx == null || ctx.User == null || ctx.User.Identity == null) return string.Empty;
                return ctx.User.Identity.IsAuthenticated ? ctx.User.Identity.Name : string.Empty;
            }
        }

        /* ------------------------------------------------------------------
           CHONG SESSION FIXATION
           ------------------------------------------------------------------
           ASP.NET khong doi SessionID khi dang nhap. Ke tan cong dat san mot
           SessionID cho nan nhan (qua lien ket/cookie), cho nan nhan dang
           nhap, roi dung chinh SessionID do de vao tai khoan.

           Thay vi doi SessionID (khong lam on dinh duoc voi Session InProc),
           moi lan dang nhap phat mot TOKEN NGAU NHIEN, cat vao Session va
           vao mot cookie HttpOnly rieng. Phien chi duoc coi la da dang nhap
           khi cookie khop voi token trong Session. Ke tan cong biet SessionID
           nhung khong co cookie token (chi noi nan nhan nhan sau khi dang
           nhap) nen khong dung duoc phien do.
           ------------------------------------------------------------------ */

        private const string TenCookieXacThuc = "auth_tok";
        private const string KhoaSessionXacThuc = "__AuthTok";
        private const string KhoaItemTokenMoi = "__AuthTokMoi";

        private static void PhatTheXacThuc(HttpContext ctx)
        {
            var raw = new byte[32];
            using (var rng = new System.Security.Cryptography.RNGCryptoServiceProvider())
            {
                rng.GetBytes(raw);
            }
            string tok = BitConverter.ToString(raw).Replace("-", string.Empty);

            ctx.Session[KhoaSessionXacThuc] = tok;
            ctx.Items[KhoaItemTokenMoi] = tok;   // chinh yeu cau nay chua doc duoc cookie vua phat

            var ck = new HttpCookie(TenCookieXacThuc, tok);
            ck.HttpOnly = true;
            ck.Path = "/";
            ck.Secure = ctx.Request.IsSecureConnection;
            ctx.Response.Cookies.Add(ck);
        }

        private static bool TheXacThucHopLe()
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null) return false;

            string tokSession = ctx.Session[KhoaSessionXacThuc] as string;
            if (string.IsNullOrEmpty(tokSession)) return false;

            string moi = ctx.Items[KhoaItemTokenMoi] as string;
            if (moi != null) return moi == tokSession;

            HttpCookie ck = ctx.Request.Cookies[TenCookieXacThuc];
            if (ck == null || string.IsNullOrEmpty(ck.Value)) return false;

            return SoSanhHangSo(ck.Value, tokSession);
        }

        /// <summary>So sanh khong ro ri thoi gian (khong thoat som o ky tu khac dau tien).</summary>
        private static bool SoSanhHangSo(string a, string b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            int khac = 0;
            for (int i = 0; i < a.Length; i++) khac |= a[i] ^ b[i];
            return khac == 0;
        }

        private static void XoaCookieXacThuc(HttpContext ctx)
        {
            var ck = new HttpCookie(TenCookieXacThuc, string.Empty);
            ck.Expires = DateTime.Now.AddYears(-1);
            ck.HttpOnly = true;
            ck.Path = "/";
            ctx.Response.Cookies.Add(ck);
        }

        public static void SignOut()
        {
            FormsAuthentication.SignOut();
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
            XoaCookieXacThuc(HttpContext.Current);
        }

        /// <summary>
        /// Bat buoc da dang nhap.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        /// </returns>
        public static bool RequireLogin()
        {
            if (IsLoggedIn) return true;

            Redirect("~/Login.aspx");
            return false;
        }

        /// <summary>
        /// Bat buoc thuoc mot trong cac vai tro truyen vao.
        /// </summary>
        /// <returns>
        /// true khi duoc phep di tiep. false khi da chuyen huong - luc do
        /// trang PHAI return ngay.
        /// </returns>
        public static bool RequireRole(params string[] roles)
        {
            if (!RequireLogin()) return false;

            string current = CurrentRole;
            foreach (string r in roles)
            {
                if (string.Equals(current, r,
                                  StringComparison.OrdinalIgnoreCase))
                    return true;
            }

            Redirect("~/Error.aspx?code=403");
            return false;
        }

        /// <summary>
        /// Chuyen huong VA CHAN THAN PHAN HOI.
        ///
        /// SuppressContent = true la dong quan trong nhat trong lop nay.
        ///
        /// Response.Redirect(url, false) chi dat ma 302 va tieu de Location;
        /// no KHONG dung trang lai. CompleteRequest() cung khong: no bo cac
        /// su kien con lai cua duong ong ASP.NET, nhung trang dang chay van
        /// chay het Page_Load roi ket xuat binh thuong.
        ///
        /// Hau qua neu thieu dong nay: mot yeu cau CHUA DANG NHAP toi mot
        /// trang quan tri nhan ve ma 302 - nhung THAN PHAN HOI chua ca noi
        /// dung trang do. Trinh duyet di theo Location nen nguoi dung khong
        /// thay gi, va loi trong y nhu da duoc chan. Nhung curl, may chu
        /// proxy, bo nho dem hay bat ky cong cu nao doc thang than phan hoi
        /// deu doc duoc du lieu do.
        ///
        /// Khong dung Response.Redirect(url, true): cach do nem
        /// ThreadAbortException o giua Page_Load, va moi khoi try/catch tren
        /// duong di phai biet ma tha no ra.
        /// </summary>
        public static void ChuyenHuong(string url)
        {
            HttpContext ctx = HttpContext.Current;

            // Danh dau "yeu cau nay da bi chan va chuyen huong". CompleteRequest
            // KHONG dung vong doi trang: sau khi Page_Load return, ASP.NET van
            // chay tiep cac su kien postback (Button.Click, RowCommand...).
            // Neu khong co co nay, mot POST tu tay toi trang quan tri se chay
            // duoc handler ghi du lieu du nguoi gui khong co quyen.
            // BasePage doc co nay va bo qua toan bo su kien postback.
            ctx.Items[CoDaChuyenHuong] = true;

            ctx.Response.Clear();
            ctx.Response.Redirect(url, false);
            ctx.Response.SuppressContent = true;
            ctx.ApplicationInstance.CompleteRequest();
        }

        private const string CoDaChuyenHuong = "__AuthGuard_DaChuyenHuong";

        /// <summary>
        /// true khi yeu cau hien tai da bi AuthGuard chan va chuyen huong.
        /// Moi handler ghi du lieu phai coi day la "khong duoc lam gi nua".
        /// </summary>
        public static bool DaChuyenHuong
        {
            get
            {
                HttpContext ctx = HttpContext.Current;
                return ctx != null && ctx.Items[CoDaChuyenHuong] != null;
            }
        }

        private static void Redirect(string url)
        {
            ChuyenHuong(url);
        }
    }

    /// <summary>
    /// Gioi han so lan dang nhap sai - chong do mat khau (brute force).
    ///
    /// Dem theo hai khoa:
    ///   - (dia chi IP, ten dang nhap): sai 5 lan trong 15 phut thi khoa cap
    ///     nay 15 phut. Gan IP vao khoa de ke tan cong khong khoa duoc tai
    ///     khoan cua nguoi khac chi bang cach co tinh go sai ten ho.
    ///   - rieng dia chi IP: sai 30 lan trong 15 phut thi khoa IP do 15 phut,
    ///     chan kieu thu nhieu ten dang nhap tu mot may.
    /// Dang nhap dung thi xoa bo dem cua cap (IP, ten dang nhap).
    ///
    /// Luu trong bo nho tien trinh: khong can doi CSDL, nhung se mat khi
    /// ung dung khoi dong lai va khong chia se giua nhieu may chu. Du cho
    /// muc bai tap; he thong that nen dat bo dem o CSDL hoac Redis.
    /// Chi dung UserHostAddress, KHONG tin X-Forwarded-For (nguoi gui tu
    /// dat duoc tieu de nay nen se tranh duoc khoa).
    /// </summary>
    public static class DangNhapThrottle
    {
        private const int SoLanToiDaMoiTaiKhoan = 5;
        private const int SoLanToiDaMoiIP = 30;
        private static readonly TimeSpan CuaSo = TimeSpan.FromMinutes(15);

        private sealed class Dem
        {
            public int SoLan;
            public DateTime Dau;
            public DateTime KhoaDen;
        }

        private static readonly object khoa = new object();
        private static readonly System.Collections.Generic.Dictionary<string, Dem> ds =
            new System.Collections.Generic.Dictionary<string, Dem>();

        private static string Ip()
        {
            HttpContext ctx = HttpContext.Current;
            string ip = (ctx != null && ctx.Request != null) ? ctx.Request.UserHostAddress : null;
            return string.IsNullOrEmpty(ip) ? "?" : ip;
        }

        private static string KeyTaiKhoan(string ip, string username)
        {
            string u = (username ?? string.Empty).Trim().ToLowerInvariant();
            if (u.Length > 100) u = u.Substring(0, 100);
            return "tk|" + ip + "|" + u;
        }

        private static string KeyIp(string ip)
        {
            return "ip|" + ip;
        }

        /// <summary>true neu (IP, ten dang nhap) hoac IP nay dang bi khoa.</summary>
        public static bool BiKhoa(string username, out string thongBao)
        {
            thongBao = string.Empty;
            string ip = Ip();
            DateTime now = DateTime.UtcNow;

            lock (khoa)
            {
                DonRac(now);

                foreach (string k in new[] { KeyTaiKhoan(ip, username), KeyIp(ip) })
                {
                    Dem d;
                    if (ds.TryGetValue(k, out d) && d.KhoaDen > now)
                    {
                        int phut = (int)Math.Ceiling((d.KhoaDen - now).TotalMinutes);
                        thongBao = "Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau "
                                   + phut + " phút.";
                        return true;
                    }
                }
            }

            return false;
        }

        public static void GhiThatBai(string username)
        {
            string ip = Ip();
            DateTime now = DateTime.UtcNow;

            lock (khoa)
            {
                Tang(KeyTaiKhoan(ip, username), SoLanToiDaMoiTaiKhoan, now);
                Tang(KeyIp(ip), SoLanToiDaMoiIP, now);
            }
        }

        public static void GhiThanhCong(string username)
        {
            lock (khoa)
            {
                ds.Remove(KeyTaiKhoan(Ip(), username));
            }
        }

        private static void Tang(string key, int toiDa, DateTime now)
        {
            Dem d;
            if (!ds.TryGetValue(key, out d) || now - d.Dau > CuaSo)
            {
                d = new Dem { Dau = now };
                ds[key] = d;
            }

            d.SoLan++;
            if (d.SoLan >= toiDa) d.KhoaDen = now + CuaSo;
        }

        /// <summary>Xoa muc da het han khi bang qua lon, tranh phinh bo nho.</summary>
        private static void DonRac(DateTime now)
        {
            if (ds.Count < 5000) return;

            var het = new System.Collections.Generic.List<string>();
            foreach (var kv in ds)
            {
                if (now - kv.Value.Dau > CuaSo && kv.Value.KhoaDen <= now) het.Add(kv.Key);
            }
            foreach (string k in het) ds.Remove(k);
        }
    }
}
